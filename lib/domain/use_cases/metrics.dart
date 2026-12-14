import 'dart:math';

import '../models/records.dart';
import '../models/catalog.dart';

double weight(num kg, String unit) =>
    unit == 'lb' ? kg * 2.20462262185 : kg.toDouble();
double kilos(num value, String unit) =>
    unit == 'lb' ? value / 2.20462262185 : value.toDouble();
String number(num n) =>
    n.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
String date(int epoch) =>
    DateTime.fromMillisecondsSinceEpoch(epoch).toString().substring(0, 10);
double? estimate(double kg, int reps) => kg <= 0 || reps < 1 || reps > 10
    ? null
    : reps == 1
    ? kg
    : kg * (1 + reps / 30);
Iterable<Json> completed(Json work, [String? exercise]) sync* {
  for (final item in rows(work, 'items')) {
    if (exercise != null && item['exercise'] != exercise) continue;
    for (final set in rows(item, 'sets')) {
      if (set['done'] == true) yield {...set, 'exercise': item['exercise']};
    }
  }
}

double volume(Iterable<Json> sets) => sets.fold(
  0.0,
  (total, s) =>
      total +
      (catalog[s['exercise']]?.type == 'load'
          ? (s['kg'] as num) * (s['count'] as int)
          : 0),
);
String describe(Json set, String unit) {
  final type = catalog[set['exercise']]?.type;
  final value = number(weight(set['kg'], unit));
  final reps = set['count'];
  return switch (type) {
    'time' => '$reps sec',
    'reps' => '$reps reps',
    'assist' => '$value $unit assist × $reps',
    _ => '$value $unit × $reps',
  };
}

Json? record(Iterable<Json> sets) {
  Json? best;
  for (final set in sets) {
    final assist = catalog[set['exercise']]?.type == 'assist';
    if (best == null ||
        set['kg'] == best['kg'] && set['count'] > best['count'] ||
        (assist ? set['kg'] < best['kg'] : set['kg'] > best['kg'])) {
      best = set;
    }
  }
  return best;
}

int xp(List<Json> history) =>
    history.map((w) => date(w['end'])).toSet().length * 20;
List<String> achievements(List<Json> history) => [
  if (history.isNotEmpty) 'First workout',
  if (xp(history) >= 100) 'Five training days',
  if (xp(history) >= 400) 'Twenty training days',
];
double bestEstimate(Iterable<Json> sets) => sets.fold(
  0.0,
  (v, s) => max(v, estimate((s['kg'] as num).toDouble(), s['count']) ?? 0),
);

/// Each exercise earns at most one record. Ties keep the earlier result.
int personalBests(Json work, Iterable<Json> existing) {
  final ids = completed(work).map((s) => s['exercise'] as String).toSet();
  var records = 0;
  for (final id in ids) {
    final old = record(existing.expand((w) => completed(w, id)));
    final best = record([?old, ...completed(work, id)]);
    if (best != old) records++;
  }
  return records;
}
