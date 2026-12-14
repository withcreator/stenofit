import 'dart:math';

import '../models/diary.dart';
import '../models/catalog.dart';
import '../models/records.dart';
import 'metrics.dart';

DateTime period(int offset, bool month) {
  final today = DateTime.now();
  if (month) return DateTime(today.year, today.month - offset);
  return DateTime(
    today.year,
    today.month,
    today.day - today.weekday + 1 - 7 * offset,
  );
}

class BestLift {
  final Exercise exercise;
  final String best;
  final String? change;
  const BestLift(this.exercise, this.best, this.change);
}

class Trend {
  final List<double> values;
  final List<String> labels;
  const Trend(this.values, this.labels);
  double get peak => values.fold<double>(0, max);
  double get difference => values.last - values[values.length - 2];
}

class Insights {
  final List<Json> history;
  final String unit;
  Insights(List<Session> sessions, this.unit)
    : history = sessions.map((s) => s.toRecord()).toList();
  Iterable<Json> _period(int offset, bool month) {
    final first = period(offset, month).millisecondsSinceEpoch;
    final end = period(offset - 1, month).millisecondsSinceEpoch;
    return history.where((w) => w['end'] >= first && w['end'] < end);
  }

  int get weekly => _period(0, false).length;
  int get points => xp(history);
  List<String> get awards => achievements(history);
  Set<String> get recent => {
    for (final w in history)
      if (w['end'] >= now() - 604800000)
        for (final s in completed(w)) ...?catalog[s['exercise']]?.targets,
  };
  late final exercises = {
    for (final w in history)
      for (final s in completed(w)) s['exercise'] as String,
  };
  late final distribution = _distribution();
  Map<String, int> _distribution() {
    final result = <String, int>{};
    for (final work in history) {
      for (final set in completed(work)) {
        final id = catalog[set['exercise']]!.primary;
        result[id] = (result[id] ?? 0) + 1;
      }
    }
    return result;
  }

  double estimateFor(String id) =>
      weight(bestEstimate(history.expand((w) => completed(w, id))), unit);
  int recordsFor(Session session) => personalBests(
    session.toRecord(),
    history.skipWhile((work) => work['id'] != session.id).skip(1),
  );

  BestLift best(String id) {
    final performances = history
        .map((w) => record(completed(w, id)))
        .whereType<Json>()
        .toList();
    final previous = performances.length > 1
        ? describe(performances[1], unit)
        : null;
    final last = describe(performances.first, unit);
    return BestLift(
      catalog[id]!,
      describe(record(performances)!, unit),
      previous == null
          ? null
          : previous == last
          ? 'Matched last session'
          : '$previous → $last',
    );
  }

  Trend trend(String metric, bool month, String? id) {
    final values = <double>[], labels = <String>[];
    for (var i = 5; i >= 0; i--) {
      final start = period(i, month);
      labels.add('${start.month}/${month ? start.year % 100 : start.day}');
      final workouts = _period(
        i,
        month,
      ).where((w) => completed(w, id).isNotEmpty);
      final sets = workouts.expand((w) => completed(w, id));
      values.add(switch (metric) {
        'Volume' => weight(volume(sets), unit),
        'Sets' => sets.length.toDouble(),
        'Top weight' => weight(
          sets
              .where((s) => catalog[s['exercise']]?.type == 'load')
              .fold<double>(0, (n, s) => max(n, (s['kg'] as num).toDouble())),
          unit,
        ),
        _ => workouts.length.toDouble(),
      });
    }
    return Trend(values, labels);
  }
}
