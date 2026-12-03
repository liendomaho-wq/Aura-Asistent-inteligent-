import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

/// Error de un motor de IA. [usarRespaldo] indica 429, 5xx o tiempo agotado.
class ErrorMotor implements Exception {
  const ErrorMotor(this.mensaje, {this.codigo, this.usarRespaldo = false});

  final String mensaje;
  final int? codigo;
  final bool usarRespaldo;

  @override
  String toString() => 'ErrorMotor($codigo): $mensaje';
}

/// 429, 408 y 5xx se respaldan. Un 404 es un modelo mal configurado, no un fallo transitorio.
bool debeRespaldar(int? codigo) {
  if (codigo == null) return true;
  if (codigo == 429 || codigo == 408) return true;
  return codigo >= 500;
}

class LlamadaFuncion {
  const LlamadaFuncion({required this.id, required this.nombre, required this.argumentos});

  final String id;
  final String nombre;
  final Map<String, dynamic> argumentos;
}

/// Mensaje neutral. Cada cliente lo traduce a su formato.
class MensajeIa {
  const MensajeIa.usuario(this.texto)
      : rol = 'usuario',
        llamadas = const [],
        nombreHerramienta = null,
        idLlamada = null,
        resultado = null;

  const MensajeIa.modelo(this.texto, {this.llamadas = const []})
      : rol = 'modelo',
        nombreHerramienta = null,
        idLlamada = null,
        resultado = null;

  const MensajeIa.herramienta({
    required this.nombreHerramienta,
    required this.idLlamada,
    required this.resultado,
  })  : rol = 'herramienta',
        texto = null,
        llamadas = const [];

  final String rol;
  final String? texto;
  final List<LlamadaFuncion> llamadas;
  final String? nombreHerramienta;
  final String? idLlamada;
  final Map<String, dynamic>? resultado;
}

class TurnoModelo {
  const TurnoModelo({this.texto, this.llamadas = const []});

  final String? texto;
  final List<LlamadaFuncion> llamadas;

  bool get pideHerramienta => llamadas.isNotEmpty;
}

class RespuestaMotor {
  const RespuestaMotor(this.turno, this.motor, {this.aviso});

  final TurnoModelo turno;

  /// gemini, openrouter u ollama.
  final String motor;
  final String? aviso;
}

/// Contrato que cumplen Gemini y OpenRouter. Las pruebas inyectan dobles.
abstract class ClienteGenerativo {
  Future<TurnoModelo> completar({
    required String sistema,
    required List<MensajeIa> mensajes,
    required List<Map<String, dynamic>> herramientas,
    required String clave,
    String? modelo,
  });
}

/// Un modelo ":free" cuyo precio publicado es exactamente cero.
bool esModeloGratuito(Map<String, dynamic> modelo) {
  final id = modelo['id']?.toString() ?? '';
  if (!id.contains(':free')) return false;
  final precios = modelo['pricing'];
  if (precios is! Map) return false;
  double leer(Object? valor) => double.tryParse('$valor') ?? -1;
  return leer(precios['prompt']) == 0 && leer(precios['completion']) == 0;
}

List<String> modelosGratuitos(List<dynamic> datos) {
  final ids = <String>[];
  for (final item in datos) {
    if (item is Map && esModeloGratuito(Map<String, dynamic>.from(item))) {
      ids.add(item['id'].toString());
    }
  }
  return ids;
}

/// Prueba varios modelos con espera creciente. [esperar] se inyecta para no dormir en pruebas.
Future<T> conReintentos<T>({
  required List<String> modelos,
  required Future<T> Function(String modelo) intento,
  Future<void> Function(Duration espera)? esperar,
  int maximo = 3,
}) async {
  final limite = modelos.length < maximo ? modelos.length : maximo;
  if (limite == 0) {
    throw const ErrorMotor('No hay modelos gratuitos disponibles.');
  }
  Object? ultimo;
  for (var i = 0; i < limite; i++) {
    if (i > 0 && esperar != null) {
      await esperar(Duration(seconds: 1 << (i - 1)));
    }
    try {
      return await intento(modelos[i]);
    } on ErrorMotor catch (e) {
      ultimo = e;
      if (!e.usarRespaldo) rethrow;
    }
  }
  throw ultimo ?? const ErrorMotor('El respaldo no respondió.');
}

