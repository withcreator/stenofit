import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/ui/features/anatomy/view/viewer.dart';

void main() {
  for (final inline in [false, true]) {
    testWidgets(
      'Compact viewer has no body or turn controls (inline=$inline)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Viewer(
                compact: true,
                inlineFilter: inline,
                select: (_) {},
                expand: () {},
              ),
            ),
          ),
        );
        expect(find.byTooltip('Switch body'), findsNothing);
        expect(find.byTooltip('Turn around'), findsNothing);
        expect(find.byTooltip('Expand anatomy'), findsOneWidget);
      },
    );
  }

  testWidgets('camera, pick and play', (tester) async {
    String? id;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Viewer(select: (v) => id = v)),
      ),
    );
    await tester.tapAt(const Offset(415, 90));
    expect(id, 'pec');
    await tester.drag(find.byType(Viewer), const Offset(150, 0));
    expect(find.byTooltip('Switch body'), findsNothing);
    expect(find.byTooltip('Turn around'), findsNothing);
    await tester.tap(find.byTooltip('Reset camera'));
    await tester.pump();
    for (final m in ['curl', 'press', 'squat', 'row', 'push']) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Demo(m))));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byTooltip('Play or pause'));
      await tester.pump();
    }
  });
}
