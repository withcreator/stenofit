import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/diary.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/data/platform/services.dart';
part 'journal_view_model.g.dart';

@Riverpod(keepAlive: true)
class JournalViewModel extends _$JournalViewModel {
  late final JournalRepository _repository;
  @override
  Diary build() {
    _repository = ref.watch(journalRepositoryProvider);
    _repository.addListener(_refresh);
    ref.onDispose(() => _repository.removeListener(_refresh));
    return _repository.snapshot();
  }

  void _refresh() => state = _repository.snapshot();
  void retry() => _repository.commit({});
  void choose(String field, Object value) =>
      _repository.preference(field, value);
  void saveKit(Kit? source, String title, Set<String> gear) {
    final custom = source != null && !presets.any((p) => p['id'] == source.id);
    final id = custom ? source.id : uid();
    _repository.commit({
      'gear-$id': {'id': id, 'title': title.trim(), 'gear': gear.toList()},
      'prefs': {..._repository.prefs, 'profile': id},
    });
    event(Event.equipment_profile_created);
  }

  void onboard() => event(Event.onboarding_started);
  void enter() {
    event(Event.onboarding_completed);
    choose('intro', true);
  }

  void muscle() => event(Event.muscle_selected);
  void explore() => event(Event.anatomy_opened);
  void exercise() => event(Event.exercise_viewed);
}
