import 'package:flutter_test/flutter_test.dart';
import 'package:soulocal/main.dart';

void main() {
  testWidgets('SouLocal App Smoke Test', (WidgetTester tester) async {
    await tester.pumpWidget(const SouLocalApp());
    expect(find.byType(SouLocalApp), findsOneWidget);
  });
}
