import 'package:dio/dio.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/platform/aura_nativo.dart';
import '../settings/ajustes.dart';

/// Voz de Aura: reconocimiento en español y lectura con la voz del teléfono.
/// Si la voz de Gemini está activada y hay clave, se intenta primero y, si falla,
/// se usa flutter_tts. Nunca se finge que se oyó o se habló.
class ServicioVoz {
  ServicioVoz(this._dio, this._nativo);

  final Dio _dio;
  final AuraNativo _nativo;
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  bool _reconocedorListo = false;
  String? _avisoVoz;

  /// Aviso de un intento de voz Gemini que no funcionó. Se muestra una vez.
  String? get avisoVoz => _avisoVoz;

  Future<bool> preparar(AjustesAura ajustes) async {
    _reconocedorListo = await _stt.initialize();
    await _aplicarVoz(ajustes);
    return _reconocedorListo;
  }

  Future<void> _aplicarVoz(AjustesAura ajustes) async {
    await _tts.awaitSpeakCompletion(true);
    if (ajustes.vozNombre != null && ajustes.vozLocale != null) {
      await _tts.setVoice({'name': ajustes.vozNombre!, 'locale': ajustes.vozLocale!});
      return;
    }
    final crudas = await _tts.getVoices;
    Map<dynamic, dynamic>? elegida;
    if (crudas is List) {
      for (final voz in crudas) {
        if (voz is! Map) continue;
        final locale = '${voz['locale']}'.replaceAll('_', '-').toLowerCase();
        if (!locale.startsWith('es')) continue;
        elegida ??= voz;
        final pista = '${voz['gender'] ?? ''} ${voz['name'] ?? ''}'.toLowerCase();
        if (pista.contains('female') || pista.contains('mujer') || pista.contains('femenin')) {
          elegida = voz;
          break;
        }
      }
    }
    if (elegida != null && elegida['name'] != null && elegida['locale'] != null) {
      await _tts.setVoice({'name': '${elegida['name']}', 'locale': '${elegida['locale']}'});
    } else {
      await _tts.setLanguage('es-ES');
      _avisoVoz ??= 'Este teléfono no informó una voz femenina en español. Uso la voz española predeterminada.';
    }
  }

  Future<void> hablar(String texto, AjustesAura ajustes) async {
    if (!ajustes.vozActiva || texto.trim().isEmpty) return;
    final susurro = ajustes.esHoraDeSusurro(DateTime.now());
    if (ajustes.vozGemini && ajustes.tieneGemini) {
      final pudo = await _gemini(texto, ajustes);
      if (pudo) return;
      _avisoVoz = 'La voz de Gemini no respondió. Leí con la voz del teléfono.';
    }
    await _tts.setSpeechRate(susurro ? 0.32 : ajustes.velocidadVoz.clamp(0.2, 1));
    await _tts.setVolume(susurro ? 0.28 : 1);
    await _tts.setPitch(ajustes.tonoVoz.clamp(0.5, 2));
    await _tts.speak(texto);
  }

  Future<bool> _gemini(String texto, AjustesAura ajustes) async {
    try {
      final respuesta = await _dio.post<dynamic>(
        'https://generativelanguage.googleapis.com/v1beta/models/${ajustes.modeloTts}:generateContent',
        queryParameters: {'key': ajustes.claveGemini},
        data: {
          'contents': [
            {'parts': [{'text': texto}]},
          ],
          'generationConfig': {
            'responseModalities': ['AUDIO'],
            'speechConfig': {
              'voiceConfig': {'prebuiltVoiceConfig': {'voiceName': 'Kore'}},
            },
          },
        },
        options: Options(
          validateStatus: (c) => c != null && c < 500,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      if (respuesta.statusCode != 200 || respuesta.data is! Map) return false;
      final candidatos = (respuesta.data as Map)['candidates'];
      if (candidatos is! List || candidatos.isEmpty) return false;
      final partes = ((candidatos.first as Map)['content'] as Map?)?['parts'];
      if (partes is! List) return false;
      for (final parte in partes) {
        if (parte is! Map) continue;
        final inline = parte['inlineData'] ?? parte['inline_data'];
        if (inline is! Map || inline['data'] is! String) continue;
        final mime = '${inline['mimeType'] ?? inline['mime_type'] ?? ''}';
        final tasa = RegExp(r'rate=(\d+)').firstMatch(mime);
        final frecuencia = tasa == null ? 24000 : int.parse(tasa.group(1)!);
        await _nativo.reproducirPcm(inline['data'] as String, frecuencia);
        return true;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<void> escuchar({
    required void Function(double nivel) alNivel,
    required void Function(String texto, bool esFinal) alTexto,
    required void Function(String error) alError,
  }) async {
    if (!_reconocedorListo) {
      _reconocedorListo = await _stt.initialize(onError: (error) => alError(error.errorMsg));
    }
    if (!_reconocedorListo) {
      alError('El reconocimiento de voz no está disponible. Puede escribir.');
      return;
    }
    await _stt.listen(
      onResult: (resultado) => alTexto(resultado.recognizedWords, resultado.finalResult),
      onSoundLevelChange: (nivel) => alNivel(normalizarNivel(nivel)),
      listenOptions: SpeechListenOptions(
        localeId: 'es_VE',
        partialResults: true,
        listenMode: ListenMode.dictation,
        listenFor: const Duration(seconds: 25),
        pauseFor: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> dejarDeEscuchar() => _stt.stop();

  bool get escuchando => _stt.isListening;

  Future<List<Map<String, String>>> vocesEspanol() async {
    final crudas = await _tts.getVoices;
    final lista = <Map<String, String>>[];
    if (crudas is! List) return lista;
    for (final voz in crudas) {
      if (voz is! Map) continue;
      final locale = '${voz['locale']}';
      if (!locale.toLowerCase().startsWith('es')) continue;
      if (voz['name'] == null) continue;
      lista.add({'name': '${voz['name']}', 'locale': locale});
    }
    return lista;
  }

  void cerrar() {
    _tts.stop();
    _stt.cancel();
  }
}

/// El plugin no documenta la escala. Se comprimen ambos rangos habituales a 0–1.
double normalizarNivel(double nivel) {
  if (nivel.isNaN) return 0;
  if (nivel <= 0) return ((nivel + 2) / 12).clamp(0, 1);
  return (nivel / 10).clamp(0, 1);
}
