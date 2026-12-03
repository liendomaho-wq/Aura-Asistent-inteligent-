import 'dart:convert';

import 'package:dio/dio.dart';

import '../../core/db/base_datos.dart';
import '../fase2/logica_fase2.dart';
import '../settings/ajustes.dart';

/// Pide un vector a Gemini. Null si no hay clave, el modelo no existe o la red falla.
/// No se inventa un vector.
Future<List<double>?> vectorGemini(Dio dio, AjustesAura ajustes, String texto) async {
  if (!ajustes.tieneGemini) return null;
  final recorte = texto.trim();
  if (recorte.isEmpty) return null;
  final cuerpo = recorte.length > 2000 ? recorte.substring(0, 2000) : recorte;
  try {
    final respuesta = await dio.post<dynamic>(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-embedding-001:embedContent',
      queryParameters: {'key': ajustes.claveGemini},
      data: {
        'content': {
          'parts': [
            {'text': cuerpo},
          ],
        },
      },
      options: Options(validateStatus: (c) => c != null && c < 500, receiveTimeout: const Duration(seconds: 20)),
    );
    if (respuesta.statusCode != 200 || respuesta.data is! Map) return null;
    final valores = ((respuesta.data as Map)['embedding'] as Map?)?['values'];
    if (valores is! List || valores.isEmpty) return null;
    return [for (final v in valores) if (v is num) v.toDouble()];
  } catch (_) {
    return null;
  }
}

Future<bool> guardarVectorNota(BaseDatos db, Dio dio, AjustesAura ajustes, int id, String texto) async {
  final vector = await vectorGemini(dio, ajustes, texto);
  if (vector == null) return false;
  await db.guardarEmbedding(id, jsonEncode(vector));
  return true;
}

/// Null si no hay vectores o no hay clave: el llamador usa la búsqueda por palabras.
Future<List<NotaPuntuada>?> buscarPorVector(
  BaseDatos db,
  Dio dio,
  AjustesAura ajustes,
  String consulta,
) async {
  final conVector = await db.notasParaSemantica();
  if (conVector.isEmpty || !ajustes.tieneGemini) return null;
  final consultaVector = await vectorGemini(dio, ajustes, consulta);
  if (consultaVector == null) return null;
  final notas = [
    for (final nota in conVector)
      if (vectorDesdeJson(nota.embedding) != null)
        (
          id: nota.id,
          titulo: nota.titulo,
          contenido: nota.contenido,
          vector: vectorDesdeJson(nota.embedding)!,
        ),
  ];
  return ordenarPorSimilitud(notas, consultaVector);
}
