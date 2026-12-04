import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../fase2/logica_fase2.dart';

class GmailNoConfigurado implements Exception {
  GmailNoConfigurado(this.mensaje);
  final String mensaje;
}

const _alcance = 'https://www.googleapis.com/auth/gmail.compose';
const _alcanceLectura = 'https://www.googleapis.com/auth/gmail.readonly';

/// Único extremo de Gmail que Aura llama. No existe un envío.
const endpointBorradores = 'https://gmail.googleapis.com/gmail/v1/users/me/drafts';

String? _clienteInicializado;

/// Crea un borrador. El único endpoint usado es `users/me/drafts`.
Future<String> crearBorradorGmail({
  required Dio dio,
  required String cliente,
  required String para,
  required String asunto,
  required String cuerpo,
}) async {
  final google = GoogleSignIn.instance;
  final id = cliente.trim();
  if (_clienteInicializado != null && _clienteInicializado != id) {
    throw GmailNoConfigurado(
      'Cambió el identificador de Google. Cierre Aura y ábrala de nuevo antes de crear otro borrador.',
    );
  }
  if (_clienteInicializado == null) {
    await google.initialize(serverClientId: id.isEmpty ? null : id);
    _clienteInicializado = id;
  }
  if (!google.supportsAuthenticate()) {
    throw GmailNoConfigurado('Este dispositivo no ofrece el inicio de sesión de Google que usa Aura.');
  }
  try {
    final cuenta = await google.authenticate(scopeHint: const [_alcance]);
    final auth = await cuenta.authorizationClient.authorizeScopes(const [_alcance]);
    final respuesta = await dio.post<dynamic>(
      endpointBorradores,
      data: {
        'message': {
          'raw': borradorGmailRaw(para: para, asunto: asunto, cuerpo: cuerpo),
        },
      },
      options: Options(
        headers: {'Authorization': 'Bearer ${auth.accessToken}'},
        validateStatus: (codigo) => codigo != null && codigo < 500,
      ),
    );
    if (respuesta.statusCode != 200 || respuesta.data is! Map) {
      throw GmailNoConfigurado(
        'Gmail respondió ${respuesta.statusCode}. El mensaje no se envió; el borrador no quedó creado. ${respuesta.data}',
      );
    }
    return (respuesta.data as Map)['id']?.toString() ?? 'sin identificador';
  } on GoogleSignInException catch (e) {
    throw GmailNoConfigurado('Google no inició sesión (${e.code.name}): ${e.description ?? 'sin detalle'}.');
  }
}

/// Lista asuntos no leídos. No los marca como leídos y no envía nada.
Future<List<String>> listarNoLeidosGmail({
  required Dio dio,
  required String cliente,
}) async {
  final google = GoogleSignIn.instance;
  final id = cliente.trim();
  if (_clienteInicializado != null && _clienteInicializado != id) {
    throw GmailNoConfigurado('Cambió el identificador de Google. Cierre Aura y ábrala de nuevo.');
  }
  if (_clienteInicializado == null) {
    await google.initialize(serverClientId: id.isEmpty ? null : id);
    _clienteInicializado = id;
  }
  if (!google.supportsAuthenticate()) {
    throw GmailNoConfigurado('Este dispositivo no ofrece el inicio de sesión de Google que usa Aura.');
  }
  try {
    final cuenta = await google.authenticate(scopeHint: const [_alcanceLectura]);
    final auth = await cuenta.authorizationClient.authorizeScopes(const [_alcanceLectura]);
    final lista = await dio.get<dynamic>(
      'https://gmail.googleapis.com/gmail/v1/users/me/messages',
      queryParameters: {'q': 'is:unread', 'maxResults': 8},
      options: Options(
        headers: {'Authorization': 'Bearer ${auth.accessToken}'},
        validateStatus: (codigo) => codigo != null && codigo < 500,
      ),
    );
    if (lista.statusCode == 403) {
      throw GmailNoConfigurado(
        'Gmail rechazó la lectura. El proyecto de Cloud necesita el alcance gmail.readonly, además de gmail.compose. No marqué correos como leídos y no envié nada.',
      );
    }
    if (lista.statusCode != 200 || lista.data is! Map) {
      throw GmailNoConfigurado('Gmail respondió ${lista.statusCode}. No invento el buzón.');
    }
    final mensajes = (lista.data as Map)['messages'];
    if (mensajes is! List || mensajes.isEmpty) return const [];
    final asuntos = <String>[];
    for (final item in mensajes.take(8)) {
      if (item is! Map || item['id'] == null) continue;
      final detalle = await dio.get<dynamic>(
        'https://gmail.googleapis.com/gmail/v1/users/me/messages/${item['id']}',
        queryParameters: {'format': 'metadata', 'metadataHeaders': 'Subject'},
        options: Options(
          headers: {'Authorization': 'Bearer ${auth.accessToken}'},
          validateStatus: (codigo) => codigo != null && codigo < 500,
        ),
      );
      if (detalle.data is! Map) continue;
      final payload = (detalle.data as Map)['payload'];
      if (payload is! Map) continue;
      final headers = payload['headers'];
      String asunto = 'sin asunto';
      if (headers is List) {
        for (final h in headers) {
          if (h is Map && h['name'] == 'Subject' && h['value'] != null) asunto = h['value'].toString();
        }
      }
      asuntos.add(asunto);
    }
    return asuntos;
  } on GoogleSignInException catch (e) {
    throw GmailNoConfigurado('Google no inició sesión (${e.code.name}): ${e.description ?? 'sin detalle'}.');
  }
}
