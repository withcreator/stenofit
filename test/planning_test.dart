import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/main.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/ui/features/training/view_model/engine.dart';
import 'package:stenofit/ui/features/today/view_model/today.dart';

ProviderContainer bind(Logbook book) => ProviderContainer.test(
  overrides: [journalRepositoryProvider.overrideWithValue(book)],
);

void main() {
  test(
    'calendar plans survive restart and only completion earns progress',
    () async {
      final db = Journal(NativeDatabase.memory());
      addTearDown(db.close);
      final book = Logbook(db, await db.read());
      final container = bind(book);
      final today = DateUtils.dateOnly(DateTime.now());
      final tomorrow = DateTime(today.year, today.month, today.day + 1);
      final draft = container.read(plansProvider.notifier).newPlan();
      final edit = container.read(trainingProvider(draft).notifier);
      edit.add('curl');
      edit.rename('Arms');
      edit.schedule(tomorrow);
      await book.pending;
      expect(book.active, isNull);
      expect(book.history, isEmpty);
      expect(book.syncSnapshot(), isEmpty);
      final restored = Logbook(db, await db.read());
      final next = bind(restored);
      final plan = next
          .read(workoutCalendarProvider)
          .scheduled(tomorrow)
          .single;
      expect(plan.title, 'Arms');
      expect(plan.items.single.exercise.id, 'curl');
      final editor = next.read(trainingProvider(plan).notifier);
      editor.addSet(0);
      editor.schedule(today);
      expect(next.read(workoutCalendarProvider).scheduled(tomorrow), isEmpty);
      final planned = next
          .read(workoutCalendarProvider)
          .scheduled(today)
          .single;
      expect(planned.total, 2);
      final plans = next.read(plansProvider.notifier);
      await plans.start(planned, (_, _) async => false);
      final training = next.read(trainingProvider(null).notifier);
      final lift = next.read(trainingProvider(null)).items.single.sets.first;
      training.change(0, 0, lift.copyWith(count: 8, kg: 12));
      expect(training.toggle(0, 0), isTrue);
      await training.complete();
      await restored.pending;
      final calendar = bind(Logbook(db, await db.read()))
          .read(workoutCalendarProvider);
      expect(calendar.finished(today).single.done, 1);
      expect(calendar.scheduled(today), isEmpty);
    },
  );
  testWidgets('plan, edit and remove a future workout from Today', (t) async {
    final db = Journal(NativeDatabase.memory());
    await t.runAsync(db.read);
    final book = Logbook(db, {'prefs': defaults()..['intro'] = true});
    await t.pumpWidget(StenoApp(book));
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f.first);
      await t.pumpAndSettle();
      await t.tap(f.first);
      await t.pumpAndSettle();
    }

    await tap(find.byTooltip('Next week'));
    await tap(find.text('Plan workout'));
    await tap(find.text('Add exercise'));
    await tap(find.text('Dumbbell biceps curl'));
    await tap(find.text('Save plan'));
    expect(book.active, isNull);
    expect(book.history, isEmpty);
    expect(book.snapshot().schedule.length, 1);
    await tap(find.byTooltip('Edit plan'));
    await t.enterText(find.byType(TextFormField).first, 'Heavy curls');
    await tap(find.text('Save plan'));
    expect(find.text('Heavy curls'), findsOneWidget);
    await tap(find.byTooltip('Remove plan'));
    await tap(find.text('Remove'));
    expect(book.snapshot().schedule, isEmpty);
    await t.pumpWidget(const SizedBox());
    await book.pending;
    await db.close();
  });
}
