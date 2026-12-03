import 'dart:convert';

import '../../core/texto.dart';

/// Frase de activación. La gramática de Vosk incluye estas formas y «[unk]».
bool esPalabraActivacion(String texto) {
  final n = normalizar(textoDeVosk(texto));
  return n.contains('oye aura') || n.contains('hola aura');
}

/// El usuario quiere cerrar el modo seguimiento.
bool esCierreSeguimiento(String texto) {
  final n = normalizar(texto);
  return n == 'para' ||
      n.contains('eso es todo') ||
      n.contains('gracias aura') ||
      n.contains('silencio') ||
      n.contains('deja de escuchar');
}

/// Vosk entrega JSON (`{"text":"..."}` o `{"partial":"..."}`) o texto plano.
String textoDeVosk(String crudo) {
  final t = crudo.trim();
  if (!t.startsWith('{')) return t;
  try {
    final json = jsonDecode(t);
    if (json is Map) {
      return (json['text'] ?? json['partial'] ?? '').toString();
    }
  } catch (_) {
    return t;
  }
  return t;
}

/// Solo dígitos. Un cero inicial se quita para que 0412… coincida con 58 412….
String digitosTelefono(String? numero) {
  final digitos = (numero ?? '').replaceAll(RegExp(r'\D'), '');
  if (digitos.startsWith('0')) return digitos.substring(1);
  return digitos;
}

/// Misma regla que ReglasLlamada.silenciar en Kotlin.
bool silenciarLlamada({
  required String? numero,
  required bool bloquearDesconocidos,
  required Iterable<String> bloqueados,
}) {
  final n = digitosTelefono(numero);
  if (n.isEmpty) return bloquearDesconocidos;
  for (final crudo in bloqueados) {
    final b = digitosTelefono(crudo);
    if (b.isEmpty) continue;
    if (n == b || (n.length >= 7 && b.length >= 7 && (n.endsWith(b) || b.endsWith(n)))) {
      return true;
    }
  }
  return false;
}

double similitudCoseno(List<double> a, List<double> b) {
  if (a.isEmpty || a.length != b.length) return 0;
  var producto = 0.0;
  var normaA = 0.0;
  var normaB = 0.0;
  for (var i = 0; i < a.length; i++) {
    producto += a[i] * b[i];
    normaA += a[i] * a[i];
    normaB += b[i] * b[i];
  }
  if (normaA == 0 || normaB == 0) return 0;
  return producto / (sqrt(normaA) * sqrt(normaB));
}

double sqrt(double x) {
  if (x <= 0) return 0;
  var r = x;
  for (var i = 0; i < 12; i++) {
    r = (r + x / r) / 2;
  }
  return r;
}

class NotaPuntuada {
  const NotaPuntuada(this.id, this.titulo, this.contenido, this.puntos);
  final int id;
  final String titulo;
  final String contenido;
  final double puntos;
}

/// Ordena notas que ya tienen vector. Lista vacía si no hay con qué comparar.
List<NotaPuntuada> ordenarPorSimilitud(
  List<({int id, String titulo, String contenido, List<double> vector})> notas,
  List<double> consulta, {
  double umbral = 0.35,
  int limite = 5,
}) {
  final puntuadas = [
    for (final nota in notas)
      NotaPuntuada(nota.id, nota.titulo, nota.contenido, similitudCoseno(consulta, nota.vector)),
  ]..sort((a, b) => b.puntos.compareTo(a.puntos));
  return puntuadas.where((n) => n.puntos >= umbral).take(limite).toList();
}

List<double>? vectorDesdeJson(String? json) {
  if (json == null || json.isEmpty) return null;
  try {
    final lista = jsonDecode(json);
    if (lista is! List) return null;
    return [for (final v in lista) if (v is num) v.toDouble()];
  } catch (_) {
    return null;
  }
}

/// Agrupa el texto visible de las notificaciones. No es el historial del chat.
class ResumenNotificaciones {
  const ResumenNotificaciones(this.lineas, this.voz);
  final List<String> lineas;
  final String voz;
}

