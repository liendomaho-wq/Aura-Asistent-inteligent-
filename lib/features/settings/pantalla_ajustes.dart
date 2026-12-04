import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../v15/claves_servicio.dart';
import '../v15/logica_v15.dart';
import '../voice/estado_aura.dart';
import 'ajustes.dart';

/// Claves, motor, voz y privacidad. Las claves no se muestran completas.
class PantallaAjustes extends ConsumerStatefulWidget {
  const PantallaAjustes({super.key});

  @override
  ConsumerState<PantallaAjustes> createState() => _PantallaAjustesState();
}

class _PantallaAjustesState extends ConsumerState<PantallaAjustes> {
  late final TextEditingController _nombre;
  late final TextEditingController _gemini;
  late final TextEditingController _openrouter;
  late final TextEditingController _modelo;
  late final TextEditingController _url;
  late final TextEditingController _modeloOllama;
  late final TextEditingController _modeloTts;
  late final TextEditingController _prompt;
  late final TextEditingController _clienteGoogle;
  late final TextEditingController _canal;
  late final TextEditingController _modeloVision;
  late final TextEditingController _ocupado;
  final Map<String, TextEditingController> _claves = {
    for (final id in ClavesServicio.ids) id: TextEditingController(),
  };
  List<Map<String, String>> _voces = const [];
  double? _velocidad;
  double? _tono;

  @override
  void initState() {
    super.initState();
    final a = ref.read(ajustesProvider);
    _nombre = TextEditingController(text: a.nombreUsuario);
    _gemini = TextEditingController();
    _openrouter = TextEditingController();
    _modelo = TextEditingController(text: a.modeloGemini);
    _url = TextEditingController(text: a.urlOllama);
    _modeloOllama = TextEditingController(text: a.modeloOllama);
    _modeloTts = TextEditingController(text: a.modeloTts);
    _prompt = TextEditingController(text: a.promptPersonalizado ?? '');
    _clienteGoogle = TextEditingController(text: a.clienteGoogle);
    _canal = TextEditingController(text: a.canalYoutube);
    _modeloVision = TextEditingController(text: a.modeloVision);
    _ocupado = TextEditingController(text: a.mensajeOcupado);
    _cargarVoces();
  }

