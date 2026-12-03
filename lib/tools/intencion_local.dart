import '../core/texto.dart';
import '../features/finance/tasa_dolar.dart';
import '../features/reminders/interpretar_aviso.dart';
import 'calculos.dart';

/// Intención que se resuelve en el teléfono, sin llamar a ningún modelo.
class IntencionLocal {
  const IntencionLocal(this.herramienta, [this.argumentos = const {}]);
  final String herramienta;
  final Map<String, dynamic> argumentos;
}

final _conversion = RegExp(
  r'(?:convierte|convertir|cuantos|cuanto son|cuantas)\s+(\d+(?:[.,]\d+)?)\s+([a-zñ°]+)\s+(?:a|en)\s+([a-zñ°]+)',
);

/// Detecta órdenes simples. El orden importa: lo específico va antes que "busca".
IntencionLocal? detectarIntencion(String frase, {DateTime? ahora}) {
  final normal = normalizar(frase);
  if (normal.isEmpty) return null;
  final momento = ahora ?? DateTime.now();

  final aviso = interpretarAviso(frase, momento);
  if (aviso != null) {
    if (aviso.esTemporizador) {
      return IntencionLocal('temporizador', {
        'segundos': aviso.segundos,
        'texto': aviso.texto,
      });
    }
    if (aviso.esAlarmaDeReloj) {
      return IntencionLocal('alarma_reloj', {
        'hora': aviso.cuando.hour,
        'minuto': aviso.cuando.minute,
        'texto': aviso.texto,
      });
    }
    return IntencionLocal('recordatorio', {
      'anio': aviso.cuando.year,
      'mes': aviso.cuando.month,
      'dia': aviso.cuando.day,
      'hora': aviso.cuando.hour,
      'minuto': aviso.cuando.minute,
      'texto': aviso.texto,
    });
  }

  if (RegExp(r'\b(que hora|qué hora|hora es|fecha|que dia|qué día|dia es)\b').hasMatch(normal)) {
    return const IntencionLocal('hora');
  }
  if (RegExp(r'\b(bateria|pila|cuanta carga)\b').hasMatch(normal)) {
    return const IntencionLocal('bateria');
  }
  if (RegExp(r'\b(salud del|estado del telefono|diagnostico del telefono|como esta el telefono)\b')
      .hasMatch(normal)) {
    return const IntencionLocal('salud');
  }
  if (RegExp(r'\b(clima|tiempo)\b').hasMatch(normal) && !normal.contains('temporizador')) {
    final ciudad = RegExp(r'(?:clima|tiempo)\s+en\s+(.+)').firstMatch(normal)?.group(1);
    return IntencionLocal('clima', {if (ciudad != null) 'ciudad': ciudad.trim()});
  }
  if (RegExp(r'\blinterna\b').hasMatch(normal)) {
    final apagar = RegExp(r'\b(apaga|apagar|quita)\b').hasMatch(normal);
    return IntencionLocal('linterna', {'encender': !apagar});
  }
  if (RegExp(r'\bvolumen\b').hasMatch(normal)) {
    final n = RegExp(r'(\d{1,3})').firstMatch(normal);
    final flujo = normal.contains('alarma')
        ? 'alarma'
        : normal.contains('timbre')
            ? 'timbre'
            : 'media';
    if (n == null && RegExp(r'\b(sube|baja)\b').hasMatch(normal)) {
      return IntencionLocal('volumen_relativo', {
        'flujo': flujo,
        'subir': normal.contains('sube'),
      });
    }
    return IntencionLocal('volumen', {
      'flujo': flujo,
      if (n != null) 'porcentaje': int.parse(n.group(1)!),
    });
  }
  if (RegExp(r'\bbrillo\b').hasMatch(normal)) {
    final n = RegExp(r'(\d{1,3})').firstMatch(normal);
    return IntencionLocal('brillo', {if (n != null) 'porcentaje': int.parse(n.group(1)!)});
  }
  if (RegExp(r'\b(anota|apunta|nueva nota|crea una nota)\b').hasMatch(normal)) {
    final contenido = frase
        .replaceFirst(
          RegExp(r'^.*?\b(anota|apunta|nueva nota|crea una nota)\b[:\s]*', caseSensitive: false),
          '',
        )
        .trim();
    if (contenido.isEmpty) return const IntencionLocal('buscar_notas');
    return IntencionLocal('crear_nota', {'contenido': contenido});
  }
  if (RegExp(r'\b(mis notas|busca(r)? nota|notas sobre)\b').hasMatch(normal)) {
    final consulta = frase
        .replaceFirst(RegExp(r'^.*?\b(sobre|nota)\b', caseSensitive: false), '')
        .trim();
    return IntencionLocal('buscar_notas', {'consulta': consulta});
  }
  if (RegExp(r'\b(agenda|calendario|que tengo hoy|qué tengo hoy|eventos de hoy)\b').hasMatch(normal)) {
    return const IntencionLocal('agenda');
  }
  if (RegExp(r'\b(llama|llamar|llamada)\b').hasMatch(normal)) {
    final destino = frase
        .replaceFirst(RegExp(r'^.*?\b(a|al)\b', caseSensitive: false), '')
        .trim();
    return IntencionLocal('llamar', {'destino': destino});
  }
  if (RegExp(r'\b(sms|mensaje de texto|envia un mensaje|envía un mensaje)\b').hasMatch(normal)) {
    return IntencionLocal('sms', {'frase': frase});
  }
  if (RegExp(r'\btraduc').hasMatch(normal)) {
    return IntencionLocal('traducir', {'frase': frase});
  }

  final conversion = _conversion.firstMatch(normal);
  if (conversion != null) {
    return IntencionLocal('convertir', {
      'valor': numeroDesde(conversion.group(1)!),
      'desde': conversion.group(2),
      'hacia': conversion.group(3),
    });
  }

  final calculoDirecto = calcularExpresion(frase);
  final pideCalculo = RegExp(r'^(cuanto es|cuánto es|calcula|calcular)\b').hasMatch(normal);
  if (pideCalculo || (calculoDirecto != null && RegExp(r'\d').hasMatch(frase) && RegExp(r'[+\-*/%]').hasMatch(frase))) {
    final expresion = pideCalculo
        ? frase.replaceFirst(RegExp(r'^.*?\b(es|calcula|calcular)\b', caseSensitive: false), '').trim()
        : frase;
    return IntencionLocal('calcular', {'expresion': expresion});
  }

  if (RegExp(r'\b(dolar|dólar|tasa|bcv)\b').hasMatch(normal) && !normal.contains('gaste')) {
    return const IntencionLocal('dolar');
  }
  if (RegExp(r'\b(gaste|gasté|anota(r)? un gasto|registrar gasto)\b').hasMatch(normal)) {
    return IntencionLocal('gasto', {'frase': frase});
  }
  if (RegExp(r'\b(mis gastos|gastos de)\b').hasMatch(normal)) {
    return const IntencionLocal('listar_gastos');
  }
  if (RegExp(r'\b(notificaciones|que me notific|qué me notific)\b').hasMatch(normal)) {
    return const IntencionLocal('notificaciones');
  }
  if (RegExp(r'\b(diagnostico de red|diagnóstico de red|mi ip|latencia|que red|qué red)\b')
      .hasMatch(normal)) {
    return const IntencionLocal('red');
  }
  if (RegExp(r'\b(bloquea|bloquear)\b').hasMatch(normal) && normal.contains('pantalla')) {
    return const IntencionLocal('accion', {'accion': 'bloquear'});
  }
  if (RegExp(r'\b(panel de notificaciones|ajustes rapidos|captura de pantalla)\b').hasMatch(normal)) {
    final accion = normal.contains('captura')
        ? 'captura'
        : normal.contains('rapidos')
            ? 'ajustes_rapidos'
            : 'notificaciones';
    return IntencionLocal('accion', {'accion': accion});
  }
  if (RegExp(r'\b(lee esto|escanear|codigo qr|código qr|reconocer texto)\b').hasMatch(normal)) {
    return IntencionLocal('vision', {'modo': normal.contains('qr') ? 'qr' : 'ocr'});
  }

  const ajustes = {
    'wifi': 'wifi',
    'bluetooth': 'bluetooth',
    'ubicacion': 'ubicacion',
    'brillo de la pantalla': 'pantalla',
    'ajustes de pantalla': 'pantalla',
    'ajustes de sonido': 'sonido',
    'ajustes de bateria': 'bateria',
    'ahorro de bateria': 'ahorro_bateria',
  };
  if (normal.startsWith('abre ') || normal.startsWith('abrir ')) {
    final destino = normal.replaceFirst(RegExp(r'^abr\w*\s+'), '');
    for (final entrada in ajustes.entries) {
      if (destino.contains(entrada.key)) {
        return IntencionLocal('abrir_ajuste', {'ajuste': entrada.value});
      }
    }
    return IntencionLocal('abrir_app', {'nombre': destino});
  }

  if (RegExp(r'^(busca|buscar|que es|qué es|quien es|quién es|wikipedia)\b').hasMatch(normal)) {
    final consulta = frase
        .replaceFirst(RegExp(r'^.*?\b(busca|buscar|es|wikipedia)\b', caseSensitive: false), '')
        .trim();
    if (consulta.isNotEmpty) return IntencionLocal('buscar', {'consulta': consulta});
  }

  // "comida" como categoría no debe disparar nada por sí sola.
  if (categoriasGasto.contains(normal)) return null;
  return null;
}
