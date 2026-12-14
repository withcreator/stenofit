import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/main.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/domain/use_cases/metrics.dart';
import 'package:stenofit/ui/features/library/view/library.dart';
import 'package:stenofit/ui/features/training/view/workout.dart';

void main() {
  testWidgets('onboard, discover, equip, log, resume and review', (t) async {
    final db = Journal(NativeDatabase.memory());
    await t.runAsync(db.read);
    var book = Logbook(db, {});
    Future<void> pump() async {
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      await t.pump();
    }

    Future<void> tap(Finder f) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pump();
      if (f.evaluate().isEmpty) {
        await t.dragUntilVisible(
          f,
          find.byType(ListView).first,
          const Offset(0, -200),
          maxIteration: 6,
        );
      }
      await Scrollable.ensureVisible(t.element(f.first), alignment: 0.5);
      await t.pump();
      await t.tapAt(t.getCenter(f.first));
      await pump();
    }

    Future<void> label(String s) => tap(find.text(s));
    await t.pumpWidget(StenoApp(book));
    await pump();
    await label('Get started');
    expect(find.text('How do you train?'), findsOneWidget);
    await label('Enter StenoFit');
    await tap(find.byType(DropdownButton<String>));
    await label('Chest');
    await label('Explore Chest exercises →');
    expect(find.text('Push-up'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'press up');
    await pump();
    expect(find.text('Push-up'), findsOneWidget);
    await t.pageBack();
    await pump();
    await label('Commercial gym');
    await label('New profile');
    await t.enterText(find.byType(TextField).first, 'Away');
    await tap(find.widgetWithText(FilterChip, 'Dumbbells'));
    expect(
      t
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Dumbbells'))
          .selected,
      isTrue,
    );
    await label('Save and activate');
    await label('Away');
    expect(book.prefs['profile'], isNot('gym'));
    await label('Start workout');
    await label('Add exercise');
    expect(find.byType(Library), findsWidgets);
    await label('Dumbbell biceps curl');
    await label('Use Classic');
    await t.enterText(find.byType(TextField).at(0), '15');
    await t.enterText(find.byType(TextField).at(1), '8');
    await tap(find.byTooltip('Complete set'));
    expect(completed(book.active!).length, 1);
    await book.pending;
    book = Logbook(db, await db.read());
    await t.pumpWidget(const SizedBox());
    await pump();
    await t.pumpWidget(StenoApp(book));
    await pump();
    await label('Resume workout');
    expect(find.byType(Workout), findsOneWidget);
    await label('Finish workout');
    await label('Continue');
    expect(book.history.length, 1);
    await label('Progress');
    expect(find.text('Personal records'), findsOneWidget);
    await book.pending;
    await db.close();
  });
}
