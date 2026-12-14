import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/domain/use_cases/programs.dart';
import 'package:stenofit/ui/features/training/view_model/engine.dart';
import 'package:stenofit/ui/core/design.dart';
import 'package:stenofit/ui/features/library/view/library.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/ui/core/scope.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';
import 'package:stenofit/ui/features/anatomy/view/rig.dart' show muscles;
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/ui/features/library/view/locked_exercise.dart';
import 'package:stenofit/ui/features/library/view_model/discovery.dart';
import 'package:stenofit/ui/features/anatomy/view/viewer.dart';

void main() {
  test('free catalog covers every muscle, demo and starter program', () {
    expect(freeExerciseIds, hasLength(16));
    expect(freeExerciseIds, containsAll(demos));
    for (final plan in routines.where((p) => !proPrograms.contains(p.title))) {
      expect(plan.availableTo(false), isTrue, reason: plan.title);
    }
    expect(
      freeExerciseIds.expand((id) => catalog[id]!.targets).toSet(),
      unorderedEquals(muscles.keys),
    );
  });

  test(
    'filters preserve tiers, Pro unlocks all and lapse hides paid results',
    () async {
      final db = Journal(NativeDatabase.memory());
      addTearDown(db.close);
      final book = Logbook(db, await db.read());
      final container = ProviderContainer.test(
        overrides: [journalRepositoryProvider.overrideWithValue(book)],
      );
      for (final id in [null, ...muscles.keys]) {
        final results = container.read(resultsProvider(id));
        expect(
          results.visible.map((e) => e.id),
          unorderedEquals(
            freeExerciseIds.where((key) => catalog[key]!.matches(muscle: id)),
          ),
        );
      }
      expect(container.read(resultsProvider(null)).locked.length, 34);
      final model = container.read(discoveryProvider('pec').notifier);
      model.search('Barbell bench press');
      expect(container.read(resultsProvider('pec')).visible, isEmpty);
      expect(container.read(resultsProvider('pec')).locked.length, 1);
      book.change('local', {'preview': true});
      expect(container.read(resultsProvider(null)).visible, hasLength(50));
      expect(container.read(resultsProvider('pec')).visible.single.id, 'bench');
      book.change('local', {'preview': false});
      expect(container.read(resultsProvider('pec')).visible, isEmpty);
      final plans = container.read(plansProvider.notifier);
      final paid = routines.firstWhere((p) => p.title == 'Legs');
      expect(await plans.start(paid, (_, _) async => false), isFalse);
      plans.append('bench');
      expect(book.active, isNull);
      await book.pending;
    },
  );

  testWidgets(
    'workout picker lists later free matches and hides paid exercises',
    (t) async {
      final db = Journal(NativeDatabase.memory());
      await t.runAsync(db.read);
      final book = Logbook(db, {});
      await t.pumpWidget(
        Scope(
          book: book,
          child: MaterialApp(
            theme: Brand.theme(Brightness.light),
            home: const Library(choose: true),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('50 EXERCISES'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'pull-up');
      await t.pumpAndSettle();
      expect(find.text('Pull-up'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Assisted pull-up')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ImageFiltered),
          matching: find.text('Assisted pull-up'),
        ),
        findsOneWidget,
      );
      expect(find.text('1 EXERCISE WITH PRO'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'xyz');
      await t.pumpAndSettle();
      expect(find.byType(LockedExercise), findsNothing);
      expect(find.text('No matching exercises'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await db.close();
    },
  );

  testWidgets(
    'muscle taps filter, collapse preserves results and Pro unlocks in place',
    (t) async {
      final db = Journal(NativeDatabase.memory());
      await t.runAsync(db.read);
      final book = Logbook(db, {});
      await t.pumpWidget(
        Scope(
          book: book,
          child: MaterialApp(
            theme: Brand.theme(Brightness.light),
            home: const Library(),
          ),
        ),
      );
      await t.pumpAndSettle();
      final viewer = find.byType(Viewer);
      final height = t.widget<Viewer>(viewer).height;
      await t.tapAt(
        t.getTopLeft(viewer) +
            Offset(t.getSize(viewer).width / 2 + 8, height * .275),
      );
      await t.pumpAndSettle();
      expect(t.widget<Viewer>(viewer).selected, 'pec');
      expect(find.text('Dumbbell biceps curl'), findsNothing);
      expect(find.text('Push-up'), findsOneWidget);
      await t.tap(find.text('Hide model'));
      await t.pumpAndSettle();
      expect(viewer, findsNothing);
      expect(find.text('Chest'), findsOneWidget);
      await t.tap(find.text('Show model'));
      await t.pumpAndSettle();
      expect(t.widget<Viewer>(viewer).selected, 'pec');
      await t.tap(find.text('Hide model'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Cable fly');
      await t.pumpAndSettle();
      expect(find.byType(LockedExercise), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ImageFiltered),
          matching: find.text('Cable fly'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Unlock 1 exercise with Pro'),
        findsOneWidget,
      );
      await t.tap(find.text('Unlock with Pro'));
      await t.pumpAndSettle();
      expect(find.byType(Paywall), findsOneWidget);
      await t.ensureVisible(find.text('Simulate Pro'));
      await t.tap(find.text('Simulate Pro'));
      await t.pumpAndSettle();
      await t.tap(find.byType(CloseButton));
      await t.pumpAndSettle();
      expect(find.byType(LockedExercise), findsNothing);
      await t.tap(find.text('Cable fly').last);
      await t.pumpAndSettle();
      expect(find.byType(Detail), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await book.pending;
      await db.close();
    },
  );
}
