import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'features/onboarding/pantalla_bienvenida.dart';
import 'features/settings/ajustes.dart';
import 'features/voice/pantalla_aura.dart';

class AppAura extends ConsumerWidget {
  const AppAura({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listo = ref.watch(ajustesProvider).onboardingCompleto;
    return MaterialApp(
      title: 'Aura Asistente Inteligente',
      debugShowCheckedModeBanner: false,
      theme: construirTemaAura(),
      locale: const Locale('es'),
      builder: (context, child) => FondoAura(child: child ?? const SizedBox.shrink()),
      home: listo ? const PantallaAura() : const PantallaBienvenida(),
    );
  }
}
