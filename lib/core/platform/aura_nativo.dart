import 'package:flutter/services.dart';

/// Error devuelto por la capa nativa con un código estable
/// (SIN_PERMISO, SIN_ACCESO, SIN_FLASH, SIN_CALENDARIO, ...).
class NativoException implements Exception {
  NativoException(this.codigo, this.mensaje);
  final String codigo;
  final String mensaje;

  bool get esPermiso => codigo == 'SIN_PERMISO' || codigo == 'SIN_ACCESO';

  @override
  String toString() => 'NativoException($codigo): $mensaje';
}

/// Envoltorio tipado del canal `aura/nativo` (ver PuenteNativo.kt).
class AuraNativo {
  AuraNativo([MethodChannel? canal])
      : _canal = canal ?? const MethodChannel('aura/nativo');

  final MethodChannel _canal;

  Future<T> _invocar<T>(String metodo, [Map<String, Object?>? args]) async {
    try {
      final r = await _canal.invokeMethod<T>(metodo, args);
      if (r == null) {
        throw NativoException('SIN_DATOS', 'Android no devolvió datos');
      }
      return r;
    } on PlatformException catch (e) {
      throw NativoException(e.code, e.message ?? e.code);
    } on MissingPluginException {
      throw NativoException('NO_DISPONIBLE', 'Función disponible solo en Android');
    }
  }

  Future<Map<String, dynamic>> _mapa(String metodo, [Map<String, Object?>? a]) async =>
      Map<String, dynamic>.from(await _invocar<Map<Object?, Object?>>(metodo, a));

