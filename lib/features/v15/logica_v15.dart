import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

const avisoNoPublica = 'Aura no publica esto en redes.';
const avisoNoMedico = 'No es un diagnóstico médico.';
const avisoNoAntivirus = 'Esto no es un antivirus ni lee Play Protect.';

const personalidades = {'formal', 'casual', 'coach'};

String textoPersonalidad(String modo) {
  switch (modo) {
    case 'casual':
      return 'Tono cercano y breve, siempre de usted. No use jerga ni trate de tú.';
    case 'coach':
      return 'Tono de entrenador: una observación concreta y un siguiente paso. Siempre de usted. No invente métricas.';
    default:
      return 'Tono de mayordomo, formal y breve. Siempre de usted.';
  }
}

String modeloDeTarea(Map<String, String> mapa, String tarea, String porDefecto) {
  final id = mapa[tarea]?.trim() ?? '';
  if (id.isEmpty) return porDefecto;
  return id;
}

String generarContrasena(int longitud, Random aleatorio) {
  final n = longitud.clamp(12, 64);
  const grupos = ['abcdefghijkmnopqrstuvwxyz', 'ABCDEFGHJKLMNPQRSTUVWXYZ', '23456789', r'!@#%*+-='];
  final todas = grupos.join();
  final chars = <String>[
    for (final grupo in grupos) grupo[aleatorio.nextInt(grupo.length)],
    for (var i = grupos.length; i < n; i++) todas[aleatorio.nextInt(todas.length)],
  ]..shuffle(aleatorio);
  return chars.join();
}

const _palabrasFrase = [
  'aurora', 'brisa', 'cedro', 'duna', 'esfera', 'faro', 'granito', 'horizonte',
  'isla', 'jade', 'lago', 'marea', 'nube', 'olivo', 'puente', 'quena',
  'rio', 'sol', 'tallo', 'uva', 'valle', 'yunque', 'zarza', 'ambar',
];

String fraseSegura(int palabras, Random aleatorio) {
  final n = palabras.clamp(4, 8);
  return [for (var i = 0; i < n; i++) _palabrasFrase[aleatorio.nextInt(_palabrasFrase.length)]].join('-');
}

class ResultadoTarifa {
  const ResultadoTarifa({required this.bruto, required this.comision, required this.neto, required this.porcentaje});
  final double bruto;
  final double comision;
  final double neto;
  final double porcentaje;
}

ResultadoTarifa? calcularTarifa(double bruto, double porcentaje) {
  if (bruto < 0 || porcentaje < 0 || porcentaje > 80) return null;
  final comision = bruto * porcentaje / 100;
  return ResultadoTarifa(bruto: bruto, comision: comision, neto: bruto - comision, porcentaje: porcentaje);
}

class SenalPhishing {
  const SenalPhishing(this.motivo);
  final String motivo;
}

List<SenalPhishing> senalesPhishing(String texto) {
  final n = texto.toLowerCase();
  final senales = <SenalPhishing>[];
  if (n.contains('http://')) senales.add(const SenalPhishing('Hay un enlace sin cifrado (http).'));
  if (RegExp(r'\b(bit\.ly|tinyurl|t\.co|rb\.gy)\b').hasMatch(n)) {
    senales.add(const SenalPhishing('Hay un acortador. No se ve el destino.'));
  }
  if (RegExp(r'\b(clave|contrasena|contraseña|codigo|código|verificar su cuenta|premio|ganaste)\b').hasMatch(n) &&
      n.contains('http')) {
    senales.add(const SenalPhishing('Pide un dato sensible y trae un enlace.'));
  }
  if (RegExp(r'\b(urgente|ultima advertencia|última advertencia|cuenta bloqueada|suspendida)\b').hasMatch(n)) {
    senales.add(const SenalPhishing('Aprieta con urgencia. No demuestra que sea real.'));
  }
  return senales;
}

String? huecoDeNota(String texto) {
  final frase = texto.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (frase.length < 12) return null;
  final palabras = frase.split(' ');
  final larga = palabras.where((p) => p.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '').length >= 5).toList();
  if (larga.isEmpty) return null;
  final elegida = larga[larga.length ~/ 2];
  return frase.replaceFirst(elegida, '_____');
}

class CalidadTraduccion {
  const CalidadTraduccion({required this.identicas, required this.relacion});
  final bool identicas;
  final double relacion;
}

