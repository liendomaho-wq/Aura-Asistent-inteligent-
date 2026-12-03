import 'package:aura_asistente/core/theme.dart';
import 'package:aura_asistente/features/permissions/pantalla_permisos.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('la guía de ajustes restringidos está en la pantalla de permisos', (tester) async {
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: construirTemaAura(),
        home: const FondoAura(child: PantallaPermisos()),
      ),
    ));
    await tester.pump();
    expect(find.text('Ajustes restringidos'), findsOneWidget);
    expect(find.textContaining('Permitir ajustes restringidos'), findsOneWidget);
  });
}
