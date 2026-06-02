import 'package:flutter_test/flutter_test.dart';
import 'package:gem_crush/main.dart';

void main() {
  testWidgets('GemCrush app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GemCrushApp());
    expect(find.byType(GemCrushApp), findsOneWidget);
  });
}
