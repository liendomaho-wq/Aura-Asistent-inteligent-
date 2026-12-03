import 'dart:async';

import 'package:vosk_flutter_service/vosk_flutter_service.dart';

import '../fase2/logica_fase2.dart';

/// Modelo pequeño en español. Se descarga la primera vez; no va dentro del APK.
const modeloVoskUrl = 'https://alphacephei.com/vosk/models/vosk-model-small-es-0.42.zip';
const gramaticaActivacion = ['oye aura', 'hola aura', '[unk]'];

/// Escucha «Oye Aura» con Vosk. Si el modelo no se descarga, no finge que escucha.
class ServicioActivacion {
  SpeechService? _voz;
  StreamSubscription<String>? _resultados;
  StreamSubscription<String>? _parciales;
  bool listo = false;
  bool fondo = false;
  bool _oyendo = false;
  String? error;

  Future<String?> preparar() async {
    if (listo && _voz != null) return null;
    try {
      final ruta = await ModelLoader().loadFromNetwork(modeloVoskUrl);
      final vosk = VoskFlutterPlugin.instance();
      final modelo = await vosk.createModel(ruta);
      final reconocedor = await vosk.createRecognizer(
        model: modelo,
        sampleRate: 16000,
        grammar: gramaticaActivacion,
      );
      _voz = await vosk.initSpeechService(reconocedor);
      listo = true;
      error = null;
      return null;
    } on MicrophoneAccessDeniedException {
      error = 'Sin permiso de micrófono no puedo escuchar «Oye Aura».';
      return error;
    } catch (e) {
      error = 'No pude preparar el modelo de voz: $e';
      return error;
    }
  }

  Future<void> empezar(void Function() alOir) async {
    final voz = _voz;
    if (voz == null) return;
    fondo = true;
    void revisar(String crudo) {
      if (_oyendo || !esPalabraActivacion(crudo)) return;
      _oyendo = true;
      alOir();
    }

    _resultados ??= voz.onResult().listen(revisar);
    _parciales ??= voz.onPartial().listen(revisar);
    await voz.start();
  }

  /// Libera el micrófono para que hable el reconocedor del teléfono o la grabadora.
  Future<void> soltarMicrofono() async {
    _oyendo = true;
    await _voz?.stop();
  }

  Future<void> recuperar() async {
    _oyendo = false;
    if (fondo && _voz != null) {
      await _voz!.start();
    }
  }

  Future<void> cerrar() async {
    fondo = false;
    await _resultados?.cancel();
    await _parciales?.cancel();
    await _voz?.stop();
    await _voz?.dispose();
    _voz = null;
    listo = false;
  }
}
