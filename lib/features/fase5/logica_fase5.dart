const avisoNoPublica = 'Aura no publica este texto en redes. Solo abre la hoja de compartir si usted confirma.';

const monedasTrabajo = {'USD', 'VES'};

const estadosTrabajo = {'presupuesto', 'en_curso', 'entregado', 'cobrado'};

class PedidoTrabajo {
  const PedidoTrabajo({required this.titulo, this.cliente, this.monto, this.moneda = 'USD'});
  final String titulo;
  final String? cliente;
  final double? monto;
  final String moneda;
}

class LineaCobro {
  const LineaCobro({required this.moneda, required this.monto, required this.cobrado});
  final String moneda;
  final double monto;
  final bool cobrado;
}

class ResumenCobro {
  const ResumenCobro({required this.moneda, required this.cobrado, required this.pendiente});
  final String moneda;
  final double cobrado;
  final double pendiente;
}

class EstadoRepaso {
  const EstadoRepaso({
    required this.facilidad,
    required this.intervaloDias,
    required this.repeticiones,
    required this.proxima,
  });
  final double facilidad;
  final int intervaloDias;
  final int repeticiones;
  final DateTime proxima;
}

/// Palabras separadas por espacio. No es un análisis lingüístico.
int contarPalabras(String texto) {
  final limpio = texto.trim();
  if (limpio.isEmpty) return 0;
  return limpio.split(RegExp(r'\s+')).length;
}

/// Minutos a 200 palabras por minuto. Es un cálculo, no la velocidad de quien lee.
int minutosLectura(int palabras) {
  if (palabras <= 0) return 0;
  return (palabras / 200).ceil();
}

int? minutosEntre(DateTime inicio, DateTime fin) {
  final diferencia = fin.difference(inicio);
  if (diferencia.isNegative) return null;
  return diferencia.inMinutes;
}

String describirMinutos(int minutos) {
  final horas = minutos ~/ 60;
  final resto = minutos % 60;
  if (horas == 0) return '$resto min';
  return '$horas h $resto min';
}

PedidoTrabajo interpretarPedidoTrabajo(String frase) {
  var texto = frase.trim().replaceAll(RegExp(r'\s+'), ' ');
  double? monto;
  var moneda = 'USD';
  final dinero = RegExp(r'\bpor\s+(\d+(?:[.,]\d+)?)\s*(dolares|dolar|usd|bolivares|bs|ves)?\b').firstMatch(texto);
  if (dinero != null) {
    monto = double.tryParse(dinero.group(1)!.replaceAll(',', '.'));
    final marca = dinero.group(2);
    if (marca != null && (marca.startsWith('b') || marca == 'ves')) moneda = 'VES';
    texto = '${texto.substring(0, dinero.start)} ${texto.substring(dinero.end)}'.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
  final partes = texto.split(' para ');
  final titulo = partes.first.trim();
  final cliente = partes.length > 1 ? partes.sublist(1).join(' para ').trim() : '';
  return PedidoTrabajo(
    titulo: titulo,
    cliente: cliente.isEmpty ? null : cliente,
    monto: monto,
    moneda: moneda,
  );
}

List<ResumenCobro> resumirCobros(List<LineaCobro> lineas) {
  final cobrado = <String, double>{};
  final pendiente = <String, double>{};
  for (final linea in lineas) {
    if (!monedasTrabajo.contains(linea.moneda)) continue;
    if (linea.cobrado) {
      cobrado[linea.moneda] = (cobrado[linea.moneda] ?? 0) + linea.monto;
    } else {
      pendiente[linea.moneda] = (pendiente[linea.moneda] ?? 0) + linea.monto;
    }
  }
  final monedas = {...cobrado.keys, ...pendiente.keys}.toList()..sort();
  return [
    for (final moneda in monedas)
      ResumenCobro(moneda: moneda, cobrado: cobrado[moneda] ?? 0, pendiente: pendiente[moneda] ?? 0),
  ];
}

/// «La sabía» vale 5 y «no la sabía» vale 1 en SM-2. No hay una escala que el usuario no dijo.
EstadoRepaso aplicarRepaso({
  required bool sabia,
  required double facilidad,
  required int intervaloDias,
  required int repeticiones,
  required DateTime ahora,
}) {
  final calidad = sabia ? 5 : 1;
  var ease = facilidad + (0.1 - (5 - calidad) * (0.08 + (5 - calidad) * 0.02));
  if (ease < 1.3) ease = 1.3;
  final int reps;
  final int intervalo;
  if (!sabia) {
    reps = 0;
    intervalo = 1;
  } else {
    reps = repeticiones + 1;
    if (repeticiones <= 0) {
      intervalo = 1;
    } else if (repeticiones == 1) {
      intervalo = 6;
    } else {
      intervalo = (intervaloDias * ease).round().clamp(1, 3650);
    }
  }
  final dia = DateTime(ahora.year, ahora.month, ahora.day);
  return EstadoRepaso(
    facilidad: ease,
    intervaloDias: intervalo,
    repeticiones: reps,
    proxima: dia.add(Duration(days: intervalo)),
  );
}

String csvCampo(String valor) {
  if (valor.contains(',') || valor.contains('"') || valor.contains('\n') || valor.contains('\r')) {
    return '"${valor.replaceAll('"', '""')}"';
  }
  return valor;
}

String csvTabla(List<String> encabezado, List<List<String>> filas) {
  final lineas = <String>[
    encabezado.map(csvCampo).join(','),
    for (final fila in filas) fila.map(csvCampo).join(','),
  ];
  return lineas.join('\n');
}

/// Solo http o https con host. Rechaza otros esquemas.
Uri? enlaceHttp(String texto) {
  final uri = Uri.tryParse(texto.trim());
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  return uri;
}

String textoPresupuesto({
  required String cliente,
  required String titulo,
  double? monto,
  String moneda = 'USD',
  int minutos = 0,
}) {
  final precio = monto == null ? 'Sin monto anotado.' : 'Monto anotado: $monto $moneda. No convertí la moneda.';
  return 'Presupuesto local\n'
      'Cliente: $cliente\n'
      'Trabajo: $titulo\n'
      '$precio\n'
      'Tiempo cerrado: ${describirMinutos(minutos)}.\n'
      'No es una factura fiscal y no se envió a nadie.\n'
      '$avisoNoPublica';
}
