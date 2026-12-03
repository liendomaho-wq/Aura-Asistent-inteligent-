import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// Confirmación de una acción sensible. Primero un diálogo explícito y, si hay
/// huella configurada y el ajuste está activo, la huella. Si no hay biometría,
/// vale el diálogo y se dice.
Future<bool> confirmarAccion(
  BuildContext context, {
  required String titulo,
  required String detalle,
  required bool conHuella,
}) async {
  final acepta = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      backgroundColor: AuraColors.superficie,
      title: Text(titulo),
      content: Text('$detalle${conHuella ? '\n\nSi hay una huella configurada, se pedirá al confirmar.' : ''}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(contexto, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(contexto, true), child: const Text('Confirmar')),
      ],
    ),
  );
  if (acepta != true || !conHuella) return acepta == true;
  if (!context.mounted) return false;

  final auth = LocalAuthentication();
  try {
    final disponibles = await auth.getAvailableBiometrics();
    if (disponibles.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hay huella configurada. La confirmación fue el diálogo.')),
        );
      }
      return true;
    }
    return await auth.authenticate(
      localizedReason: detalle,
      biometricOnly: true,
    );
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('La huella no se completó: $e')),
      );
    }
    return false;
  }
}