Map<String, dynamic> _argumentos(Object? crudo) {
  if (crudo is Map) return Map<String, dynamic>.from(crudo);
  if (crudo is String && crudo.trim().isNotEmpty) {
    try {
      final decodificado = jsonDecode(crudo);
      if (decodificado is Map) return Map<String, dynamic>.from(decodificado);
    } catch (_) {
      return {'texto': crudo};
    }
  }
  return const {};
}

/// Cliente REST de Gemini. La clave va en la consulta y no se registra.
class ClienteGemini implements ClienteGenerativo {
  ClienteGemini(this._dio, {this.modeloPorDefecto = 'gemini-flash-latest'});

  final Dio _dio;
  final String modeloPorDefecto;

  @override
  Future<TurnoModelo> completar({
    required String sistema,
    required List<MensajeIa> mensajes,
    required List<Map<String, dynamic>> herramientas,
    required String clave,
    String? modelo,
  }) async {
    final nombre = (modelo == null || modelo.trim().isEmpty) ? modeloPorDefecto : modelo.trim();
    final contenidos = <Map<String, dynamic>>[];
    for (final mensaje in mensajes) {
      if (mensaje.rol == 'usuario' && mensaje.texto != null) {
        contenidos.add({
          'role': 'user',
          'parts': [
            {'text': mensaje.texto},
          ],
        });
      } else if (mensaje.rol == 'modelo') {
        contenidos.add({
          'role': 'model',
          'parts': [
            if (mensaje.texto != null && mensaje.texto!.isNotEmpty) {'text': mensaje.texto},
            for (final llamada in mensaje.llamadas)
              {
                'functionCall': {
                  'name': llamada.nombre,
                  'args': llamada.argumentos,
                  'id': llamada.id,
                },
              },
          ],
        });
      } else if (mensaje.rol == 'herramienta') {
        contenidos.add({
          'role': 'user',
          'parts': [
            {
              'functionResponse': {
                'name': mensaje.nombreHerramienta,
                'id': mensaje.idLlamada,
                'response': mensaje.resultado ?? const {'ok': false},
              },
            },
          ],
        });
      }
    }

    final cuerpo = <String, dynamic>{
      'systemInstruction': {
        'parts': [
          {'text': sistema},
        ],
      },
      'contents': contenidos,
      'generationConfig': {'temperature': 0.4},
      if (herramientas.isNotEmpty)
        'tools': [
          {'functionDeclarations': herramientas},
        ],
    };

    final Response<dynamic> respuesta;
    try {
      respuesta = await _dio.post<dynamic>(
        'https://generativelanguage.googleapis.com/v1beta/models/$nombre:generateContent',
        queryParameters: {'key': clave},
        data: cuerpo,
        options: Options(
          validateStatus: (codigo) => codigo != null && codigo < 600,
          receiveTimeout: const Duration(seconds: 35),
        ),
      );
    } on DioException catch (e) {
      final codigo = e.response?.statusCode;
      throw ErrorMotor(
        'Gemini no respondió a tiempo.',
        codigo: codigo,
        usarRespaldo: e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.connectionError ||
            debeRespaldar(codigo),
      );
    }

    final codigo = respuesta.statusCode ?? 0;
    if (codigo != 200) {
      throw ErrorMotor(
        _detalleGemini(respuesta.data, codigo, nombre),
        codigo: codigo,
        usarRespaldo: debeRespaldar(codigo),
      );
    }
    return _leerGemini(respuesta.data);
  }

  String _detalleGemini(Object? data, int codigo, String modelo) {
    if (codigo == 404) {
      return 'El modelo "$modelo" no existe. En Ajustes puede usar gemini-3.8-flash o gemini-flash-latest.';
    }
    if (codigo == 400 || codigo == 403) {
      return 'Gemini rechazó la clave o la solicitud ($codigo). Revise la clave en Ajustes.';
    }
    if (codigo == 429) return 'Gemini alcanzó el límite gratuito (429).';
    return 'Gemini respondió $codigo.';
  }

  TurnoModelo _leerGemini(Object? data) {
    if (data is! Map) throw const ErrorMotor('Gemini devolvió una respuesta vacía.');
    final candidatos = data['candidates'];
    if (candidatos is! List || candidatos.isEmpty) {
      final bloqueo = data['promptFeedback'];
      throw ErrorMotor(
        bloqueo == null ? 'Gemini no produjo respuesta.' : 'Gemini bloqueó la solicitud.',
      );
    }
    final contenido = (candidatos.first as Map)['content'];
    final partes = contenido is Map ? contenido['parts'] : null;
    final textos = <String>[];
    final llamadas = <LlamadaFuncion>[];
    if (partes is List) {
      for (final parte in partes) {
        if (parte is! Map) continue;
        final texto = parte['text'];
        if (texto is String && texto.trim().isNotEmpty) textos.add(texto);
        final llamada = parte['functionCall'];
        if (llamada is Map) {
          llamadas.add(LlamadaFuncion(
            id: llamada['id']?.toString() ?? 'llamada-${llamadas.length + 1}',
            nombre: llamada['name']?.toString() ?? '',
            argumentos: _argumentos(llamada['args']),
          ));
        }
      }
    }
    return TurnoModelo(texto: textos.isEmpty ? null : textos.join('\n'), llamadas: llamadas);
  }
}

