import 'package:stenofit/domain/use_cases/programs.dart';
import 'package:stenofit/ui/features/training/view/plans.dart';
import 'package:stenofit/ui/features/today/view_model/today.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/ui/features/progress/view/progress.dart';
import 'package:stenofit/ui/core/design.dart';
import 'package:stenofit/domain/models/diary.dart';
import 'package:stenofit/ui/features/library/view/library.dart';
import 'package:stenofit/ui/features/library/view/equipment.dart';
import 'package:stenofit/ui/features/anatomy/view/viewer.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/ui/core/scope.dart';
import 'package:stenofit/main.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';
import 'package:stenofit/ui/features/settings/view/settings.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/ui/features/training/view/workout.dart';
import 'package:stenofit/ui/features/training/view/completion.dart';
import 'package:stenofit/ui/features/training/view_model/engine.dart';

Json example(int daysAgo, {bool active = false}) {
  final timestamp = DateTime.now()
      .subtract(Duration(days: daysAgo))
      .millisecondsSinceEpoch;
  final data = session('Upper body');
  data['start'] = timestamp - 2700000;
  if (!active) data['end'] = timestamp;
  for (final exercise in ['curl', 'press', 'row']) {
    final item = block(exercise);
    item['sets'] = [
      for (var i = 0; i < 3; i++)
        {
          ...setEntry(),
          'count': 10 - i,
          'kg': 20.0 - (daysAgo ~/ 7),
          'done': !active || exercise == 'curl' && i == 0,
        },
    ];
    rows(data, 'items').add(item);
  }
  return data;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('capture review surfaces with isolated example sessions', (
    tester,
  ) async {
    final dir = Directory(
      '${(await getApplicationDocumentsDirectory()).path}/review',
    );
    await dir.create(recursive: true);
    final db = Journal(NativeDatabase.memory());
    await db.read();
    final key = GlobalKey();
    for (final mode in ['Light', 'Dark']) {
      final theme = Brand.theme(
        mode == 'Dark' ? Brightness.dark : Brightness.light,
      );
      final records = <String, Json>{
        'prefs': defaults()
          ..['theme'] = mode
          ..['name'] = 'Alex',
      };
      Future<void> saveScreen(String name) async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$mode-$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      }

      Future<void> capture(
        String name,
        Widget view, {
        bool shell = false,
      }) async {
        final book = Logbook(db, records);
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: KeyedSubtree(
              key: UniqueKey(),
              child: shell
                  ? StenoApp(book)
                  : Scope(
                      book: book,
                      child: MaterialApp(
                        debugShowCheckedModeBanner: false,
                        theme: theme,
                        home: const SizedBox.shrink(),
                        initialRoute: '/review',
                        routes: {'/review': (_) => view},
                      ),
                    ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 380));
        await tester.pump(const Duration(milliseconds: 240));
        await saveScreen(name);
      }

      await capture('welcome', const Home(), shell: true);
      records['prefs']!['intro'] = true;
      await capture('empty', const Scaffold(body: Progress()));
      for (final d in [0, 2, 7, 9, 10, 14, 21, 22, 23, 26, 28, 30, 35]) {
        final w = example(d);
        records["work-${w['id']}"] = w;
      }
      final now = DateTime.now();
      final next = DateTime(now.year, now.month, now.day + 7);
      final planned = routine('Upper body')..['day'] = dayKey(next);
      records["schedule-${planned['id']}"] = planned;
      await capture('today', const Home(), shell: true);
      await tester.dragFrom(const Offset(16, 580), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Train'), findsNothing);
      await saveScreen('compact');
      await tester.dragFrom(const Offset(16, 300), const Offset(0, 90));
      await tester.pumpAndSettle();
      expect(find.text('Train'), findsOneWidget);
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();
      await saveScreen('library');
      final viewer = find.byType(Viewer);
      final height = tester.widget<Viewer>(viewer).height;
      await tester.tapAt(
        tester.getTopLeft(viewer) +
            Offset(tester.getSize(viewer).width / 2 + 8, height * .275),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Viewer>(viewer).selected, 'pec');
      await saveScreen('muscle');
      await tester.tap(find.text('Hide model'));
      await tester.pumpAndSettle();
      expect(find.text('Unlock with Pro'), findsOneWidget);
      await saveScreen('locked');
      records['local'] = {'preview': true};
      await capture('member', const Home(), shell: true);
      await tester.tap(find.byTooltip('Next week'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Edit plan'), findsOneWidget);
      await saveScreen('scheduled');
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Previous week'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Upper body').first);
      await tester.pumpAndSettle();
      expect(find.text('Recap'), findsOneWidget);
      await saveScreen('past');
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hide model'));
      await tester.pumpAndSettle();
      expect(find.text('Unlock with Pro'), findsNothing);
      await saveScreen('unlocked');
      records['local'] = {};
      await capture('explore', const Explorer(initial: 'pec'));

      await capture('detail', Detail(catalog['curl']!));
      await capture('equipment', const EquipmentPage());
      await capture('gear', const EditGear(null));
      await capture('train', const Scaffold(body: Train()));
      records['active'] = example(0, active: true);
      records['local'] = {'preview': true};
      await capture('guided', const Workout());
      records['prefs']!['mode'] = 'Classic';
      await capture('classic', const Workout());
      await capture(
        'complete',
        Completion(Summary(Session.fromRecord(example(0)), 2)),
      );
      await capture('progress', const Scaffold(body: Progress()));
      await capture('awards', const Achievements());
      records['local'] = {};
      await capture('pro', const Paywall('settings'));
      await capture('settings', const Settings());
      records['prefs']!['name'] = 'Alexandra Montgomery-Williams';
      await capture('long', const Home(), shell: true);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    await db.close();
  });
}