ResumenNotificaciones resumirNotificaciones(List<Map<String, dynamic>> avisos) {
  if (avisos.isEmpty) {
    return const ResumenNotificaciones(
      ['No hay notificaciones activas.'],
      'No hay notificaciones activas.',
    );
  }
  final porApp = <String, List<String>>{};
  for (final aviso in avisos) {
    final app = aviso['app']?.toString() ?? 'Aplicación';
    final titulo = aviso['titulo']?.toString() ?? '';
    final texto = aviso['texto']?.toString() ?? '';
    final linea = [titulo, texto].where((t) => t.isNotEmpty).join(' — ');
    porApp.putIfAbsent(app, () => []).add(linea.isEmpty ? '(sin texto)' : linea);
  }
  final lineas = [
    for (final entrada in porApp.entries) '${entrada.key} (${entrada.value.length}): ${entrada.value.take(3).join(' · ')}',
  ];
  return ResumenNotificaciones(
    lineas,
    'Tiene notificaciones de ${porApp.length} ${porApp.length == 1 ? 'aplicación' : 'aplicaciones'}. Es el texto visible, no el chat completo.',
  );
}

/// RFC 822 en base64url, que es lo que Gmail pide en el campo raw de un borrador.
String borradorGmailRaw({required String para, required String asunto, required String cuerpo}) {
  final crudo = 'To: $para\r\n'
      'Subject: $asunto\r\n'
      'MIME-Version: 1.0\r\n'
      'Content-Type: text/plain; charset=utf-8\r\n'
      '\r\n'
      '$cuerpo';
  return base64Url.encode(utf8.encode(crudo)).replaceAll('=', '');
}

enum FasePomodoro { trabajo, descanso }

class EstadoPomodoro {
  const EstadoPomodoro({
    required this.fase,
    required this.segundosRestantes,
    required this.completados,
    this.trabajoSegundos = 25 * 60,
    this.descansoSegundos = 5 * 60,
  });

  final FasePomodoro fase;
  final int segundosRestantes;
  final int completados;
  final int trabajoSegundos;
  final int descansoSegundos;

  EstadoPomodoro tick() {
    if (segundosRestantes > 1) {
      return EstadoPomodoro(
        fase: fase,
        segundosRestantes: segundosRestantes - 1,
        completados: completados,
        trabajoSegundos: trabajoSegundos,
        descansoSegundos: descansoSegundos,
      );
    }
    if (fase == FasePomodoro.trabajo) {
      return EstadoPomodoro(
        fase: FasePomodoro.descanso,
        segundosRestantes: descansoSegundos,
        completados: completados + 1,
        trabajoSegundos: trabajoSegundos,
        descansoSegundos: descansoSegundos,
      );
    }
    return EstadoPomodoro(
      fase: FasePomodoro.trabajo,
      segundosRestantes: trabajoSegundos,
      completados: completados,
      trabajoSegundos: trabajoSegundos,
      descansoSegundos: descansoSegundos,
    );
  }
}

/// Acta local: no resume con un modelo y no inventa asistentes.
String actaLocal({required String titulo, required String transcripcion, required DateTime cuando}) {
  final limpia = transcripcion.trim();
  if (limpia.isEmpty) {
    return 'No hay transcripción. No redacto un acta vacía.';
  }
  final hh = cuando.hour.toString().padLeft(2, '0');
  final mm = cuando.minute.toString().padLeft(2, '0');
  return 'Acta: $titulo\n'
      'Fecha: ${cuando.year}-${cuando.month.toString().padLeft(2, '0')}-${cuando.day.toString().padLeft(2, '0')} $hh:$mm\n'
      'Transcripción (sin separar voces; el teléfono no identificó hablantes):\n$limpia';
}

int rachaHabito(Iterable<String> dias, DateTime hoy) {
  final conjunto = dias.toSet();
  var cuenta = 0;
  var cursor = DateTime(hoy.year, hoy.month, hoy.day);
  while (conjunto.contains(_dia(cursor))) {
    cuenta++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return cuenta;
}

String diaLocal(DateTime momento) => _dia(momento);

String _dia(DateTime momento) {
  final m = momento.month.toString().padLeft(2, '0');
  final d = momento.day.toString().padLeft(2, '0');
  return '${momento.year}-$m-$d';
}
