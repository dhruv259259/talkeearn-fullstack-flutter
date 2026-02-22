import 'package:flutter_test/flutter_test.dart';

import 'package:caller_host_app/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 300));
  });
}