/// Respaldo por OpenRouter. Solo usa modelos cuyo id contiene ":free" y cuyo precio es 0.
class ClienteOpenRouter implements ClienteGenerativo {
  ClienteOpenRouter(
    this._dio, {
    this.esperar = _esperarDeVerdad,
    this.maximoModelos = 3,
  });

  final Dio _dio;
  final Future<void> Function(Duration) esperar;
  final int maximoModelos;

  static Future<void> _esperarDeVerdad(Duration espera) => Future<void>.delayed(espera);

  Future<List<String>> listarGratuitos(String clave) async {
    final respuesta = await _dio.get<dynamic>(
      'https://openrouter.ai/api/v1/models',
      options: Options(
        headers: _cabeceras(clave),
        validateStatus: (c) => c != null && c < 500,
      ),
    );
    if (respuesta.statusCode != 200 || respuesta.data is! Map) {
      throw ErrorMotor(
        'No pude consultar los modelos de OpenRouter.',
        codigo: respuesta.statusCode,
        usarRespaldo: debeRespaldar(respuesta.statusCode),
      );
    }
    final datos = (respuesta.data as Map)['data'];
    if (datos is! List) return const [];
    return modelosGratuitos(datos);
  }

  Map<String, String> _cabeceras(String clave) => {
        'Authorization': 'Bearer $clave',
        'HTTP-Referer': 'https://github.com/liendomaho-wq/Aura-Asistent-inteligent-',
        'X-Title': 'Aura Asistente Inteligente',
      };

  @override
  Future<TurnoModelo> completar({
    required String sistema,
    required List<MensajeIa> mensajes,
    required List<Map<String, dynamic>> herramientas,
    required String clave,
    String? modelo,
  }) async {
    final preferido = modelo?.trim() ?? '';
    final lista = <String>[
      if (preferido.contains(':free')) preferido,
      ...await listarGratuitos(clave),
    ];
    final unicos = <String>[];
    for (final id in lista) {
      if (!unicos.contains(id)) unicos.add(id);
    }
    return conReintentos(
      modelos: unicos,
      esperar: esperar,
      maximo: maximoModelos,
      intento: (elegido) => _pedir(
        sistema: sistema,
        mensajes: mensajes,
        herramientas: herramientas,
        clave: clave,
        modelo: elegido,
      ),
    );
  }

  Future<TurnoModelo> _pedir({
    required String sistema,
    required List<MensajeIa> mensajes,
    required List<Map<String, dynamic>> herramientas,
    required String clave,
    required String modelo,
  }) async {
    final chat = <Map<String, dynamic>>[
      {'role': 'system', 'content': sistema},
      for (final mensaje in mensajes) ..._aOpenAi(mensaje),
    ];
    final Response<dynamic> respuesta;
    try {
      respuesta = await _dio.post<dynamic>(
        'https://openrouter.ai/api/v1/chat/completions',
        data: {
          'model': modelo,
          'messages': chat,
          'temperature': 0.4,
          if (herramientas.isNotEmpty)
            'tools': [
              for (final h in herramientas)
                {'type': 'function', 'function': h},
            ],
        },
        options: Options(
          headers: _cabeceras(clave),
          validateStatus: (c) => c != null && c < 600,
          receiveTimeout: const Duration(seconds: 40),
        ),
      );
    } on DioException catch (e) {
      throw ErrorMotor(
        'OpenRouter no respondió ($modelo).',
        codigo: e.response?.statusCode,
        usarRespaldo: true,
      );
    }
    final codigo = respuesta.statusCode ?? 0;
    if (codigo != 200) {
      throw ErrorMotor(
        'OpenRouter rechazó $modelo ($codigo).',
        codigo: codigo,
        usarRespaldo: debeRespaldar(codigo) || codigo == 404,
      );
    }
    return _leer(respuesta.data);
  }

