import 'package:flutter_test/flutter_test.dart';
import 'package:aura_asistent_inteligent_a3tv/main.dart';

void main() {
  testWidgets('Onboarding loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const DevCorpApp());
    expect(find.text('Configuración Aura'), findsOneWidget);
  });
}