import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stenofit/main.dart' as app;

import '../test/access_test.dart' as access;
import '../test/flow_test.dart' as flow;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  flow.main();
  access.main();
  testWidgets('native startup opens SQLite via Riverpod', (tester) async {
    app.main();
    for (var i = 0; i < 60 && find.byType(app.Home).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(app.Home), findsOneWidget);
  });
}
