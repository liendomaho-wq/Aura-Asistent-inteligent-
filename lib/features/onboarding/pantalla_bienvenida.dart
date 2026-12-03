import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme.dart';
import '../settings/ajustes.dart';
import '../voice/nucleo_particulas.dart';

/// Primera apertura: nombre, claves opcionales y permisos básicos.
class PantallaBienvenida extends ConsumerStatefulWidget {
  const PantallaBienvenida({super.key});

  @override
  ConsumerState<PantallaBienvenida> createState() => _PantallaBienvenidaState();
}

class _PantallaBienvenidaState extends ConsumerState<PantallaBienvenida> {
  final _control = PageController();
  final _nombre = TextEditingController();
  final _gemini = TextEditingController();
  final _openrouter = TextEditingController();
  int _pagina = 0;

  @override
  void dispose() {
    _control.dispose();
    _nombre.dispose();
    _gemini.dispose();
    _openrouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _control,
              onPageChanged: (n) => setState(() => _pagina = n),
              children: [
                const _Pagina(
                  titulo: 'Aura Asistente Inteligente',
                  cuerpo: 'Soy su asistente en este teléfono. Hablo poco, pido confirmación antes de llamar o escribir, y le digo cuando algo no puedo hacerlo.',
                  extra: SizedBox(height: 180, child: NucleoParticulas(estado: EstadoNucleo.reposo)),
                ),
                _Pagina(
                  titulo: '¿Cómo debo llamarle?',
                  cuerpo: 'Usaré su nombre al saludarle. Puede cambiarlo después en Ajustes.',
                  extra: TextField(
                    controller: _nombre,
                    decoration: const InputDecoration(labelText: 'Su nombre'),
                  ),
                ),
                _Pagina(
                  titulo: 'Motores, si los desea',
                  cuerpo: 'Sin clave respondo la hora, la batería, cálculos y el control del teléfono. Con una clave de Gemini consulto el modelo; si se satura, uso OpenRouter. Las claves se guardan cifradas en el teléfono y no se escriben en el registro.',
                  extra: Column(
                    children: [
                      TextField(controller: _gemini, obscureText: true, decoration: const InputDecoration(labelText: 'Clave de Gemini (opcional)')),
                      const SizedBox(height: 12),
                      TextField(controller: _openrouter, obscureText: true, decoration: const InputDecoration(labelText: 'Clave de OpenRouter (opcional)')),
                    ],
                  ),
                ),
                const _Pagina(
                  titulo: 'Permisos básicos',
                  cuerpo: 'El micrófono es para oírle. Las notificaciones son para los recordatorios. El resto —llamadas, SMS, calendario, cámara— se pide en el momento, y los permisos especiales se explican en su propia pantalla.',
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 4; i++)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _pagina ? AuraColors.cian : AuraColors.textoSuave,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: Row(
              children: [
                if (_pagina > 0)
                  TextButton(onPressed: () => _control.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut), child: const Text('Atrás')),
                const Spacer(),
                FilledButton(
                  onPressed: _avanzar,
                  child: Text(_pagina == 3 ? 'Empezar' : 'Continuar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _avanzar() async {
    if (_pagina < 3) {
      await _control.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      return;
    }
    await Permission.microphone.request();
    await Permission.notification.request();
    final actual = ref.read(ajustesProvider);
      final nombre = _nombre.text.trim().isEmpty ? actual.nombreUsuario : _nombre.text.trim();
      await ref.read(ajustesProvider.notifier).actualizar(actual.copyWith(
            nombreUsuario: nombre,
          claveGemini: _gemini.text.trim(),
          claveOpenRouter: _openrouter.text.trim(),
          onboardingCompleto: true,
        ));
  }
}

class _Pagina extends StatelessWidget {
  const _Pagina({required this.titulo, required this.cuerpo, this.extra});
  final String titulo;
  final String cuerpo;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 36, 28, 12),
      children: [
        Text(titulo, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: AuraColors.dorado)),
        const SizedBox(height: 16),
        Text(cuerpo, style: const TextStyle(fontSize: 16, height: 1.4)),
        if (extra != null) ...[const SizedBox(height: 24), extra!],
      ],
    );
  }
}
