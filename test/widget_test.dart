import 'package:flutter_test/flutter_test.dart';
import 'package:cosmos_application/main.dart';

void main() {
  testWidgets('Cosmos Calculator basic UI test', (WidgetTester tester) async {
    await tester.pumpWidget(const CosmosCalculatorApp());

    expect(find.text('Cosmos Calculator'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
  });
}