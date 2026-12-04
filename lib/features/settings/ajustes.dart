import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Configuración de Aura. Las claves de API viven solo en flutter_secure_storage;
/// el resto en shared_preferences.
class AjustesAura {
  const AjustesAura({
    this.nombreUsuario = 'Yovany',
    this.onboardingCompleto = false,
    this.modoOffline = false,
    this.claveGemini = '',
    this.claveOpenRouter = '',
    this.modeloGemini = 'gemini-flash-latest',
    this.modeloOpenRouter = '',
    this.urlOllama = 'http://127.0.0.1:11434',
    this.modeloOllama = 'qwen2.5:1.5b',
    this.vozNombre,
    this.vozLocale,
    this.velocidadVoz = 0.5,
    this.tonoVoz = 1.0,
    this.vozActiva = true,
    this.vozGemini = false,
    this.modeloTts = 'gemini-2.5-flash-preview-tts',
    this.susurroNocturno = true,
    this.horaInicioSusurro = 22,
    this.horaFinSusurro = 7,
    this.exigirHuella = true,
    this.memoriaActiva = true,
    this.promptPersonalizado,
    this.clienteGoogle = '',
    this.personalidad = 'formal',
    this.modoConduccion = false,
    this.leerSms = false,
    this.mensajeOcupado = '',
    this.canalYoutube = '',
    this.modeloVision = 'gemini-flash-latest',
  });

  final String nombreUsuario;
  final bool onboardingCompleto;
  final bool modoOffline;
  final String claveGemini;
  final String claveOpenRouter;
  final String modeloGemini;

  /// Vacío = elegir automáticamente un modelo ":free".
  final String modeloOpenRouter;
  final String urlOllama;
  final String modeloOllama;
  final String? vozNombre;
  final String? vozLocale;
  final double velocidadVoz;
  final double tonoVoz;
  final bool vozActiva;

  /// Si es true y hay clave, se intenta la voz de Gemini y, si falla, la del teléfono.
  final bool vozGemini;
  final String modeloTts;
  final bool susurroNocturno;
  final int horaInicioSusurro;
  final int horaFinSusurro;
  final bool exigirHuella;
  final bool memoriaActiva;

  /// Null = usar el asset assets/prompts/system_prompt.txt.
  final String? promptPersonalizado;

  /// Identificador público de cliente OAuth (web), si Google Cloud lo exige. No es una clave secreta.
  final String clienteGoogle;

  /// formal, casual o coach. Siempre de usted.
  final String personalidad;
  final bool modoConduccion;
  final bool leerSms;
  final String mensajeOcupado;
  final String canalYoutube;
  final String modeloVision;

  bool get tieneGemini => claveGemini.trim().isNotEmpty;
  bool get tieneOpenRouter => claveOpenRouter.trim().isNotEmpty;

  /// ¿Estamos en horario de susurro nocturno?
  bool esHoraDeSusurro(DateTime ahora) {
    if (!susurroNocturno) return false;
    final h = ahora.hour;
    if (horaInicioSusurro <= horaFinSusurro) {
      return h >= horaInicioSusurro && h < horaFinSusurro;
    }
    return h >= horaInicioSusurro || h < horaFinSusurro;
  }

