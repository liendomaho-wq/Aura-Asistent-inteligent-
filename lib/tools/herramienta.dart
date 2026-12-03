import '../features/cards/tarjeta.dart';
import '../features/settings/ajustes.dart';

/// Parámetro de una herramienta, expresado como esquema JSON (subconjunto
/// compatible con Gemini, OpenRouter/OpenAI y Ollama).
class Parametro {
  const Parametro(
    this.nombre,
    this.tipo,
    this.descripcion, {
    this.requerido = false,
    this.valores,
  });

  final String nombre;

  /// string | number | integer | boolean
  final String tipo;
  final String descripcion;
  final bool requerido;
  final List<String>? valores;

  Map<String, dynamic> esquema() => {
        'type': tipo,
        'description': descripcion,
        if (valores != null) 'enum': valores,
      };
}

/// Resultado tipado de ejecutar una herramienta.
class ResultadoHerramienta {
  const ResultadoHerramienta({
    required this.tarjeta,
    required this.voz,
    this.datos = const {},
    this.exito = true,
  });

  /// Lo que la UI dibuja.
  final Tarjeta tarjeta;

  /// Lo que Aura dice en voz alta (breve).
  final String voz;

  /// Lo que se devuelve al modelo de IA (sin datos sensibles innecesarios).
  final Map<String, dynamic> datos;
  final bool exito;

  factory ResultadoHerramienta.fallo(Tarjeta tarjeta, String voz) =>
      ResultadoHerramienta(
        tarjeta: tarjeta,
        voz: voz,
        exito: false,
        datos: {'error': voz},
      );
}

/// Pide confirmación al usuario (diálogo y, si está activo, huella).
typedef Confirmador = Future<bool> Function(String titulo, String detalle);

/// Abre una pantalla de la app y espera su resultado (escáner QR, OCR...).
typedef Navegador = Future<String?> Function(String ruta);

/// Lo que cada ejecución necesita del entorno de la UI.
class ContextoHerramienta {
  const ContextoHerramienta({
    required this.ajustes,
    required this.confirmar,
    required this.navegar,
  });

  final AjustesAura ajustes;
  final Confirmador confirmar;
  final Navegador navegar;
}

/// Contrato de toda capacidad de Aura. El orquestador las expone al modelo
/// (function calling) y también las usa el enrutador local sin IA.
abstract class Herramienta {
  String get nombre;
  String get descripcion;
  List<Parametro> get parametros => const [];

  /// Si es true, el orquestador exige confirmación antes de ejecutar.
  bool get sensible => false;

  Future<ResultadoHerramienta> ejecutar(
      Map<String, dynamic> args, ContextoHerramienta ctx);

  Map<String, dynamic> esquemaParametros() => {
        'type': 'object',
        'properties': {for (final p in parametros) p.nombre: p.esquema()},
        'required': [for (final p in parametros) if (p.requerido) p.nombre],
      };
}

/// Lectura tolerante de argumentos (los modelos a veces mandan números como texto).
extension ArgumentosHerramienta on Map<String, dynamic> {
  String? texto(String clave) {
    final v = this[clave];
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  double? numero(String clave) {
    final v = this[clave];
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.replaceAll(',', '.').trim());
    return null;
  }

  int? entero(String clave) => numero(clave)?.round();

  bool? booleano(String clave) {
    final v = this[clave];
    if (v is bool) return v;
    if (v is String) {
      final s = v.toLowerCase();
      if (['true', 'si', 'sí', 'encender', 'activar', '1'].contains(s)) return true;
      if (['false', 'no', 'apagar', 'desactivar', '0'].contains(s)) return false;
    }
    return null;
  }
}
