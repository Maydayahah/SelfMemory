import 'package:flutter_test/flutter_test.dart';

import 'package:self_memory/app.dart';

void main() {
  testWidgets('SelfMemory shell smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SelfMemoryApp());

    expect(find.text('SelfMemory'), findsOneWidget);
    expect(find.text('记录'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);
  });
}