  Future<void> _cargarVoces() async {
    try {
      final voces = await ref.read(vozProvider).vocesEspanol();
      if (mounted) setState(() => _voces = voces);
    } catch (_) {
      // El motor de voz puede no estar instalado. La lista queda vacía y se dice.
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _gemini.dispose();
    _openrouter.dispose();
    _modelo.dispose();
    _url.dispose();
    _modeloOllama.dispose();
    _modeloTts.dispose();
    _prompt.dispose();
    _clienteGoogle.dispose();
    _canal.dispose();
    _modeloVision.dispose();
    _ocupado.dispose();
    for (final c in _claves.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(ajustesProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextField(controller: _nombre, decoration: const InputDecoration(labelText: 'Cómo debo llamarle')),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Modo offline (Ollama)'),
            subtitle: const Text('Si Ollama no responde en la URL, se lo digo. No invento la respuesta.'),
            value: a.modoOffline,
            onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(modoOffline: v)),
          ),
          TextField(controller: _url, decoration: const InputDecoration(labelText: 'URL de Ollama')),
          const SizedBox(height: 8),
          TextField(controller: _modeloOllama, decoration: const InputDecoration(labelText: 'Modelo de Ollama', hintText: 'qwen2.5:1.5b')),
          const SizedBox(height: 16),
          TextField(controller: _gemini, obscureText: true, decoration: InputDecoration(labelText: 'Clave de Gemini', hintText: a.tieneGemini ? 'Guardada. Escriba para reemplazar' : 'Opcional')),
          const SizedBox(height: 8),
          TextField(controller: _modelo, decoration: const InputDecoration(labelText: 'Modelo de Gemini', hintText: 'gemini-flash-latest')),
          const SizedBox(height: 8),
          TextField(controller: _openrouter, obscureText: true, decoration: InputDecoration(labelText: 'Clave de OpenRouter', hintText: a.tieneOpenRouter ? 'Guardada. Escriba para reemplazar' : 'Respaldo opcional')),
          const SizedBox(height: 8),
          const Text('OpenRouter solo usa modelos cuyo identificador contiene «:free» y cuyo precio publicado es cero.', style: TextStyle(color: AuraColors.textoSuave, fontSize: 13)),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Leer las respuestas'),
            value: a.vozActiva,
            onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(vozActiva: v)),
          ),
          SwitchListTile(
            title: const Text('Voz de Gemini si hay clave'),
            subtitle: const Text('Si falla, leo con la voz del teléfono y se lo digo.'),
            value: a.vozGemini,
            onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(vozGemini: v)),
          ),
          TextField(controller: _modeloTts, decoration: const InputDecoration(labelText: 'Modelo de voz de Gemini')),
          const SizedBox(height: 8),
          Text('Velocidad ${(_velocidad ?? a.velocidadVoz).toStringAsFixed(2)}'),
          Slider(
            value: _velocidad ?? a.velocidadVoz,
            min: 0.2,
            max: 0.9,
            onChanged: (v) => setState(() => _velocidad = v),
            onChangeEnd: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(velocidadVoz: v)),
          ),
          Text('Tono ${(_tono ?? a.tonoVoz).toStringAsFixed(2)}'),
          Slider(
            value: _tono ?? a.tonoVoz,
            min: 0.6,
            max: 1.6,
            onChanged: (v) => setState(() => _tono = v),
            onChangeEnd: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(tonoVoz: v)),
          ),
          if (_voces.isEmpty)
            const Text('Este teléfono no listó voces en español. Usaré es-ES.', style: TextStyle(color: AuraColors.textoSuave))
          else
            DropdownButton<String>(
              isExpanded: true,
              value: _voces.any((v) => v['name'] == a.vozNombre) ? a.vozNombre : null,
              hint: const Text('Voz en español'),
              items: [
                for (final voz in _voces)
                  DropdownMenuItem(value: voz['name'], child: Text('${voz['name']} (${voz['locale']})')),
              ],
              onChanged: (nombre) {
                Map<String, String>? elegida;
                for (final voz in _voces) {
                  if (voz['name'] == nombre) elegida = voz;
                }
                if (elegida == null) return;
                ref.read(ajustesProvider.notifier).actualizar(
                      a.copyWith(vozNombre: elegida['name'], vozLocale: elegida['locale']),
                    );
              },
            ),
          SwitchListTile(
            title: const Text('Susurro de noche'),
            subtitle: Text('Entre las ${a.horaInicioSusurro}:00 y las ${a.horaFinSusurro}:00 bajo el volumen y la velocidad.'),
            value: a.susurroNocturno,
            onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(susurroNocturno: v)),
          ),
          SwitchListTile(
            title: const Text('Pedir huella en acciones sensibles'),
            subtitle: const Text('El diálogo siempre aparece. Si no hay huella, basta el diálogo y se lo digo.'),
            value: a.exigirHuella,
            onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(exigirHuella: v)),
          ),
          SwitchListTile(
            title: const Text('Recordar la conversación en el teléfono'),
            subtitle: const Text('Se guarda cifrada. Al consultar Gemini u OpenRouter se envía el texto reciente.'),
            value: a.memoriaActiva,
            onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(memoriaActiva: v)),
          ),
          TextField(
            controller: _clienteGoogle,
            decoration: const InputDecoration(
              labelText: 'Cliente de Google (opcional)',
              helperText: 'Identificador público del cliente web, si Cloud se lo pide. No es una clave secreta. Sin el registro de Android, Gmail no inicia sesión.',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButton<String>(
            isExpanded: true,
            value: personalidades.contains(a.personalidad) ? a.personalidad : 'formal',
            items: const [
              DropdownMenuItem(value: 'formal', child: Text('Tono formal')),
              DropdownMenuItem(value: 'casual', child: Text('Tono cercano, de usted')),
              DropdownMenuItem(value: 'coach', child: Text('Tono de entrenador, de usted')),
            ],
            onChanged: (modo) {
              if (modo == null) return;
              ref.read(ajustesProvider.notifier).actualizar(a.copyWith(personalidad: modo));
            },
          ),
          SwitchListTile(
            title: const Text('Leer títulos al conducir'),
            subtitle: const Text('Con acceso a notificaciones, lee el título de las nuevas. No lee el cuerpo.'),
            value: a.modoConduccion,
            onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(modoConduccion: v)),
          ),
          SwitchListTile(
            title: const Text('Leer SMS al llegar'),
            subtitle: const Text('Hace falta el permiso de SMS. No guardo el texto.'),
            value: a.leerSms,
            onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(a.copyWith(leerSms: v)),
          ),
          TextField(controller: _ocupado, decoration: const InputDecoration(labelText: 'Texto de ocupado (no se envía solo)')),
          const SizedBox(height: 8),
          TextField(controller: _canal, decoration: const InputDecoration(labelText: 'Id del canal de YouTube')),
          const SizedBox(height: 8),
          TextField(controller: _modeloVision, decoration: const InputDecoration(labelText: 'Modelo de Gemini para visión')),
          const SizedBox(height: 8),
          for (final id in ClavesServicio.ids)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: _claves[id],
                obscureText: !id.endsWith('url'),
                decoration: InputDecoration(labelText: 'Clave o URL: $id', hintText: 'Vacío conserva la guardada'),
              ),
            ),
          TextField(controller: _prompt, minLines: 3, maxLines: 6, decoration: const InputDecoration(labelText: 'Personalidad extra (vacío = la de Aura)')),
          const SizedBox(height: 16),
          FilledButton(onPressed: _guardarTextos, child: const Text('Guardar')),
          TextButton(
            onPressed: () async {
              await ref.read(baseDatosProvider).borrarMemoria();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Memoria de conversación borrada.')));
              }
            },
            child: const Text('Borrar memoria de conversación'),
          ),
        ],
      ),
    );
  }

  Future<void> _guardarTextos() async {
    final a = ref.read(ajustesProvider);
    await ref.read(ajustesProvider.notifier).actualizar(a.copyWith(
          nombreUsuario: _nombre.text.trim().isEmpty ? a.nombreUsuario : _nombre.text.trim(),
          claveGemini: _gemini.text.trim().isEmpty ? a.claveGemini : _gemini.text.trim(),
          claveOpenRouter: _openrouter.text.trim().isEmpty ? a.claveOpenRouter : _openrouter.text.trim(),
          modeloGemini: _modelo.text.trim().isEmpty ? a.modeloGemini : _modelo.text.trim(),
          urlOllama: _url.text.trim().isEmpty ? a.urlOllama : _url.text.trim(),
          modeloOllama: _modeloOllama.text.trim().isEmpty ? a.modeloOllama : _modeloOllama.text.trim(),
          modeloTts: _modeloTts.text.trim().isEmpty ? a.modeloTts : _modeloTts.text.trim(),
          promptPersonalizado: _prompt.text.trim().isEmpty ? null : _prompt.text.trim(),
          borrarPrompt: _prompt.text.trim().isEmpty,
          clienteGoogle: _clienteGoogle.text.trim(),
          canalYoutube: _canal.text.trim(),
          modeloVision: _modeloVision.text.trim().isEmpty ? a.modeloVision : _modeloVision.text.trim(),
          mensajeOcupado: _ocupado.text.trim(),
        ));
    for (final entrada in _claves.entries) {
      if (entrada.value.text.trim().isNotEmpty) {
        await ClavesServicio.guardar(entrada.key, entrada.value.text);
        entrada.value.clear();
      }
    }
    _gemini.clear();
    _openrouter.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajustes guardados en el teléfono.')));
    }
  }
}
