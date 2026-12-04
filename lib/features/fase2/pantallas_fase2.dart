import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:vosk_flutter_service/vosk_flutter_service.dart';

import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../settings/ajustes.dart';
import '../voice/activacion.dart';
import '../voice/estado_aura.dart';
import 'logica_fase2.dart';

class PantallaPomodoro extends ConsumerStatefulWidget {
  const PantallaPomodoro({super.key});

  @override
  ConsumerState<PantallaPomodoro> createState() => _PantallaPomodoroState();
}

class _PantallaPomodoroState extends ConsumerState<PantallaPomodoro> {
  EstadoPomodoro _estado = const EstadoPomodoro(fase: FasePomodoro.trabajo, segundosRestantes: 25 * 60, completados: 0);
  Timer? _reloj;
  bool _corriendo = false;

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  void _alternar() {
    if (_corriendo) {
      _reloj?.cancel();
      ref.read(avisosProvider).cancel(id: 112);
      setState(() => _corriendo = false);
      return;
    }
    final fin = tz.TZDateTime.now(tz.local).add(Duration(seconds: _estado.segundosRestantes));
    ref.read(avisosProvider).zonedSchedule(
          id: 112,
          scheduledDate: fin,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'aura_pomodoro',
              'Pomodoro',
              channelDescription: 'Aviso al terminar la fase, aunque cierre la pantalla. El reloj de la app no sigue si se cierra.',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: 'Pomodoro',
          body: 'Debería terminar esta fase. Si cerró la pantalla, el contador de Aura no siguió; este aviso sí se programó.',
        );
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) async {
      final anterior = _estado.fase;
      final siguiente = _estado.tick();
      if (!mounted) return;
      setState(() => _estado = siguiente);
      if (siguiente.fase != anterior) {
        final texto = siguiente.fase == FasePomodoro.descanso
            ? 'Terminó un bloque de trabajo. Empieza el descanso de cinco minutos.'
            : 'Terminó el descanso. Empieza otro bloque de trabajo.';
        await ref.read(avisosProvider).show(
              id: 111,
              title: 'Pomodoro',
              body: texto,
              notificationDetails: const NotificationDetails(
                android: AndroidNotificationDetails('aura_pomodoro', 'Pomodoro', channelDescription: 'Cambios de fase del temporizador'),
              ),
            );
        await ref.read(vozProvider).hablar(texto, ref.read(ajustesProvider));
      }
    });
    setState(() => _corriendo = true);
  }

  @override
  Widget build(BuildContext context) {
    final minutos = (_estado.segundosRestantes ~/ 60).toString().padLeft(2, '0');
    final segundos = (_estado.segundosRestantes % 60).toString().padLeft(2, '0');
    final fase = _estado.fase == FasePomodoro.trabajo ? 'Trabajo' : 'Descanso';
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Pomodoro')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(fase, style: const TextStyle(color: AuraColors.dorado, fontSize: 18)),
            const SizedBox(height: 8),
            Text('$minutos:$segundos', style: const TextStyle(fontSize: 64, color: AuraColors.cian)),
            Text('Bloques completos: ${_estado.completados}', style: const TextStyle(color: AuraColors.textoSuave)),
            const SizedBox(height: 20),
            FilledButton(onPressed: _alternar, child: Text(_corriendo ? 'Pausar' : 'Empezar')),
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                '25 minutos de trabajo y 5 de descanso. El reloj avanza cada segundo mientras esta pantalla sigue abierta.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AuraColors.textoSuave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PantallaGrabacion extends ConsumerStatefulWidget {
  const PantallaGrabacion({super.key});

  @override
  ConsumerState<PantallaGrabacion> createState() => _PantallaGrabacionState();
}

class _PantallaGrabacionState extends ConsumerState<PantallaGrabacion> {
  final _grabadora = AudioRecorder();
  bool _grabando = false;
  String _estado = 'El modelo de voz se descarga la primera vez (unos 40 MB). Sin él no hay transcripción.';

  @override
  void dispose() {
    _grabadora.dispose();
    super.dispose();
  }

