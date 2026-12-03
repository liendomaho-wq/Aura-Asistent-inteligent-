import 'package:flutter_test/flutter_test.dart';
import 'package:aura_asistent_inteligent_a3tv/main.dart';

void main() {
  testWidgets('Renderiza pantalla inicial', (tester) async {
    await tester.pumpWidget(const DevCorpApp());
    expect(find.text('Aura Asistent inteligent'), findsOneWidget);
  });
}
