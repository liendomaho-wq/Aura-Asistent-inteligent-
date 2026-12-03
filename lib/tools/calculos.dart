import 'package:math_expressions/math_expressions.dart';

/// Resultado de una operación hecha en el teléfono, sin red.
class ResultadoCalculo {
  const ResultadoCalculo(this.expresion, this.valor);
  final String expresion;
  final double valor;

  String get texto {
    final redondo = valor == valor.roundToDouble();
    final numero = redondo ? valor.toStringAsFixed(0) : valor.toStringAsFixed(4);
    return numero.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
}

final _porcentaje = RegExp(
  r'^(\d+(?:[.,]\d+)?)\s*%\s+de\s+(\d+(?:[.,]\d+)?)$',
  caseSensitive: false,
);

double? _leer(String token) => double.tryParse(token.replaceAll(',', '.'));

/// Evalúa una expresión aritmética. Devuelve null si no es calculable.
ResultadoCalculo? calcularExpresion(String entrada) {
  var texto = entrada.trim().toLowerCase();
  texto = texto.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
  texto = texto.replaceAll(RegExp(r'\s+'), ' ');

  final porcentaje = _porcentaje.firstMatch(texto);
  if (porcentaje != null) {
    final parte = _leer(porcentaje.group(1)!);
    final total = _leer(porcentaje.group(2)!);
    if (parte == null || total == null) return null;
    return ResultadoCalculo(entrada.trim(), total * parte / 100);
  }

  final limpia = texto.replaceAll(',', '.').replaceAll(' ', '');
  if (limpia.isEmpty || !RegExp(r'^[0-9eE+\-*/^().]+$').hasMatch(limpia)) {
    return null;
  }
  try {
    final expresion = GrammarParser().parse(limpia);
    final valor = RealEvaluator().evaluate(expresion);
    if (valor is! num || valor.isNaN || valor.isInfinite) return null;
    return ResultadoCalculo(entrada.trim(), valor.toDouble());
  } catch (_) {
    return null;
  }
}

/// Conversión de unidades hecha con factores fijos. Null si la unidad no existe.
class ConversionUnidades {
  const ConversionUnidades({
    required this.valor,
    required this.desde,
    required this.hacia,
    required this.resultado,
    required this.unidadResultado,
  });

  final double valor;
  final String desde;
  final String hacia;
  final double resultado;
  final String unidadResultado;
}

const _longitud = <String, double>{
  'mm': 0.001,
  'cm': 0.01,
  'm': 1,
  'metro': 1,
  'metros': 1,
  'km': 1000,
  'kilometro': 1000,
  'kilometros': 1000,
  'mi': 1609.344,
  'milla': 1609.344,
  'millas': 1609.344,
  'ft': 0.3048,
  'pie': 0.3048,
  'pies': 0.3048,
  'pulgada': 0.0254,
  'pulgadas': 0.0254,
  'in': 0.0254,
};

const _masa = <String, double>{
  'mg': 0.001,
  'g': 1,
  'gramo': 1,
  'gramos': 1,
  'kg': 1000,
  'kilo': 1000,
  'kilos': 1000,
  'lb': 453.59237,
  'libra': 453.59237,
  'libras': 453.59237,
  'oz': 28.349523125,
  'onza': 28.349523125,
  'onzas': 28.349523125,
};

const _volumen = <String, double>{
  'ml': 0.001,
  'l': 1,
  'litro': 1,
  'litros': 1,
  'gal': 3.785411784,
  'galon': 3.785411784,
  'galones': 3.785411784,
};

const _nombreVisible = <String, String>{
  'mm': 'mm', 'cm': 'cm', 'm': 'm', 'metro': 'm', 'metros': 'm',
  'km': 'km', 'kilometro': 'km', 'kilometros': 'km',
  'mi': 'mi', 'milla': 'mi', 'millas': 'mi',
  'ft': 'ft', 'pie': 'ft', 'pies': 'ft',
  'pulgada': 'in', 'pulgadas': 'in', 'in': 'in',
  'mg': 'mg', 'g': 'g', 'gramo': 'g', 'gramos': 'g',
  'kg': 'kg', 'kilo': 'kg', 'kilos': 'kg',
  'lb': 'lb', 'libra': 'lb', 'libras': 'lb',
  'oz': 'oz', 'onza': 'oz', 'onzas': 'oz',
  'ml': 'ml', 'l': 'l', 'litro': 'l', 'litros': 'l',
  'gal': 'gal', 'galon': 'gal', 'galones': 'gal',
  'c': '°C', 'f': '°F', 'celsius': '°C', 'fahrenheit': '°F',
};

String _clave(String unidad) =>
    unidad.toLowerCase().trim().replaceAll('á', 'a').replaceAll('é', 'e').replaceAll('í', 'i').replaceAll('ó', 'o').replaceAll('ú', 'u').replaceAll('°', '');

ConversionUnidades? convertirUnidades(double valor, String desde, String hacia) {
  final a = _clave(desde);
  final b = _clave(hacia);
  if (a.isEmpty || b.isEmpty) return null;

  final termicas = {'c', 'celsius', 'f', 'fahrenheit'};
  if (termicas.contains(a) || termicas.contains(b)) {
    if (!termicas.contains(a) || !termicas.contains(b)) return null;
    final celsiusOrigen = a == 'f' || a == 'fahrenheit';
    final celsiusDestino = b == 'c' || b == 'celsius';
    final enCelsius = celsiusOrigen ? (valor - 32) * 5 / 9 : valor;
    final resultado = celsiusDestino ? enCelsius : enCelsius * 9 / 5 + 32;
    return ConversionUnidades(
      valor: valor,
      desde: _nombreVisible[a] ?? a,
      hacia: _nombreVisible[b] ?? b,
      resultado: resultado,
      unidadResultado: _nombreVisible[b] ?? b,
    );
  }

  for (final tabla in [_longitud, _masa, _volumen]) {
    final fa = tabla[a];
    final fb = tabla[b];
    if (fa != null && fb != null) {
      return ConversionUnidades(
        valor: valor,
        desde: _nombreVisible[a] ?? a,
        hacia: _nombreVisible[b] ?? b,
        resultado: valor * fa / fb,
        unidadResultado: _nombreVisible[b] ?? b,
      );
    }
  }
  return null;
}

String formatearNumero(double valor) {
  final texto = valor.abs() >= 100
      ? valor.toStringAsFixed(2)
      : valor.toStringAsFixed(4);
  return texto
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
