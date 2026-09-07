import 'package:flutter_test/flutter_test.dart';
import 'package:iwire_digital/main.dart';

void main() {
  testWidgets('App loads splash screen with iWire Digital text', (WidgetTester tester) async {
    await tester.pumpWidget(const IWireApp());
    expect(find.text('iWire Digital'), findsOneWidget);
  });
}
