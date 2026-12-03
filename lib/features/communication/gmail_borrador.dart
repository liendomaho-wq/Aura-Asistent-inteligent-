import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../fase2/logica_fase2.dart';

class GmailNoConfigurado implements Exception {
  GmailNoConfigurado(this.mensaje);
  final String mensaje;
}

const _alcance = 'https://www.googleapis.com/auth/gmail.compose';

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
