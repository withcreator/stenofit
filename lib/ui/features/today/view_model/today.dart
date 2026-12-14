import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stenofit/domain/use_cases/insights.dart';
import 'package:stenofit/domain/use_cases/programs.dart';
import 'package:stenofit/domain/models/diary.dart';
import 'package:stenofit/ui/core/journal_view_model.dart';
part 'today.g.dart';

@riverpod
Insights insights(Ref ref) {
  final history = ref.watch(journalViewModelProvider.select((s) => s.history));
  final unit = ref.watch(
    journalViewModelProvider.select((s) => s.profile.unit),
  );
  return Insights(history, unit);
}

@riverpod
Session suggestedPlan(Ref ref) {
  final diary = ref.watch(journalViewModelProvider);
  final custom = diary.templates
      .where((p) => p.availableTo(diary.premium) && p.fits(diary.kit))
      .lastOrNull;
  if (custom != null) return custom;
  final options = routines.where(
    (p) => !proPrograms.contains(p.title) && p.fits(diary.kit),
  );
  final focused = options
      .where(
        (p) => p.items.any(
          (m) => diary.profile.focus.contains(m.exercise.primary),
        ),
      )
      .firstOrNull;
  return focused ??
      (diary.profile.mode == 'Classic' ? options.last : options.first);
}

/// Local dates stay fixed when the device crosses a time zone.
String dayKey(DateTime day) => day.toIso8601String().split('T').first;

class WorkoutCalendar {
  WorkoutCalendar(List<Session> history, this.plans) {
    for (final session in history) {
      final day = DateTime.fromMillisecondsSinceEpoch(session.end!);
      (_completed[dayKey(day)] ??= []).add(session);
    }
  }
  final Map<String, List<Session>> _completed = {};
  final Map<String, List<Session>> plans;
  List<Session> finished(DateTime day) => _completed[dayKey(day)] ?? const [];
  List<Session> scheduled(DateTime day) => plans[dayKey(day)] ?? const [];
}

@riverpod
WorkoutCalendar workoutCalendar(Ref ref) {
  final history = ref.watch(journalViewModelProvider.select((s) => s.history));
  final plans = ref.watch(journalViewModelProvider.select((s) => s.schedule));
  return WorkoutCalendar(history, plans);
}