  List<Map<String, dynamic>> _aOpenAi(MensajeIa mensaje) {
    if (mensaje.rol == 'usuario') {
      return [
        {'role': 'user', 'content': mensaje.texto ?? ''},
      ];
    }
    if (mensaje.rol == 'modelo') {
      return [
        {
          'role': 'assistant',
          if (mensaje.texto != null) 'content': mensaje.texto,
          if (mensaje.llamadas.isNotEmpty)
            'tool_calls': [
              for (final llamada in mensaje.llamadas)
                {
                  'id': llamada.id,
                  'type': 'function',
                  'function': {
                    'name': llamada.nombre,
                    'arguments': jsonEncode(llamada.argumentos),
                  },
                },
            ],
        },
      ];
    }
    return [
      {
        'role': 'tool',
        'tool_call_id': mensaje.idLlamada,
        'content': jsonEncode(mensaje.resultado ?? const {}),
      },
    ];
  }

  TurnoModelo _leer(Object? data) {
    if (data is! Map) throw const ErrorMotor('OpenRouter devolvió una respuesta vacía.');
    final choices = data['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const ErrorMotor('OpenRouter no produjo respuesta.');
    }
    final message = (choices.first as Map)['message'];
    if (message is! Map) throw const ErrorMotor('OpenRouter no produjo respuesta.');
    final llamadas = <LlamadaFuncion>[];
    final tools = message['tool_calls'];
    if (tools is List) {
      for (final tool in tools) {
        if (tool is! Map) continue;
        final funcion = tool['function'];
        if (funcion is! Map) continue;
        llamadas.add(LlamadaFuncion(
          id: tool['id']?.toString() ?? 'llamada-${llamadas.length + 1}',
          nombre: funcion['name']?.toString() ?? '',
          argumentos: _argumentos(funcion['arguments']),
        ));
      }
    }
    final texto = message['content'];
    return TurnoModelo(
      texto: texto is String && texto.trim().isNotEmpty ? texto : null,
      llamadas: llamadas,
    );
  }
}

/// Ollama en el teléfono o en la red local. No inventa una respuesta si no hay servidor.
class ClienteOllama {
  ClienteOllama(this._dio);

  final Dio _dio;

  Future<List<String>> modelos(String url) async {
    final respuesta = await _dio.get<dynamic>(
      '${_base(url)}/api/tags',
      options: Options(
        validateStatus: (c) => c != null && c < 500,
        receiveTimeout: const Duration(seconds: 6),
      ),
    );
    if (respuesta.statusCode != 200 || respuesta.data is! Map) {
      throw const ErrorMotor('Ollama no respondió en la URL configurada.');
    }
    final lista = (respuesta.data as Map)['models'];
    if (lista is! List) return const [];
    return [
      for (final m in lista)
        if (m is Map && m['name'] != null) m['name'].toString(),
    ];
  }

  String _base(String url) => url.trim().replaceAll(RegExp(r'/+$'), '');

  /// [alLlegarTexto] recibe el texto acumulado mientras llega el stream.
  Future<TurnoModelo> conversar({
    required String url,
    required String modelo,
    required String sistema,
    required List<MensajeIa> mensajes,
    required List<Map<String, dynamic>> herramientas,
    void Function(String parcial)? alLlegarTexto,
  }) async {
    final cuerpo = {
      'model': modelo,
      'stream': true,
      'messages': [
        {'role': 'system', 'content': sistema},
        for (final mensaje in mensajes)
          if (mensaje.rol == 'usuario')
            {'role': 'user', 'content': mensaje.texto ?? ''}
          else if (mensaje.rol == 'modelo')
            {'role': 'assistant', 'content': mensaje.texto ?? ''}
          else
            {
              'role': 'user',
              'content': 'Resultado de ${mensaje.nombreHerramienta}: ${jsonEncode(mensaje.resultado)}',
            },
      ],
      if (herramientas.isNotEmpty)
        'tools': [
          for (final h in herramientas) {'type': 'function', 'function': h},
        ],
    };
    final Response<ResponseBody> respuesta;
    try {
      respuesta = await _dio.post<ResponseBody>(
        '${_base(url)}/api/chat',
        data: cuerpo,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(minutes: 3),
          headers: {'Accept': 'application/x-ndjson'},
        ),
      );
    } on DioException {
      throw ErrorMotor(
        'Ollama no está activo en ${_base(url)}. En un teléfono Android no viene instalado: '
        'puede ejecutarlo con Termux o apuntar la URL a un equipo de su red. '
        'Modelos sugeridos: qwen2.5:1.5b, gemma2:2b, llama3.2:3b.',
      );
    }

