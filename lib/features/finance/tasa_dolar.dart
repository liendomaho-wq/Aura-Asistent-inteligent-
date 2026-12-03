/// Lectura de la tasa del dólar en Venezuela.
/// Ninguna de estas fuentes es el Banco Central: son agregadores públicos.
library;

class TasaDolar {
  const TasaDolar({
    required this.bolivaresPorDolar,
    required this.fuente,
    required this.fecha,
    required this.aviso,
  });

  final double bolivaresPorDolar;
  final String fuente;
  final String fecha;
  final String aviso;
}

const avisoTasa =
    'No es una cotización oficial del BCV ni una oferta de compra. '
    'Úsela solo como referencia.';

/// https://ve.dolarapi.com/v1/dolares/oficial
TasaDolar? interpretarDolarApi(Map<String, dynamic> json) {
  final promedio = json['promedio'];
  if (promedio is! num || promedio <= 0) return null;
  return TasaDolar(
    bolivaresPorDolar: promedio.toDouble(),
    fuente: 'DolarApi (ve.dolarapi.com), campo promedio del dólar oficial',
    fecha: json['fechaActualizacion']?.toString() ?? '',
    aviso: avisoTasa,
  );
}

/// https://bcv.today/api/v1/rate.json
TasaDolar? interpretarBcvToday(Map<String, dynamic> json) {
  final usd = json['USD'];
  if (usd is! num || usd <= 0) return null;
  return TasaDolar(
    bolivaresPorDolar: usd.toDouble(),
    fuente: 'bcv.today, copia no oficial de la tasa publicada por el BCV',
    fecha: json['effective_date']?.toString() ?? json['date']?.toString() ?? '',
    aviso: avisoTasa,
  );
}

/// Categorías que Aura reconoce al anotar un gasto.
const categoriasGasto = [
  'comida',
  'transporte',
  'servicios',
  'salud',
  'hogar',
  'otro',
];

String normalizarCategoria(String? texto) {
  final t = (texto ?? '').toLowerCase().trim();
  const alias = {
    'food': 'comida',
    'mercado': 'comida',
    'restaurant': 'comida',
    'restaurante': 'comida',
    'taxi': 'transporte',
    'pasaje': 'transporte',
    'gasolina': 'transporte',
    'luz': 'servicios',
    'internet': 'servicios',
    'telefono': 'servicios',
    'teléfono': 'servicios',
    'farmacia': 'salud',
    'medico': 'salud',
    'médico': 'salud',
    'alquiler': 'hogar',
  };
  final candidato = alias[t] ?? t;
  return categoriasGasto.contains(candidato) ? candidato : 'otro';
}
