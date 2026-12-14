import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/domain/use_cases/metrics.dart';
import 'package:stenofit/ui/core/journal_view_model.dart';

import '../../today/view_model/today.dart';
part 'discovery.freezed.dart';
part 'discovery.g.dart';

@freezed
abstract class Filters with _$Filters {
  const factory Filters({
    String? muscle,
    String? difficulty,
    String? movement,
    @Default(false) bool all,
    @Default('') String query,
  }) = _Filters;
}

@riverpod
class Discovery extends _$Discovery {
  @override
  Filters build(String? initial, {Object? route}) => Filters(muscle: initial);
  void update(Filters filters) => state = filters;
  void selectMuscle(String? id) => state = state.copyWith(muscle: id);
  void search(String value) => state = state.copyWith(query: value);
}

typedef ExerciseResults = ({List<Exercise> visible, List<Exercise> locked});

@riverpod
ExerciseResults results(Ref ref, String? initial, {Object? route}) {
  final filters = ref.watch(discoveryProvider(initial, route: route));
  final kit = ref.watch(journalViewModelProvider.select((s) => s.kit));
  final premium = ref.watch(journalViewModelProvider.select((s) => s.premium));
  final visible = <Exercise>[];
  final locked = <Exercise>[];
  for (final exercise in catalog.values) {
    if (!exercise.matches(
      query: filters.query,
      muscle: filters.muscle,
      difficulty: filters.difficulty,
      movement: filters.movement,
      available: filters.all ? null : kit.gear,
    )) {
      continue;
    }
    if (exercise.availableTo(premium)) {
      visible.add(exercise);
    } else {
      locked.add(exercise);
    }
  }
  return (
    visible: List<Exercise>.unmodifiable(visible),
    locked: List<Exercise>.unmodifiable(locked),
  );
}

class ExerciseGuide {
  final List<Exercise> alternatives;
  final List<String> history;
  final String? personalBest;
  const ExerciseGuide(this.alternatives, this.history, this.personalBest);
}

@riverpod
ExerciseGuide guide(Ref ref, Exercise exercise) {
  final diary = ref.watch(journalViewModelProvider);
  final insights = ref.watch(insightsProvider);
  final alternatives = catalog.values
      .where(
        (a) =>
            a.id != exercise.id &&
            a.targets.contains(exercise.primary) &&
            a.fits(diary.kit.gear) &&
            a.availableTo(diary.premium),
      )
      .take(4)
      .toList();
  final history = <String>[];
  for (final work in insights.history) {
    final sets = completed(work, exercise.id);
    if (sets.isNotEmpty) {
      history.add(
        '${date(work['end'])}   ·   ${sets.map((s) => describe(s, insights.unit)).join('  ·  ')}',
      );
    }
  }
  return ExerciseGuide(
    alternatives,
    history,
    history.isEmpty ? null : insights.best(exercise.id).best,
  );
}
