import '../../core/texto.dart';
import 'tasa_dolar.dart';

/// Gasto leído de una frase. Null si no hay un monto.
class GastoInterpretado {
  const GastoInterpretado({
    required this.monto,
    required this.moneda,
    required this.descripcion,
    required this.categoria,
  });

  final double monto;

  /// USD o VES.
  final String moneda;
  final String descripcion;
  final String categoria;
}

final _monto = RegExp(
  r'(\d+(?:[.,]\d+)?)\s*(dolares|dolar|usd|bs|bolivares|bolivar|ves)?',
);

/// "gasté 12 dólares en comida", "500 bs de taxi".
GastoInterpretado? interpretarGasto(String frase) {
  final normal = normalizar(frase);
  final coincidencia = _monto.firstMatch(normal);
  if (coincidencia == null) return null;
  final monto = numeroDesde(coincidencia.group(1)!);
  if (monto == null || monto <= 0) return null;
  final unidad = coincidencia.group(2);
  // Sin unidad, si la frase no dice bolívares se anota en dólares y se avisa en la tarjeta.
  final moneda = () {
    if (unidad == null) {
      if (normal.contains('bs') || normal.contains('bolivar')) return 'VES';
      return 'USD';
    }
    if (unidad.startsWith('d') || unidad == 'usd') return 'USD';
    return 'VES';
  }();

  var categoria = 'otro';
  for (final candidata in categoriasGasto) {
    if (normal.contains(candidata)) categoria = candidata;
  }
  const pistas = {
    'mercado': 'comida',
    'restaurante': 'comida',
    'taxi': 'transporte',
    'pasaje': 'transporte',
    'farmacia': 'salud',
    'luz': 'servicios',
    'alquiler': 'hogar',
  };
  for (final pista in pistas.entries) {
    if (normal.contains(pista.key)) categoria = pista.value;
  }

  final descripcion = frase
      .replaceAll(RegExp(r'\b(gaste|gasté|anota|anotar|un|gasto|de|en)\b', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  return GastoInterpretado(
    monto: monto,
    moneda: moneda,
    descripcion: descripcion.isEmpty ? categoria : descripcion,
    categoria: categoria,
  );
}