  AjustesAura copyWith({
    String? nombreUsuario,
    bool? onboardingCompleto,
    bool? modoOffline,
    String? claveGemini,
    String? claveOpenRouter,
    String? modeloGemini,
    String? modeloOpenRouter,
    String? urlOllama,
    String? modeloOllama,
    String? vozNombre,
    String? vozLocale,
    double? velocidadVoz,
    double? tonoVoz,
    bool? vozActiva,
    bool? vozGemini,
    String? modeloTts,
    bool? susurroNocturno,
    int? horaInicioSusurro,
    int? horaFinSusurro,
    bool? exigirHuella,
    bool? memoriaActiva,
    String? promptPersonalizado,
    String? clienteGoogle,
    String? personalidad,
    bool? modoConduccion,
    bool? leerSms,
    String? mensajeOcupado,
    String? canalYoutube,
    String? modeloVision,
    bool borrarPrompt = false,
  }) {
    return AjustesAura(
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      onboardingCompleto: onboardingCompleto ?? this.onboardingCompleto,
      modoOffline: modoOffline ?? this.modoOffline,
      claveGemini: claveGemini ?? this.claveGemini,
      claveOpenRouter: claveOpenRouter ?? this.claveOpenRouter,
      modeloGemini: modeloGemini ?? this.modeloGemini,
      modeloOpenRouter: modeloOpenRouter ?? this.modeloOpenRouter,
      urlOllama: urlOllama ?? this.urlOllama,
      modeloOllama: modeloOllama ?? this.modeloOllama,
      vozNombre: vozNombre ?? this.vozNombre,
      vozLocale: vozLocale ?? this.vozLocale,
      velocidadVoz: velocidadVoz ?? this.velocidadVoz,
      tonoVoz: tonoVoz ?? this.tonoVoz,
      vozActiva: vozActiva ?? this.vozActiva,
      vozGemini: vozGemini ?? this.vozGemini,
      modeloTts: modeloTts ?? this.modeloTts,
      susurroNocturno: susurroNocturno ?? this.susurroNocturno,
      horaInicioSusurro: horaInicioSusurro ?? this.horaInicioSusurro,
      horaFinSusurro: horaFinSusurro ?? this.horaFinSusurro,
      exigirHuella: exigirHuella ?? this.exigirHuella,
      memoriaActiva: memoriaActiva ?? this.memoriaActiva,
      promptPersonalizado:
          borrarPrompt ? null : (promptPersonalizado ?? this.promptPersonalizado),
      clienteGoogle: clienteGoogle ?? this.clienteGoogle,
      personalidad: personalidad ?? this.personalidad,
      modoConduccion: modoConduccion ?? this.modoConduccion,
      leerSms: leerSms ?? this.leerSms,
      mensajeOcupado: mensajeOcupado ?? this.mensajeOcupado,
      canalYoutube: canalYoutube ?? this.canalYoutube,
      modeloVision: modeloVision ?? this.modeloVision,
    );
  }
}

/// Lectura y escritura persistente de los ajustes.
class RepositorioAjustes {
  RepositorioAjustes(this._prefs, this._seguro);

  final SharedPreferences _prefs;
  final FlutterSecureStorage _seguro;

  static const _kGemini = 'clave_gemini';
  static const _kOpenRouter = 'clave_openrouter';

  Future<AjustesAura> cargar() async {
    String gemini = '';
    String openRouter = '';
    try {
      gemini = await _seguro.read(key: _kGemini) ?? '';
      openRouter = await _seguro.read(key: _kOpenRouter) ?? '';
    } catch (_) {
      // Si el Keystore falla (raro), se continúa sin claves en lugar de bloquear la app.
    }
    final p = _prefs;
    const d = AjustesAura();
    return AjustesAura(
      nombreUsuario: p.getString('nombre') ?? d.nombreUsuario,
      onboardingCompleto: p.getBool('onboarding') ?? false,
      modoOffline: p.getBool('offline') ?? false,
      claveGemini: gemini,
      claveOpenRouter: openRouter,
      modeloGemini: p.getString('modelo_gemini') ?? d.modeloGemini,
      modeloOpenRouter: p.getString('modelo_openrouter') ?? '',
      urlOllama: p.getString('url_ollama') ?? d.urlOllama,
      modeloOllama: p.getString('modelo_ollama') ?? d.modeloOllama,
      vozNombre: p.getString('voz_nombre'),
      vozLocale: p.getString('voz_locale'),
      velocidadVoz: p.getDouble('voz_velocidad') ?? d.velocidadVoz,
      tonoVoz: p.getDouble('voz_tono') ?? d.tonoVoz,
      vozActiva: p.getBool('voz_activa') ?? true,
      vozGemini: p.getBool('voz_gemini') ?? false,
      modeloTts: p.getString('modelo_tts') ?? d.modeloTts,
      susurroNocturno: p.getBool('susurro') ?? true,
      horaInicioSusurro: p.getInt('susurro_inicio') ?? 22,
      horaFinSusurro: p.getInt('susurro_fin') ?? 7,
      exigirHuella: p.getBool('huella') ?? true,
      memoriaActiva: p.getBool('memoria') ?? true,
      promptPersonalizado: p.getString('prompt'),
      clienteGoogle: p.getString('cliente_google') ?? '',
      personalidad: p.getString('personalidad') ?? d.personalidad,
      modoConduccion: p.getBool('modo_conduccion') ?? false,
      leerSms: p.getBool('leer_sms') ?? false,
      mensajeOcupado: p.getString('mensaje_ocupado') ?? '',
      canalYoutube: p.getString('canal_youtube') ?? '',
      modeloVision: p.getString('modelo_vision') ?? d.modeloVision,
    );
  }

