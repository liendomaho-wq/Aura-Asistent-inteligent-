/// Utilidades de texto en español.
library;

const _acentos = {
  'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u',
  'Á': 'a', 'É': 'e', 'Í': 'i', 'Ó': 'o', 'Ú': 'u', 'Ü': 'u',
};

/// Minúsculas, sin tildes y con espacios simples. Conserva la ñ.
String normalizar(String texto) {
  final b = StringBuffer();
  for (final r in texto.runes) {
    final c = String.fromCharCode(r);
    b.write(_acentos[c] ?? c.toLowerCase());
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Números escritos en palabras más comunes (para "pon la alarma a las siete").
const numerosPalabra = {
  'cero': 0, 'un': 1, 'uno': 1, 'una': 1, 'dos': 2, 'tres': 3, 'cuatro': 4,
  'cinco': 5, 'seis': 6, 'siete': 7, 'ocho': 8, 'nueve': 9, 'diez': 10,
  'once': 11, 'doce': 12, 'trece': 13, 'catorce': 14, 'quince': 15,
  'dieciseis': 16, 'diecisiete': 17, 'dieciocho': 18, 'diecinueve': 19,
  'veinte': 20, 'treinta': 30, 'cuarenta': 40, 'cincuenta': 50,
  'sesenta': 60, 'noventa': 90, 'cien': 100, 'media': 30,
};

/// Convierte "5", "cinco" o "5,5" en número.
double? numeroDesde(String token) {
  final t = normalizar(token).replaceAll(',', '.');
  final d = double.tryParse(t);
  if (d != null) return d;
  final p = numerosPalabra[t];
  return p?.toDouble();
}

/// Formatea bytes en una cadena legible.
String formatearBytes(num bytes) {
  const unidades = ['B', 'KB', 'MB', 'GB', 'TB'];
  var v = bytes.toDouble();
  var i = 0;
  while (v >= 1024 && i < unidades.length - 1) {
    v /= 1024;
    i++;
  }
  return '${v.toStringAsFixed(v >= 10 || i == 0 ? 0 : 1)} ${unidades[i]}';
}
