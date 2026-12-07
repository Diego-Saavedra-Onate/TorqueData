import 'package:flutter_test/flutter_test.dart';
import 'package:torquedata/main.dart';

void main() {
  testWidgets('Carga inicial de TorqueData', (WidgetTester tester) async {
    await tester.pumpWidget(const TorqueDataApp());
    expect(find.text('TorqueData'), findsOneWidget);
  });
}