  Future<void> guardar(AjustesAura a) async {
    final p = _prefs;
    await p.setString('nombre', a.nombreUsuario);
    await p.setBool('onboarding', a.onboardingCompleto);
    await p.setBool('offline', a.modoOffline);
    await p.setString('modelo_gemini', a.modeloGemini);
    await p.setString('modelo_openrouter', a.modeloOpenRouter);
    await p.setString('url_ollama', a.urlOllama);
    await p.setString('modelo_ollama', a.modeloOllama);
    if (a.vozNombre != null) await p.setString('voz_nombre', a.vozNombre!);
    if (a.vozLocale != null) await p.setString('voz_locale', a.vozLocale!);
    await p.setDouble('voz_velocidad', a.velocidadVoz);
    await p.setDouble('voz_tono', a.tonoVoz);
    await p.setBool('voz_activa', a.vozActiva);
    await p.setBool('voz_gemini', a.vozGemini);
    await p.setString('modelo_tts', a.modeloTts);
    await p.setBool('susurro', a.susurroNocturno);
    await p.setInt('susurro_inicio', a.horaInicioSusurro);
    await p.setInt('susurro_fin', a.horaFinSusurro);
    await p.setBool('huella', a.exigirHuella);
    await p.setBool('memoria', a.memoriaActiva);
    await p.setString('cliente_google', a.clienteGoogle);
    await p.setString('personalidad', a.personalidad);
    await p.setBool('modo_conduccion', a.modoConduccion);
    await p.setBool('leer_sms', a.leerSms);
    await p.setString('mensaje_ocupado', a.mensajeOcupado);
    await p.setString('canal_youtube', a.canalYoutube);
    await p.setString('modelo_vision', a.modeloVision);
    if (a.promptPersonalizado == null) {
      await p.remove('prompt');
    } else {
      await p.setString('prompt', a.promptPersonalizado!);
    }
  }

  Future<void> guardarClaves({String? gemini, String? openRouter}) async {
    if (gemini != null) {
      gemini.isEmpty
          ? await _seguro.delete(key: _kGemini)
          : await _seguro.write(key: _kGemini, value: gemini.trim());
    }
    if (openRouter != null) {
      openRouter.isEmpty
          ? await _seguro.delete(key: _kOpenRouter)
          : await _seguro.write(key: _kOpenRouter, value: openRouter.trim());
    }
  }
}

/// Se sobreescriben en main() con las instancias ya cargadas.
final repositorioAjustesProvider = Provider<RepositorioAjustes>(
  (ref) => throw UnimplementedError('repositorioAjustesProvider sin inicializar'),
);
final ajustesInicialesProvider = Provider<AjustesAura>((ref) => const AjustesAura());

class AjustesNotifier extends Notifier<AjustesAura> {
  @override
  AjustesAura build() => ref.read(ajustesInicialesProvider);

  Future<void> actualizar(AjustesAura nuevo) async {
    final anterior = state;
    state = nuevo;
    final repo = ref.read(repositorioAjustesProvider);
    await repo.guardar(nuevo);
    if (nuevo.claveGemini != anterior.claveGemini ||
        nuevo.claveOpenRouter != anterior.claveOpenRouter) {
      await repo.guardarClaves(
        gemini: nuevo.claveGemini != anterior.claveGemini ? nuevo.claveGemini : null,
        openRouter: nuevo.claveOpenRouter != anterior.claveOpenRouter
            ? nuevo.claveOpenRouter
            : null,
      );
    }
  }
}

final ajustesProvider =
    NotifierProvider<AjustesNotifier, AjustesAura>(AjustesNotifier.new);
