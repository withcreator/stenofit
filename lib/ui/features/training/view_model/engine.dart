import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/domain/models/diary.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/domain/use_cases/metrics.dart';
import 'package:stenofit/domain/use_cases/programs.dart';
import 'package:stenofit/data/platform/services.dart';
import 'package:stenofit/ui/core/journal_view_model.dart';
part 'engine.g.dart';

void addExercise(JournalRepository book, String id) {
  if (!catalog[id]!.availableTo(book.premium)) return;
  final active = book.active ?? session('Quick workout');
  if (book.active == null) event(Event.workout_started);
  rows(active, 'items').add(block(id));
  book.change('active', active);
}

bool valid(Json set, String type) =>
    set['count'] > 0 && (type != 'load' || set['kg'] > 0);
int finish(JournalRepository book) {
  final work = clone(book.active!);
  final existing = book.history;
  if (completed(work).isEmpty) return -1;
  final records = personalBests(work, existing);
  rows(work, 'items').removeWhere((i) {
    rows(i, 'sets').removeWhere((s) => !s['done']);
    return rows(i, 'sets').isEmpty;
  });
  work['end'] = now();
  final scheduledKey = "schedule-${work['id']}";
  book.commit({
    'work-${work['id']}': work,
    'active': {},
    if (book.data.containsKey(scheduledKey)) scheduledKey: {'deleted': true},
  });
  event(Event.workout_completed);
  if (existing.isEmpty) event(Event.first_record);
  return records;
}

class Summary {
  final Session session;
  final int records;
  const Summary(this.session, this.records);
}

@riverpod
class Training extends _$Training {
  late final JournalRepository _repository = ref.read(
    journalRepositoryProvider,
  );
  @override
  Session build(Session? draft) {
    return draft ??
        ref.read(journalViewModelProvider).active ??
        Session.fromRecord(session('Quick workout'));
  }

  void _commit(Session work) {
    state = work;
    if (draft == null) _repository.change('active', work.toRecord());
  }

  void rename(String value) => _commit(state.copyWith(title: value));
  void skipRest() {
    unawaited(cancelRest());
    _commit(state.copyWith(rest: 0, restSet: null));
  }

  void add(String id) => _commit(
    state.copyWith(items: [...state.items, Movement.fromRecord(block(id))]),
  );
  void reorder(int index, int destination) {
    final items = state.items.toList();
    items.insert(destination, items.removeAt(index));
    _commit(state.copyWith(items: items));
  }

  void remove(int index) =>
      _commit(state.copyWith(items: state.items.toList()..removeAt(index)));
  void replace(int index, String id) => _commit(
    state.copyWith(
      items: state.items.toList()..[index] = Movement.fromRecord(block(id)),
    ),
  );
  void _update(int index, List<Lift> sets) {
    final items = state.items.toList();
    items[index] = items[index].copyWith(sets: sets);
    _commit(state.copyWith(items: items));
  }

  void addSet(int index) {
    final sets = state.items[index].sets;
    _update(index, [...sets, sets.last.copyWith(id: uid(), done: false)]);
  }

  void removeSet(int index, int row) {
    final sets = state.items[index].sets.toList();
    if (sets.length <= 1) return;
    if (sets.removeAt(row).id == state.restSet) skipRest();
    _update(index, sets);
  }

  void change(int index, int row, Lift value) =>
      _update(index, state.items[index].sets.toList()..[row] = value);
  bool toggle(int index, int row) {
    final item = state.items[index];
    final lift = item.sets[row];
    if (!valid(lift.toRecord(), item.exercise.type)) return false;
    if (!lift.done) {
      state = state.copyWith(rest: now() + 90000, restSet: lift.id);
      if (_repository.local['rest'] == true) unawaited(scheduleRest());
    } else if (state.restSet == lift.id) {
      skipRest();
    }
    change(index, row, lift.copyWith(done: !lift.done));
    return true;
  }

  String? previous(String id) {
    final last = _repository.history
        .expand((w) => completed(w, id))
        .firstOrNull;
    return last == null ? null : describe(last, _repository.prefs['unit']);
  }

  Future<Summary?> complete() async {
    final count = finish(_repository);
    unawaited(cancelRest());
    await _repository.pending;
    if (_repository.failed) return null;
    return Summary(state, count);
  }

  void discard() {
    unawaited(cancelRest());
    _repository.change('active', {});
  }

  void schedule(DateTime day) {
    _repository.change('schedule-${state.id}', {
      ...state.toRecord(),
      'day': date(day.millisecondsSinceEpoch),
    });
  }

  void save() => _repository.change('template-${state.id}', state.toRecord());
}

@riverpod
class Plans extends _$Plans {
  late final JournalRepository _repository = ref.read(
    journalRepositoryProvider,
  );
  @override
  List<Session> build() {
    return ref.watch(journalViewModelProvider.select((s) => s.templates));
  }

  void delete(String id) =>
      _repository.change('template-$id', {'deleted': true});
  Session duplicate(Session? source) => Session.fromRecord(
    source == null ? session('My routine') : repeat(source.toRecord()),
  );
  Session newPlan() => Session.fromRecord(session('Planned workout'));
  void unschedule(Session plan) {
    if (_repository.active?['id'] != plan.id) {
      _repository.change('schedule-${plan.id}', {'deleted': true});
    }
  }

  void append(String id) => addExercise(_repository, id);
  Future<bool> start(
    Session? plan,
    Future<bool?> Function(Exercise, Exercise?) confirm,
  ) async {
    final diary = ref.read(journalViewModelProvider);
    if (diary.active != null) return true;
    if (plan != null && !plan.availableTo(diary.premium)) return false;
    final work = plan == null
        ? session('Quick workout')
        : repeat(plan.toRecord());
    // Retain the scheduled ID through active edits, restart and completion.
    if (plan != null &&
        diary.schedule.values.any(
          (plans) => plans.any((p) => p.id == plan.id),
        )) {
      work['id'] = plan.id;
    }
    for (final item in rows(work, 'items')) {
      final exercise = catalog[item['exercise']]!;
      if (exercise.fits(diary.kit.gear)) continue;
      final alternative = catalog.values
          .where(
            (other) =>
                other.targets.contains(exercise.primary) &&
                other.fits(diary.kit.gear) &&
                other.availableTo(diary.premium),
          )
          .firstOrNull;
      final swap = await confirm(exercise, alternative);
      if (swap == null) return false;
      if (swap && alternative != null) {
        item['exercise'] = alternative.id;
        item['sets'] = [for (final _ in rows(item, 'sets')) setEntry()];
      }
    }
    if (_repository.active != null) return false;
    _repository.change('active', work);
    event(Event.workout_started);
    return true;
  }
}