CalidadTraduccion compararTraduccion(String original, String traduccion) {
  final a = original.trim();
  final b = traduccion.trim();
  final relacion = a.isEmpty ? 0.0 : b.length / a.length;
  return CalidadTraduccion(identicas: a.isNotEmpty && a == b, relacion: relacion);
}

String? srtDesdeMarcas(List<({String texto, int inicioMs, int finMs})> marcas) {
  if (marcas.isEmpty) return null;
  final buffer = StringBuffer();
  for (var i = 0; i < marcas.length; i++) {
    final m = marcas[i];
    if (m.finMs < m.inicioMs || m.texto.trim().isEmpty) return null;
    buffer
      ..writeln(i + 1)
      ..writeln('${_srt(m.inicioMs)} --> ${_srt(m.finMs)}')
      ..writeln(m.texto.trim())
      ..writeln();
  }
  return buffer.toString();
}

String _srt(int ms) {
  final h = ms ~/ 3600000;
  final m = (ms % 3600000) ~/ 60000;
  final s = (ms % 60000) ~/ 1000;
  final f = ms % 1000;
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(h)}:${dos(m)}:${dos(s)},${f.toString().padLeft(3, '0')}';
}

bool esIpPrivada(String ip) {
  final partes = ip.split('.');
  if (partes.length != 4) return false;
  final n = partes.map(int.tryParse).toList();
  if (n.any((p) => p == null || p < 0 || p > 255)) return false;
  final a = n[0]!;
  final b = n[1]!;
  if (a == 10 || a == 127) return true;
  if (a == 192 && b == 168) return true;
  if (a == 172 && b >= 16 && b <= 31) return true;
  return false;
}

int? jitterMs(List<int> muestras) {
  if (muestras.length < 2) return null;
  var suma = 0;
  for (var i = 1; i < muestras.length; i++) {
    suma += (muestras[i] - muestras[i - 1]).abs();
  }
  return suma ~/ (muestras.length - 1);
}

double? diasHastaLlenar({
  required int libresAntes,
  required DateTime antes,
  required int libresAhora,
  required DateTime ahora,
}) {
  final horas = ahora.difference(antes).inMinutes / 60;
  if (horas < 1) return null;
  final consumo = libresAntes - libresAhora;
  if (consumo <= 0) return null;
  return (libresAhora / (consumo / horas)) / 24;
}

String textoCiclos(Object? ciclos) {
  if (ciclos is int && ciclos >= 0) return 'Android informa $ciclos ciclos de carga.';
  return 'Android no informó los ciclos de la batería. No los estimo.';
}

String? avisoCarga80({required int nivel, required bool cargando}) {
  if (cargando && nivel >= 80 && nivel < 100) {
    return 'La batería está al $nivel % y sigue cargando. Si quiere cuidarla, puede desconectar cerca del 80 %. No medí si el cable es lento.';
  }
  return null;
}

bool esCaida(double magnitud) => magnitud >= 30;

String textoCaida(bool detectada, double magnitud) => detectada
    ? 'El acelerómetro pasó de ${magnitud.toStringAsFixed(1)} m/s². $avisoNoMedico Solo medí mientras Aura estaba abierta.'
    : 'En esta ventana no vi un golpe fuerte (máximo ${magnitud.toStringAsFixed(1)} m/s²). $avisoNoMedico No vigilo con la pantalla apagada.';

String cargaQrTexto(String texto) => texto.trim();

String cargaQrWifi({required String ssid, required String clave, String seguridad = 'WPA'}) {
  final tipo = seguridad.toUpperCase() == 'NOPASS' ? 'nopass' : 'WPA';
  return 'WIFI:T:$tipo;S:${ssid.replaceAll(';', '')};P:${clave.replaceAll(';', '')};;';
}

String cargaQrContacto({required String nombre, required String telefono}) =>
    'MECARD:N:${nombre.replaceAll(';', '')};TEL:${telefono.replaceAll(RegExp(r'[^\d+]'), '')};;';

String? bonitoJson(String texto) {
  try {
    final valor = jsonDecode(texto);
    return const JsonEncoder.withIndent('  ').convert(valor);
  } catch (_) {
    return null;
  }
}

