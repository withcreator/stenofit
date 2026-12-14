import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/main.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/ui/core/scope.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/domain/use_cases/programs.dart';
import 'package:stenofit/ui/features/training/view/workout.dart';
import 'package:stenofit/ui/features/library/view/library.dart';
import 'package:stenofit/ui/features/library/view/equipment.dart';
import 'package:stenofit/ui/core/design.dart';

void main() {
  testWidgets('small phone, dark theme and larger text', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final db = Journal(NativeDatabase.memory());
    final b = Logbook(db, {
      'prefs': defaults()
        ..['intro'] = true
        ..['theme'] = 'Dark',
      'active': routine('Dumbbells only'),
    });
    await t.pumpWidget(StenoApp(b));
    await t.pumpAndSettle();
    for (final tab in Brand.tabs) {
      await t.tap(find.text(tab).last);
      await t.pumpAndSettle();
    }
    for (final view in [
      const Workout(),
      const Explorer(),
      const EditGear(null),
    ]) {
      await t.pumpWidget(
        Scope(
          book: b,
          child: MaterialApp(theme: Brand.theme(Brightness.dark), home: view),
        ),
      );
      await t.pump();
    }
    await db.close();
  });
}