  Future<List<Map<String, dynamic>>> _lista(String metodo, [Map<String, Object?>? a]) async {
    final l = await _invocar<List<Object?>>(metodo, a);
    return l.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> bateria() => _mapa('bateria');
  Future<Map<String, dynamic>> almacenamiento() => _mapa('almacenamiento');
  Future<Map<String, dynamic>> memoria() => _mapa('memoria');
  Future<bool> linterna(bool encender) =>
      _invocar<bool>('linterna', {'encender': encender});
  Future<Map<String, dynamic>> volumen() => _mapa('volumen');
  Future<int> fijarVolumen(String flujo, int porcentaje) =>
      _invocar<int>('fijarVolumen', {'flujo': flujo, 'porcentaje': porcentaje});
  Future<Map<String, dynamic>> brillo(int porcentaje) =>
      _mapa('brillo', {'porcentaje': porcentaje});
  Future<List<Map<String, dynamic>>> listarApps() => _lista('listarApps');
  Future<bool> abrirApp(String paquete) =>
      _invocar<bool>('abrirApp', {'paquete': paquete});
  Future<String> abrirAjuste(String ajuste) =>
      _invocar<String>('abrirAjuste', {'ajuste': ajuste});
  Future<Map<String, bool>> estadoEspeciales() async {
    final m = await _mapa('estadoEspeciales');
    return m.map((k, v) => MapEntry(k, v == true));
  }

  Future<List<Map<String, dynamic>>> notificacionesActivas() =>
      _lista('notificacionesActivas');
  Future<bool> noMolestar(bool activar) =>
      _invocar<bool>('noMolestar', {'activar': activar});
  Future<String> accionGlobal(String accion) =>
      _invocar<String>('accionGlobal', {'accion': accion});
  Future<bool> alarma(int hora, int minuto, String etiqueta) => _invocar<bool>(
      'alarma', {'hora': hora, 'minuto': minuto, 'etiqueta': etiqueta});
  Future<bool> temporizador(int segundos, String etiqueta) =>
      _invocar<bool>('temporizador', {'segundos': segundos, 'etiqueta': etiqueta});
  Future<List<Map<String, dynamic>>> eventos(DateTime desde, DateTime hasta) =>
      _lista('eventos', {
        'desde': desde.millisecondsSinceEpoch,
        'hasta': hasta.millisecondsSinceEpoch,
      });
  Future<Map<String, dynamic>> crearEvento(
          String titulo, DateTime inicio, DateTime fin, String? descripcion) =>
      _mapa('crearEvento', {
        'titulo': titulo,
        'inicio': inicio.millisecondsSinceEpoch,
        'fin': fin.millisecondsSinceEpoch,
        'descripcion': descripcion,
      });
  Future<List<Map<String, dynamic>>> buscarContactos(String consulta) =>
      _lista('buscarContactos', {'consulta': consulta});
  Future<bool> llamar(String numero) => _invocar<bool>('llamar', {'numero': numero});
  Future<bool> enviarSms(String numero, String mensaje) =>
      _invocar<bool>('enviarSms', {'numero': numero, 'mensaje': mensaje});
  Future<List<Map<String, dynamic>>> usoHoy() => _lista('usoHoy');

  /// Reproduce audio PCM 16-bit mono (voz de Gemini). [base64] es el audio en crudo.
  Future<bool> reproducirPcm(String base64, int frecuencia) =>
      _invocar<bool>('reproducirPcm', {'base64': base64, 'frecuencia': frecuencia});

  Future<List<Map<String, dynamic>>> registroLlamadas() => _lista('registroLlamadas');

  Future<Map<String, dynamic>> reglasLlamada() => _mapa('reglasLlamada');

  Future<bool> guardarReglasLlamada({required bool desconocidos, required List<String> numeros}) =>
      _invocar<bool>('guardarReglasLlamada', {'desconocidos': desconocidos, 'numeros': numeros});

  /// `ya_concedido` si el rol está activo, `dialogo_abierto` si Android mostró el diálogo.
  Future<String> pedirRolLlamadas() => _invocar<String>('pedirRolLlamadas');

  Future<bool> responderNotificacion(String clave, String texto) =>
      _invocar<bool>('responderNotificacion', {'clave': clave, 'texto': texto});

  Future<Map<String, dynamic>> musica(String accion) => _mapa('musica', {'accion': accion});

  Future<Map<String, dynamic>> iniciarEscucha() => _mapa('iniciarEscucha');

  Future<bool> detenerEscucha() => _invocar<bool>('detenerEscucha');

  Future<Map<String, dynamic>> estadoEscucha() => _mapa('estadoEscucha');

  Future<String> abrirAsistente() => _invocar<String>('abrirAsistente');

  Future<bool> esAsistente() => _invocar<bool>('esAsistente');

  Future<Map<String, dynamic>?> compartidoPendiente() async {
    try {
      final r = await _canal.invokeMethod<Map<Object?, Object?>>('compartidoPendiente');
      if (r == null) return null;
      return Map<String, dynamic>.from(r);
    } on PlatformException catch (e) {
      throw NativoException(e.code, e.message ?? e.code);
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> pedirEscuchar() => _invocar<bool>('pedirEscuchar');

  Future<bool> pedirPermiso(String permiso) => _invocar<bool>('pedirPermiso', {'permiso': permiso});

  Future<Map<String, dynamic>> saludSistema() => _mapa('saludSistema');

  Future<Map<String, dynamic>> accesibilidadSistema() => _mapa('accesibilidadSistema');

  Future<double> fijarEscalaTexto(double escala) => _invocar<double>('fijarEscalaTexto', {'escala': escala});

  Future<Map<String, dynamic>> leerVentana() => _mapa('leerVentana');

  Future<List<Map<String, dynamic>>> camaras() => _lista('camaras');

  Future<Map<String, dynamic>> seguridadEquipo() => _mapa('seguridadEquipo');

  Future<Map<String, dynamic>> redSegura() => _mapa('redSegura');

  Future<Map<String, dynamic>> puente(String metodo, [Map<String, Object?>? args]) => _mapa(metodo, args);

  Future<List<Map<String, dynamic>>> puenteLista(String metodo, [Map<String, Object?>? args]) => _lista(metodo, args);

  Future<Map<String, dynamic>?> puenteOpcional(String metodo) async {
    try {
      final r = await _canal.invokeMethod<Map<Object?, Object?>>(metodo);
      if (r == null) return null;
      return Map<String, dynamic>.from(r);
    } on PlatformException catch (e) {
      throw NativoException(e.code, e.message ?? e.code);
    } on MissingPluginException {
      return null;
    }
  }

  Future<List<String>> sensores() async {
    final lista = await _invocar<List<Object?>>('sensores');
    return [for (final item in lista) item.toString()];
  }
}
