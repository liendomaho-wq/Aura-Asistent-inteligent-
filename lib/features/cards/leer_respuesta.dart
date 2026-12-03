import 'dart:convert';

import 'tarjeta.dart';

/// Lo que se lee en voz y la tarjeta, extraídos del JSON del modelo.
class RespuestaVisual {
  const RespuestaVisual({required this.habla, required this.tarjeta});
  final String habla;
  final Tarjeta tarjeta;
}

/// Acepta JSON puro o texto con un JSON dentro. Si no hay JSON, usa el texto tal cual.
RespuestaVisual interpretarRespuestaModelo(String texto, {String? origen}) {
  final limpio = texto.trim();
  final inicio = limpio.indexOf('{');
  final fin = limpio.lastIndexOf('}');
  if (inicio >= 0 && fin > inicio) {
    try {
      final json = jsonDecode(limpio.substring(inicio, fin + 1));
      if (json is Map) {
        final habla = json['habla']?.toString().trim();
        final cruda = json['tarjeta'];
        if (cruda is Map && cruda['tipo'] is String) {
          final datos = cruda['datos'];
          final tarjeta = Tarjeta(
            tipo: cruda['tipo'].toString(),
            titulo: (cruda['titulo']?.toString().trim().isNotEmpty ?? false)
                ? cruda['titulo'].toString()
                : 'Aura',
            datos: datos is Map ? Map<String, dynamic>.from(datos) : const {},
            origen: origen,
          );
          final voz = (habla != null && habla.isNotEmpty)
              ? habla
              : (tarjeta.datos['texto']?.toString() ?? tarjeta.titulo);
          return RespuestaVisual(habla: voz, tarjeta: tarjeta);
        }
        if (habla != null && habla.isNotEmpty) {
          return RespuestaVisual(
            habla: habla,
            tarjeta: Tarjeta.texto('Aura', habla, origen: origen),
          );
        }
      }
    } catch (_) {
      // El modelo no devolvió JSON válido: se muestra el texto.
    }
  }
  final visible = limpio.isEmpty ? 'No recibí una respuesta.' : limpio;
  return RespuestaVisual(
    habla: visible,
    tarjeta: Tarjeta.texto('Aura', visible, origen: origen),
  );
}
