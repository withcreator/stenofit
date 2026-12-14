import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/ui/core/journal_view_model.dart';
import 'package:stenofit/ui/features/training/view_model/engine.dart';
import 'package:stenofit/ui/features/library/view_model/discovery.dart';
import 'package:stenofit/ui/features/today/view_model/today.dart';
import 'package:stenofit/domain/models/diary.dart';
import 'package:stenofit/domain/use_cases/programs.dart';

void main() {
  late Journal database;
  late Logbook book;
  late ProviderContainer container;
  setUp(() async {
    database = Journal(NativeDatabase.memory());
    await database.read();
    book = Logbook(database, {});
    container = ProviderContainer.test(
      overrides: [journalRepositoryProvider.overrideWithValue(book)],
    );
  });
  tearDown(() async {
    await book.pending;
    await database.close();
  });
  test(
    'existing JSON sessions survive typed edits and view model rebuilds',
    () async {
      book.change('active', routine('Upper body'));
      final provider = trainingProvider(null);
      final controller = container.read(provider.notifier);
      final original = container.read(provider);
      final lift = original.items.first.sets.first;
      controller.change(0, 0, lift.copyWith(count: 10));
      expect(controller.toggle(0, 0), isTrue);
      expect(original.done, 0);
      container
          .read(journalViewModelProvider.notifier)
          .choose('mode', 'Classic');
      expect(container.read(provider).done, 1);
      await book.pending;
      final stored = (await database.read())['active']!;
      expect(Session.fromRecord(stored), container.read(provider));
      final result = await controller.complete();
      expect(result?.records, 1);
      expect(container.read(insightsProvider).points, 20);
      final insights = container.read(insightsProvider);
      expect(insights.recordsFor(result!.session), 1);
      expect(book.active, isNull);
    },
  );
  test('changing equipment updates combined filters and suggestions', () {
    final journal = container.read(journalViewModelProvider.notifier);
    journal.choose('profile', 'body');
    expect(
      container.read(resultsProvider('bi')).visible.any((e) => e.id == 'curl'),
      isFalse,
    );
    expect(
      container
          .read(resultsProvider('bi', route: Object()))
          .visible
          .where((e) => e.id == 'curl'),
      isEmpty,
    );
    final model = container.read(discoveryProvider('bi').notifier);
    model.update(const Filters(muscle: 'bi', query: 'biceps', all: true));
    expect(container.read(resultsProvider('bi')).visible.single.id, 'curl');
    expect(
      container.read(discoveryProvider('bi', route: Object())).query,
      isEmpty,
    );
    expect(
      container
          .read(suggestedPlanProvider)
          .fits(container.read(journalViewModelProvider).kit),
      isTrue,
    );
  });
  test(
    'cancel substitution leaves original routine and active state intact',
    () async {
      container
          .read(journalViewModelProvider.notifier)
          .choose('profile', 'body');
      final original = Session.fromRecord(routine('Dumbbells only'));
      final started = await container
          .read(plansProvider.notifier)
          .start(original, (_, _) async => null);
      expect(started, isFalse);
      expect(book.active, isNull);
      expect(original.items.first.exercise.id, 'goblet');
    },
  );
}
