import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/ui/core/design.dart';
import 'package:stenofit/ui/core/navigation.dart';

void main() {
  testWidgets(
    'floating tabs respond to scroll direction and keep accessible destinations',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: Brand.theme(Brightness.dark),
          home: TabShell(
            pages: [
              StackList([
                for (var i = 0; i < 24; i++)
                  SizedBox(height: 60, child: Text('Row $i')),
              ]),
              const Text('Second page'),
              const SizedBox(),
              const SizedBox(),
            ],
          ),
        ),
      );
      final list = find.byType(ListView);
      final tab = find.byIcon(Brand.icons[1]);
      final label = find.text(Brand.tabs[1]);
      final initialY = tester.getCenter(tab).dy;
      expect(label, findsOneWidget);
      await tester.drag(list, const Offset(0, -320));
      await tester.pumpAndSettle();
      expect(label, findsNothing);
      expect(tester.getCenter(tab).dy, greaterThan(initialY));
      expect(find.bySemanticsLabel(Brand.tabs[1]), findsOneWidget);
      await tester.drag(list, const Offset(0, 70));
      await tester.pumpAndSettle();
      expect(label, findsOneWidget);
      expect(tester.getTopLeft(find.text('Row 5')).dy, lessThan(120));
      await tester.drag(list, const Offset(0, -1500));
      await tester.pumpAndSettle();
      expect(label, findsNothing);
      expect(
        tester.getBottomLeft(find.text('Row 23')).dy,
        lessThan(tester.getTopLeft(tab).dy - 12),
      );
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(find.text('Second page'), findsOneWidget);
      expect(label, findsOneWidget);
    },
  );
}