    final buffer = StringBuffer();
    final texto = StringBuffer();
    final llamadas = <LlamadaFuncion>[];
    final flujo = respuesta.data?.stream;
    if (flujo == null) throw const ErrorMotor('Ollama no envió datos.');
    await for (final trozo in flujo) {
      buffer.write(utf8.decode(trozo, allowMalformed: true));
      final lineas = buffer.toString().split('\n');
      buffer.clear();
      if (!lineas.last.endsWith('}') && lineas.isNotEmpty) {
        buffer.write(lineas.removeLast());
      }
      for (final linea in lineas) {
        final limpia = linea.trim();
        if (limpia.isEmpty) continue;
        final json = jsonDecode(limpia);
        if (json is! Map) continue;
        final message = json['message'];
        if (message is Map) {
          final pedazo = message['content'];
          if (pedazo is String && pedazo.isNotEmpty) {
            texto.write(pedazo);
            alLlegarTexto?.call(texto.toString());
          }
          final tools = message['tool_calls'];
          if (tools is List) {
            for (final tool in tools) {
              if (tool is! Map) continue;
              final funcion = tool['function'];
              if (funcion is! Map) continue;
              llamadas.add(LlamadaFuncion(
                id: 'ollama-${llamadas.length + 1}',
                nombre: funcion['name']?.toString() ?? '',
                argumentos: _argumentos(funcion['arguments']),
              ));
            }
          }
        }
      }
    }
    return TurnoModelo(
      texto: texto.toString().trim().isEmpty ? null : texto.toString().trim(),
      llamadas: llamadas,
    );
  }
}

/// Elige el motor: Ollama si el modo offline está activo; si no, Gemini y,
/// ante 429/5xx/tiempo agotado, OpenRouter con modelos gratuitos.
class MotorIa {
  MotorIa({
    required this.gemini,
    required this.openRouter,
    required this.ollama,
  });

  final ClienteGenerativo gemini;
  final ClienteGenerativo openRouter;
  final ClienteOllama ollama;

  factory MotorIa.real(Dio dio) => MotorIa(
        gemini: ClienteGemini(dio),
        openRouter: ClienteOpenRouter(dio),
        ollama: ClienteOllama(dio),
      );

  Future<RespuestaMotor> responder({
    required bool offline,
    required String sistema,
    required List<MensajeIa> mensajes,
    required List<Map<String, dynamic>> herramientas,
    required bool tieneGemini,
    required bool tieneOpenRouter,
    required String claveGemini,
    required String claveOpenRouter,
    required String modeloGemini,
    required String modeloOpenRouter,
    required String urlOllama,
    required String modeloOllama,
    void Function(String parcial)? alLlegarTexto,
  }) async {
    if (offline) {
      final turno = await ollama.conversar(
        url: urlOllama,
        modelo: modeloOllama,
        sistema: sistema,
        mensajes: mensajes,
        herramientas: herramientas,
        alLlegarTexto: alLlegarTexto,
      );
      return RespuestaMotor(turno, 'ollama');
    }

    if (tieneGemini) {
      try {
        final turno = await gemini.completar(
          sistema: sistema,
          mensajes: mensajes,
          herramientas: herramientas,
          clave: claveGemini,
          modelo: modeloGemini,
        );
        return RespuestaMotor(turno, 'gemini');
      } on ErrorMotor catch (e) {
        if (!e.usarRespaldo || !tieneOpenRouter) rethrow;
        final turno = await openRouter.completar(
          sistema: sistema,
          mensajes: mensajes,
          herramientas: herramientas,
          clave: claveOpenRouter,
          modelo: modeloOpenRouter.isEmpty ? null : modeloOpenRouter,
        );
        return RespuestaMotor(
          turno,
          'openrouter',
          aviso: 'Gemini no pudo responder${e.codigo == null ? '' : ' (${e.codigo})'}. '
              'Continué con un modelo gratuito de OpenRouter.',
        );
      }
    }

    if (tieneOpenRouter) {
      final turno = await openRouter.completar(
        sistema: sistema,
        mensajes: mensajes,
        herramientas: herramientas,
        clave: claveOpenRouter,
        modelo: modeloOpenRouter.isEmpty ? null : modeloOpenRouter,
      );
      return RespuestaMotor(turno, 'openrouter');
    }

    throw const ErrorMotor(
      'No hay clave de Gemini ni de OpenRouter. Puede añadir una en Ajustes, '
      'o activar el modo offline si tiene Ollama.',
    );
  }
}