  Future<void> _alternar() async {
    if (_grabando) {
      final ruta = await _grabadora.stop();
      setState(() {
        _grabando = false;
        _estado = 'Transcribiendo…';
      });
      if (ruta == null) {
        if (mounted) Navigator.pop(context);
        return;
      }
      final texto = await transcribirWav(ruta);
      await ref.read(activacionProvider).recuperar();
      if (mounted) Navigator.pop(context, texto);
      return;
    }
    final permiso = await _grabadora.hasPermission();
    if (!permiso) {
      setState(() => _estado = 'Sin permiso de micrófono no puedo grabar.');
      return;
    }
    await ref.read(activacionProvider).soltarMicrofono();
    final carpeta = await getTemporaryDirectory();
    final ruta = '${carpeta.path}/aura-${DateTime.now().millisecondsSinceEpoch}.wav';
    await _grabadora.start(const RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000, numChannels: 1), path: ruta);
    setState(() {
      _grabando = true;
      _estado = 'Grabando. Pulse de nuevo para transcribir.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Grabar')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(_estado, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(onPressed: _alternar, child: Text(_grabando ? 'Detener y transcribir' : 'Grabar')),
            const SizedBox(height: 16),
            const Text(
              'La transcripción es de Vosk en el teléfono. No identifica quién habla. Si el modelo no está descargado, se lo digo y no invento el texto.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AuraColors.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}

/// Devuelve la transcripción o un mensaje claro si el modelo no está.
Future<String> transcribirWav(String ruta) async {
  try {
    final modeloRuta = await ModelLoader().loadFromNetwork(modeloVoskUrl);
    final vosk = VoskFlutterPlugin.instance();
    final modelo = await vosk.createModel(modeloRuta);
    final reconocedor = await vosk.createRecognizer(model: modelo, sampleRate: 16000);
    final bytes = await File(ruta).readAsBytes();
    final pcm = extraerPcm(bytes);
    const trozo = 8000;
    for (var i = 0; i < pcm.length; i += trozo) {
      final fin = i + trozo > pcm.length ? pcm.length : i + trozo;
      await reconocedor.acceptWaveformBytes(Uint8List.sublistView(pcm, i, fin));
    }
    final resultado = textoDeVosk(await reconocedor.getFinalResult());
    await reconocedor.dispose();
    if (resultado.trim().isEmpty) {
      return 'El modelo no entendió palabras. No redacto un texto inventado.';
    }
    return resultado.trim();
  } catch (e) {
    return 'No pude transcribir: $e';
  }
}

Uint8List extraerPcm(Uint8List bytes) {
  for (var i = 0; i + 8 < bytes.length; i++) {
    if (bytes[i] == 0x64 && bytes[i + 1] == 0x61 && bytes[i + 2] == 0x74 && bytes[i + 3] == 0x61) {
      return Uint8List.sublistView(bytes, i + 8);
    }
  }
  if (bytes.length > 44) return Uint8List.sublistView(bytes, 44);
  return bytes;
}

class PantallaAsistente extends ConsumerStatefulWidget {
  const PantallaAsistente({super.key});

  @override
  ConsumerState<PantallaAsistente> createState() => _PantallaAsistenteState();
}

class _PantallaAsistenteState extends ConsumerState<PantallaAsistente> {
  String _estado = 'Aún no consulté si Android la tiene como asistente.';

  @override
  void initState() {
    super.initState();
    _consultar();
  }

  Future<void> _consultar() async {
    try {
      final es = await ref.read(nativoProvider).esAsistente();
      if (mounted) {
        setState(() => _estado = es
            ? 'Android indica que Aura es el asistente actual.'
            : 'Aura no es el asistente predeterminado.');
      }
    } catch (e) {
      if (mounted) setState(() => _estado = 'No pude leer el ajuste: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Asistente')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(_estado),
          const SizedBox(height: 12),
          const Text(
            'Ajustes → Aplicaciones → Apps predeterminadas → Asistente digital → Aura Asistente Inteligente.\n\n'
            'Al invocarla, Aura se abre y escucha. El reconocedor que Android exige no transcribe: lo dice con un error y la escucha la hace Aura.\n\n'
            'En algunos teléfonos una aplicación instalada fuera de Play Store no aparece en esa lista. Si no aparece, Android no la ofrece y no puedo forzarla.\n\n'
            'El botón del auricular llega a Aura solo mientras su notificación de escucha es la sesión de medios activa. Si suena otra aplicación, el botón es de esa aplicación.\n\n'
            'La conversación simultánea con Gemini no está en esta versión. El seguimiento es por turnos.',
            style: TextStyle(height: 1.4),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              await ref.read(nativoProvider).abrirAsistente();
              await _consultar();
            },
            child: const Text('Abrir el ajuste de asistente'),
          ),
        ],
      ),
    );
  }
}