String? jsonDesdeCsv(String csv) {
  final lineas = csv.trim().split(RegExp(r'\r?\n')).where((l) => l.trim().isNotEmpty).toList();
  if (lineas.length < 2) return null;
  final encabezado = _csvCampos(lineas.first);
  final filas = [
    for (final linea in lineas.skip(1))
      {
        for (var i = 0; i < encabezado.length; i++)
          encabezado[i]: i < _csvCampos(linea).length ? _csvCampos(linea)[i] : '',
      },
  ];
  return const JsonEncoder.withIndent('  ').convert(filas);
}

List<String> _csvCampos(String linea) {
  final campos = <String>[];
  final actual = StringBuffer();
  var comillas = false;
  for (var i = 0; i < linea.length; i++) {
    final c = linea[i];
    if (c == '"') {
      if (comillas && i + 1 < linea.length && linea[i + 1] == '"') {
        actual.write('"');
        i++;
      } else {
        comillas = !comillas;
      }
    } else if (c == ',' && !comillas) {
      campos.add(actual.toString());
      actual.clear();
    } else {
      actual.write(c);
    }
  }
  campos.add(actual.toString());
  return campos;
}

String base64DeTexto(String texto) => base64Encode(utf8.encode(texto));

String? textoDeBase64(String texto) {
  try {
    return utf8.decode(base64Decode(texto.trim()));
  } catch (_) {
    return null;
  }
}

String? detectarIdiomaSimple(String texto) {
  final n = texto.toLowerCase();
  const es = [' el ', ' la ', ' de ', ' que ', ' los ', ' las ', ' una ', ' con '];
  const en = [' the ', ' and ', ' of ', ' to ', ' in ', ' is ', ' for ', ' you '];
  final marcado = ' $n ';
  final puntosEs = es.where(marcado.contains).length;
  final puntosEn = en.where(marcado.contains).length;
  if (puntosEs == 0 && puntosEn == 0) return null;
  if (puntosEs == puntosEn) return null;
  return puntosEs > puntosEn ? 'es' : 'en';
}

class NodoMapa {
  const NodoMapa(this.texto, this.hijos);
  final String texto;
  final List<NodoMapa> hijos;
}

List<NodoMapa> mapaDesdeLineas(String texto) {
  final lineas = texto.split('\n').map((l) => l.trimRight()).where((l) => l.trim().isNotEmpty).toList();
  if (lineas.isEmpty) return const [];
  final raiz = <NodoMapa>[];
  final pila = <({int nivel, List<NodoMapa> lista})>[(nivel: -1, lista: raiz)];
  for (final linea in lineas) {
    final sangria = RegExp(r'^ *').firstMatch(linea)!.group(0)!.length;
    final nivel = sangria ~/ 2;
    final limpio = linea.trim().replaceFirst(RegExp(r'^[-*]\s*'), '');
    while (pila.length > 1 && pila.last.nivel >= nivel) {
      pila.removeLast();
    }
    final nodo = NodoMapa(limpio, []);
    pila.last.lista.add(nodo);
    pila.add((nivel: nivel, lista: nodo.hijos));
  }
  return raiz;
}

double? montoEnTexto(String texto) {
  final match = RegExp(r'(\d{1,7}(?:[.,]\d{2}))').firstMatch(texto.replaceAll(' ', ''));
  if (match == null) return null;
  return double.tryParse(match.group(1)!.replaceAll(',', '.'));
}

Uint8List construirPdf(String titulo, List<String> lineas) {
  final comandos = StringBuffer()
    ..writeln('BT /F1 16 Tf 48 800 Td (${_pdf(titulo)}) Tj ET');
  var y = 770;
  for (final linea in lineas) {
    if (y < 48) break;
    comandos.writeln('BT /F1 11 Tf 48 $y Td (${_pdf(linea)}) Tj ET');
    y -= 16;
  }
  final flujo = comandos.toString();
  final objetos = <String>[
    '1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n',
    '2 0 obj << /Type /Pages /Count 1 /Kids [3 0 R] >> endobj\n',
    '3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >> endobj\n',
    '4 0 obj << /Length ${flujo.length} >> stream\n$flujo\nendstream endobj\n',
    '5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >> endobj\n',
  ];
  final buffer = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[0];
  for (final objeto in objetos) {
    offsets.add(buffer.length);
    buffer.write(objeto);
  }
  final inicio = buffer.length;
  buffer.writeln('xref');
  buffer.writeln('0 ${objetos.length + 1}');
  buffer.writeln('0000000000 65535 f ');
  for (final offset in offsets.skip(1)) {
    buffer.writeln('${offset.toString().padLeft(10, '0')} 00000 n ');
  }
  buffer
    ..writeln('trailer << /Size ${objetos.length + 1} /Root 1 0 R >>')
    ..writeln('startxref')
    ..writeln(inicio)
    ..write('%%EOF');
  return Uint8List.fromList(latin1.encode(buffer.toString()));
}

