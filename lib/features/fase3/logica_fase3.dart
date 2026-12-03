import 'dart:convert';

const accionesDeRutina = {
  'abrir_ajuste',
  'abrir_app',
  'global',
  'linterna',
  'volumen',
  'no_molestar',
};

const accionesGlobales = {
  'notificaciones',
  'ajustes_rapidos',
  'recientes',
  'inicio',
  'atras',
  'captura',
  'bloquear',
};

class PasoRutina {
  const PasoRutina(this.accion, this.datos);
  final String accion;
  final Map<String, String> datos;

  Map<String, dynamic> toJson() => {'accion': accion, ...datos};
}

class RutinaInvalida implements Exception {
  RutinaInvalida(this.mensaje);
  final String mensaje;
}

/// Rechaza publicar, enviar o llamar. Esos pasos no se guardan.
List<PasoRutina> interpretarPasos(Iterable<dynamic> entrada) {
  final crudos = entrada.toList();
  if (crudos.isEmpty) {
    throw RutinaInvalida('La rutina no tiene pasos.');
  }
  if (crudos.length > 8) {
    throw RutinaInvalida('Una rutina admite como máximo 8 pasos.');
  }
  return [for (final crudo in crudos) _paso(crudo)];
}

PasoRutina _paso(dynamic crudo) {
  if (crudo is! Map) throw RutinaInvalida('Un paso no es un objeto.');
  final mapa = Map<String, dynamic>.from(crudo);
  final accion = mapa['accion']?.toString() ?? '';
  if (accion == 'publicar' || accion == 'compartir' || accion == 'sms' || accion == 'llamar') {
    throw RutinaInvalida('Una rutina no puede publicar, compartir, enviar SMS ni llamar.');
  }
  if (!accionesDeRutina.contains(accion)) {
    throw RutinaInvalida('No conozco el paso «$accion».');
  }
  final datos = <String, String>{};
  for (final entrada in mapa.entries) {
    if (entrada.key == 'accion' || entrada.value == null) continue;
    datos[entrada.key] = entrada.value.toString();
  }
  if (accion == 'global' && !accionesGlobales.contains(datos['cual'] ?? '')) {
    throw RutinaInvalida('La acción global no es válida.');
  }
  if (accion == 'volumen') {
    final n = int.tryParse(datos['porcentaje'] ?? '');
    if (n == null || n < 0 || n > 100) {
      throw RutinaInvalida('El volumen tiene que ser un porcentaje entre 0 y 100.');
    }
  }
  if (accion == 'abrir_ajuste' && (datos['ajuste'] ?? '').isEmpty) {
    throw RutinaInvalida('Falta el ajuste que hay que abrir.');
  }
  if (accion == 'abrir_app' && (datos['nombre'] ?? '').isEmpty) {
    throw RutinaInvalida('Falta el nombre de la aplicación.');
  }
  return PasoRutina(accion, datos);
}

String pasosAJson(List<PasoRutina> pasos) => jsonEncode([for (final p in pasos) p.toJson()]);

List<PasoRutina> pasosDesdeJson(String json) {
  final lista = jsonDecode(json);
  if (lista is! List) throw RutinaInvalida('Los pasos guardados no son una lista.');
  return interpretarPasos(lista);
}

bool pasoSensible(PasoRutina paso) =>
    paso.accion == 'no_molestar' || (paso.accion == 'global' && paso.datos['cual'] == 'bloquear');

bool disparaPorBateria({required int? nivel, required int? umbral}) {
  if (nivel == null || umbral == null) return false;
  if (umbral < 1 || umbral > 100) return false;
  return nivel <= umbral;
}

String describirPaso(PasoRutina paso) {
  switch (paso.accion) {
    case 'abrir_ajuste':
      return 'Abrir ajuste ${paso.datos['ajuste']}';
    case 'abrir_app':
      return 'Abrir ${paso.datos['nombre']}';
    case 'global':
      return 'Acción ${paso.datos['cual']}';
    case 'linterna':
      return paso.datos['encender'] == 'false' ? 'Apagar la linterna' : 'Encender la linterna';
    case 'volumen':
      return 'Volumen ${paso.datos['flujo'] ?? 'media'} al ${paso.datos['porcentaje']} %';
    case 'no_molestar':
      return paso.datos['activar'] == 'false' ? 'Quitar no molestar' : 'Activar no molestar';
    default:
      return paso.accion;
  }
}

/// Escala que Android acepta en esta versión: entre 0,85 y 1,30.
double limitarEscalaTexto(double pedida) => pedida.clamp(0.85, 1.30);

String describirTermico(String? estado) {
  switch (estado) {
    case 'normal':
      return 'El teléfono informa temperatura normal.';
    case 'leve':
      return 'Hay un calentamiento leve.';
    case 'moderado':
      return 'El calentamiento es moderado.';
    case 'severo':
    case 'critico':
    case 'emergencia':
    case 'apagado':
      return 'Android informa un estado térmico grave: $estado.';
    case null:
      return 'Este Android no informa el estado térmico.';
    default:
      return 'Estado térmico no reconocido: $estado.';
  }
}

const presetNoche = [
  {'accion': 'volumen', 'flujo': 'media', 'porcentaje': '20'},
  {'accion': 'no_molestar', 'activar': 'true'},
];

const presetAhorro = [
  {'accion': 'linterna', 'encender': 'false'},
  {'accion': 'abrir_ajuste', 'ajuste': 'ahorro_bateria'},
];

bool quierePublicarEnRedes(String frase) {
  final n = frase.toLowerCase();
  const redes = ['instagram', 'twitter', 'tiktok', 'facebook', 'x.com', 'hilo de x'];
  final publicar = n.contains('publica') || n.contains('publicar') || n.contains('postea') || n.contains('postear');
  if (!publicar) return false;
  return redes.any(n.contains) || n.contains('redes') || n.contains('red social');
}