String _pdf(String texto) {
  final limpio = texto.replaceAll('\\', r'\\').replaceAll('(', r'\(').replaceAll(')', r'\)');
  final bytes = <int>[];
  for (final rune in limpio.runes) {
    const mapa = {
      0xE1: 0xE1, 0xE9: 0xE9, 0xED: 0xED, 0xF3: 0xF3, 0xFA: 0xFA, 0xF1: 0xF1, 0xFC: 0xFC,
      0xC1: 0xC1, 0xC9: 0xC9, 0xCD: 0xCD, 0xD3: 0xD3, 0xDA: 0xDA, 0xD1: 0xD1,
      0xBF: 0xBF, 0xA1: 0xA1,
    };
    if (rune == 0xE1 || rune == 0xE9 || rune == 0xED || rune == 0xF3 || rune == 0xFA || rune == 0xF1 || rune == 0xFC ||
        rune == 0xC1 || rune == 0xC9 || rune == 0xCD || rune == 0xD3 || rune == 0xDA || rune == 0xD1 ||
        rune == 0xBF || rune == 0xA1) {
      bytes.add(mapa[rune]!);
    } else if (rune >= 32 && rune < 127) {
      bytes.add(rune);
    } else {
      bytes.add(0x3F);
    }
  }
  return latin1.decode(bytes);
}

Future<String> sha1Hex(String texto) async {
  final hash = await Sha1().hash(utf8.encode(texto));
  return hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

Future<String> totp(String secretoBase32, DateTime instante) async {
  final clave = _base32(secretoBase32);
  if (clave == null || clave.isEmpty) {
    throw const FormatException('El secreto no es Base32.');
  }
  final contador = instante.millisecondsSinceEpoch ~/ 1000 ~/ 30;
  final datos = Uint8List(8);
  var resto = contador;
  for (var i = 7; i >= 0; i--) {
    datos[i] = resto & 0xff;
    resto >>= 8;
  }
  final mac = await Hmac.sha1().calculateMac(datos, secretKey: SecretKey(clave));
  final bytes = mac.bytes;
  final offset = bytes.last & 0x0f;
  final bin = ((bytes[offset] & 0x7f) << 24) |
      ((bytes[offset + 1] & 0xff) << 16) |
      ((bytes[offset + 2] & 0xff) << 8) |
      (bytes[offset + 3] & 0xff);
  return (bin % 1000000).toString().padLeft(6, '0');
}

Uint8List? _base32(String entrada) {
  const alfabeto = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  final limpio = entrada.toUpperCase().replaceAll(RegExp(r'[^A-Z2-7]'), '');
  if (limpio.isEmpty) return null;
  var buffer = 0;
  var bits = 0;
  final salida = <int>[];
  for (final codigo in limpio.codeUnits) {
    final valor = alfabeto.indexOf(String.fromCharCode(codigo));
    if (valor < 0) return null;
    buffer = (buffer << 5) | valor;
    bits += 5;
    if (bits >= 8) {
      salida.add((buffer >> (bits - 8)) & 0xff);
      bits -= 8;
    }
  }
  return Uint8List.fromList(salida);
}

List<String> tareasEnTranscripcion(String texto) {
  final pistas = <String>[];
  for (final linea in texto.split(RegExp(r'[\n.]'))) {
    final limpia = linea.trim();
    if (limpia.length < 8) continue;
    final n = limpia.toLowerCase();
    if (n.contains('hay que') || n.contains('pendiente') || n.contains('queda') || n.startsWith('tarea')) {
      pistas.add(limpia);
    }
  }
  return pistas.take(8).toList();
}

String sugerenciaRam({required int? libresMb, required int? totalMb, required bool baja}) {
  if (baja) return 'Android marca memoria baja. Cerrar aplicaciones que no use puede aliviarla. No cierro ninguna sola.';
  if (libresMb != null && totalMb != null && totalMb > 0 && libresMb / totalMb < 0.15) {
    return 'Queda poca memoria libre ($libresMb de $totalMb MB). No cerré aplicaciones.';
  }
  return 'La memoria no está en el umbral bajo que informa Android. No sugiero cerrar nada.';
}
