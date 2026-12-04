import '../core/texto.dart';
import '../features/fase3/logica_fase3.dart';
import '../features/finance/tasa_dolar.dart';
import '../features/reminders/interpretar_aviso.dart';
import 'calculos.dart';
import 'intencion_v15.dart';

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

  final v15 = detectarIntencionV15(normal);
  if (v15 != null) return v15;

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
  if (RegExp(r'\b(tarea|tareas|pendiente)\b').hasMatch(normal)) {
    if (RegExp(r'\b(hecha|completa|terminada|lista)\b').hasMatch(normal)) {
      final titulo = frase.replaceFirst(RegExp(r'^.*?\b(tarea|pendiente)\b', caseSensitive: false), '').trim();
      return IntencionLocal('completar_tarea', {'titulo': titulo});
    }
    if (RegExp(r'\b(mis tareas|que tareas|qué tareas|lista)\b').hasMatch(normal) && !normal.contains('anota')) {
      return const IntencionLocal('listar_tareas');
    }
    final titulo = frase
        .replaceFirst(RegExp(r'^.*?\b(tarea|anota|apunta)\b[:\s]*', caseSensitive: false), '')
        .trim();
    if (titulo.isEmpty) return const IntencionLocal('listar_tareas');
    return IntencionLocal('crear_tarea', {'titulo': titulo});
  }
  if (RegExp(r'\bhabito\b').hasMatch(normal)) {
    if (RegExp(r'\b(mis habitos|lista)\b').hasMatch(normal)) return const IntencionLocal('listar_habitos');
    if (RegExp(r'\b(marca|cumpl|hice)\b').hasMatch(normal)) {
      final nombre = frase.replaceFirst(RegExp(r'^.*?\bhabito\b', caseSensitive: false), '').trim();
      return IntencionLocal('marcar_habito', {'nombre': nombre});
    }
    final nombre = frase.replaceFirst(RegExp(r'^.*?\bhabito\b', caseSensitive: false), '').trim();
    if (nombre.isEmpty) return const IntencionLocal('listar_habitos');
    return IntencionLocal('crear_habito', {'nombre': nombre});
  }
  if (normal.contains('pomodoro')) return const IntencionLocal('pomodoro');
  if (RegExp(r'\b(briefing|resumen del dia|resumen matutino|buenos dias)\b').hasMatch(normal)) {
    return IntencionLocal('briefing', {'avisar': normal.contains('cada manana') || normal.contains('cada dia')});
  }
  if (normal.contains('pdf')) return const IntencionLocal('leer_pdf');
  if (RegExp(r'\b(acta|reunion)\b').hasMatch(normal)) return const IntencionLocal('acta_reunion');
  if (RegExp(r'\b(mis archivos|explorador)\b').hasMatch(normal)) return const IntencionLocal('archivos');
  if (RegExp(r'\b(musica|cancion)\b').hasMatch(normal)) {
    final accion = normal.contains('pausa')
        ? 'pausa'
        : normal.contains('siguiente')
            ? 'siguiente'
            : normal.contains('anterior')
                ? 'anterior'
                : RegExp(r'\b(pon|reanuda|reproduce)\b').hasMatch(normal)
                    ? 'reproducir'
                    : 'estado';
    return IntencionLocal('musica', {'accion': accion});
  }
  if (RegExp(r'\b(llamadas recientes|registro de llamadas)\b').hasMatch(normal)) {
    return const IntencionLocal('registro_llamadas');
  }
  if (RegExp(r'\b(filtro de llamadas|silencia el numero|silencia las desconocidas)\b').hasMatch(normal)) {
    return IntencionLocal('filtro_llamadas', {
      if (normal.contains('desconoc')) 'desconocidos': true,
    });
  }
  if (RegExp(r'\b(modo seguimiento|sigue escuchando)\b').hasMatch(normal)) {
    return const IntencionLocal('seguimiento', {'activo': true});
  }
  if (RegExp(r'\b(oye aura|asistente predeterminado|boton flotante)\b').hasMatch(normal)) {
    return const IntencionLocal('guia_voz');
  }
  if (RegExp(r'\b(indexar notas|vectores de las notas)\b').hasMatch(normal)) {
    return const IntencionLocal('indexar_notas');
  }
  if (normal.startsWith('comparte ') || normal.startsWith('compartir ')) {
    final texto = frase.replaceFirst(RegExp(r'^.*?\b(comparte|compartir)\b', caseSensitive: false), '').trim();
    if (texto.isNotEmpty) return IntencionLocal('compartir', {'texto': texto});
  }
  if (quierePublicarEnRedes(frase)) {
    return IntencionLocal('publicar', {'texto': frase});
  }
  if (RegExp(r'\b(salud completa|estado termico|diagnostico del sistema|cuanto lleva encendido)\b').hasMatch(normal)) {
    return const IntencionLocal('salud_sistema');
  }
  if (normal.contains('sensores')) return const IntencionLocal('sensores');
  if (RegExp(r'\b(lee la pantalla|que dice la pantalla|texto de la pantalla)\b').hasMatch(normal)) {
    return const IntencionLocal('leer_pantalla');
  }
  if (normal.contains('ejecuta') && normal.contains('rutina')) {
    final nombre = frase.replaceFirst(RegExp(r'^.*?\brutina\b', caseSensitive: false), '').trim();
    return IntencionLocal('ejecutar_rutina', {'nombre': nombre});
  }
  if (normal.contains('rutina') || normal.contains('automatizacion')) {
    return const IntencionLocal('listar_rutinas');
  }
  if (!normal.startsWith('abre') &&
      !normal.startsWith('abrir') &&
      RegExp(r'\b(accesibilidad|talkback|tamano del texto)\b').hasMatch(normal)) {
    if (normal.contains('grande') || normal.contains('escala')) {
      return const IntencionLocal('escala_texto', {'escala': 1.15});
    }
    return const IntencionLocal('accesibilidad');
  }
  if (RegExp(r'\b(toma una foto|tomar una foto|haz una foto|saca una foto|abre la camara)\b').hasMatch(normal)) {
    return const IntencionLocal('foto');
  }
  if (RegExp(r'\bcamaras?\b').hasMatch(normal) && !normal.startsWith('abre')) {
    return const IntencionLocal('camaras');
  }
  if (!normal.startsWith('abre') && !normal.startsWith('abrir') &&
      RegExp(r'\b(donde estoy|mi ubicacion|ubicacion actual)\b').hasMatch(normal)) {
    return const IntencionLocal('ubicacion');
  }
  final guardarLugar = RegExp(r'guarda(?:r)? este lugar como (.+)$').firstMatch(normal);
  if (guardarLugar != null && guardarLugar.group(1)!.trim().isNotEmpty) {
    return IntencionLocal('guardar_lugar', {'nombre': guardarLugar.group(1)!.trim()});
  }
  if (normal.contains('lugares guardados') || normal.contains('mis lugares')) {
    return const IntencionLocal('listar_lugares');
  }
  final distancia = RegExp(r'(?:a cuanto estoy de|distancia a|distancia hasta) (.+)$').firstMatch(normal);
  if (distancia != null && distancia.group(1)!.trim().isNotEmpty) {
    return IntencionLocal('distancia', {'nombre': distancia.group(1)!.trim()});
  }
  if ((normal.contains('borra') || normal.contains('elimina')) && RegExp(r'\blugares?\b').hasMatch(normal)) {
    final nombre = normal.replaceFirst(RegExp(r'^.*?\blugar\b'), '').trim();
    if (nombre.isNotEmpty) return IntencionLocal('borrar_lugar', {'nombre': nombre});
  }
  if (RegExp(r'\b(seguridad del telefono|postura de seguridad|hay vpn|dns privado|depuracion usb)\b').hasMatch(normal) ||
      (normal.contains('seguro') && normal.contains('telefono'))) {
    return const IntencionLocal('seguridad_equipo');
  }
  if (RegExp(r'\b(cuanto me deben|resumen de trabajo|resumen freelance)\b').hasMatch(normal)) {
    return const IntencionLocal('resumen_trabajo');
  }
  if (normal.contains('mis clientes') || normal.contains('lista de clientes')) {
    return const IntencionLocal('listar_clientes');
  }
  final nuevoCliente = RegExp(r'(?:nuevo|crea|crear|anade|anadir) cliente (.+)$').firstMatch(normal);
  if (nuevoCliente != null && nuevoCliente.group(1)!.trim().isNotEmpty) {
    return IntencionLocal('crear_cliente', {'nombre': nuevoCliente.group(1)!.trim()});
  }
  if (normal.contains('mis trabajos') || normal.contains('lista de trabajos')) {
    return const IntencionLocal('listar_trabajos');
  }
  final nuevoTrabajo = RegExp(r'(?:nuevo|crea|crear) trabajo (.+)$').firstMatch(normal);
  if (nuevoTrabajo != null && nuevoTrabajo.group(1)!.trim().isNotEmpty) {
    return IntencionLocal('crear_trabajo', {'pedido': nuevoTrabajo.group(1)!.trim()});
  }
  final cobrar = RegExp(r'(?:cobrar el trabajo|marcar como cobrado) (.+)$').firstMatch(normal);
  if (cobrar != null && cobrar.group(1)!.trim().isNotEmpty) {
    return IntencionLocal('cobrar_trabajo', {'titulo': cobrar.group(1)!.trim()});
  }
  final inicioHoras = RegExp(r'(?:empieza a contar horas|iniciar horas)(?: de| en)? (.+)$').firstMatch(normal);
  if (inicioHoras != null && inicioHoras.group(1)!.trim().isNotEmpty) {
    return IntencionLocal('iniciar_horas', {'titulo': inicioHoras.group(1)!.trim()});
  }
  final finHoras = RegExp(r'(?:para de contar horas|cerrar horas)(?: de| en)? (.+)$').firstMatch(normal);
  if (finHoras != null && finHoras.group(1)!.trim().isNotEmpty) {
    return IntencionLocal('cerrar_horas', {'titulo': finHoras.group(1)!.trim()});
  }
  if (normal.contains('mis borradores') || normal.contains('borradores de texto')) {
    return const IntencionLocal('listar_borradores_texto');
  }
  final borrador = RegExp(r'(?:nuevo|crea|crear) borrador (.+)$').firstMatch(normal);
  if (borrador != null && borrador.group(1)!.trim().isNotEmpty) {
    final resto = borrador.group(1)!.trim();
    final corte = resto.indexOf(':');
    if (corte > 0) {
      return IntencionLocal('borrador_texto', {
        'titulo': resto.substring(0, corte).trim(),
        'cuerpo': resto.substring(corte + 1).trim(),
      });
    }
    return IntencionLocal('borrador_texto', {'titulo': resto});
  }
  if (RegExp(r'\b(cuantas palabras|contar palabras)\b').hasMatch(normal)) {
    final titulo = normal.replaceFirst(RegExp(r'^.*?\bpalabras\b'), '').trim();
    return IntencionLocal('medir_texto', {if (titulo.isNotEmpty) 'titulo': titulo});
  }
  if (normal == 'repasar' || normal.contains('repasar tarjetas')) {
    return const IntencionLocal('repasar');
  }
  if (normal == 'la sabia' || normal == 'si la sabia') {
    return const IntencionLocal('responder_tarjeta', {'sabia': true});
  }
  if (normal == 'no la sabia' || normal == 'no me la sabia') {
    return const IntencionLocal('responder_tarjeta', {'sabia': false});
  }
  final tarjeta = RegExp(r'(?:nueva tarjeta|tarjeta de estudio) (.+)$').firstMatch(normal);
  if (tarjeta != null) {
    final resto = tarjeta.group(1)!.trim();
    final corte = resto.indexOf('|');
    final separador = corte >= 0 ? corte : resto.indexOf(' respuesta ');
    if (separador > 0) {
      final ancho = corte >= 0 ? 1 : ' respuesta '.length;
      return IntencionLocal('crear_tarjeta', {
        'frente': resto.substring(0, separador).trim(),
        'reverso': resto.substring(separador + ancho).trim(),
      });
    }
  }
  final exportar = RegExp(r'exporta(?:r)? (?:los |las |el |la )?(gastos|clientes|trabajos|lugares|borradores|tarjetas|enlaces)\b').firstMatch(normal);
  if (exportar != null) {
    return IntencionLocal('exportar', {'tipo': exportar.group(1)});
  }
  final guardarEnlace = RegExp(r'guarda(?:r)? el enlace (.+)$').firstMatch(normal);
  if (guardarEnlace != null) {
    final resto = guardarEnlace.group(1)!.trim();
    final url = RegExp(r'https?://\S+').firstMatch(resto);
    if (url != null) {
      final nombre = resto.replaceAll(url.group(0)!, '').trim();
      if (nombre.isNotEmpty) return IntencionLocal('guardar_enlace', {'nombre': nombre, 'url': url.group(0)});
    }
  }
  if (normal.contains('mis enlaces')) return const IntencionLocal('listar_enlaces');
  final abrirEnlace = RegExp(r'^abre el enlace (.+)$').firstMatch(normal);
  if (abrirEnlace != null && abrirEnlace.group(1)!.trim().isNotEmpty) {
    return IntencionLocal('abrir_enlace', {'nombre': abrirEnlace.group(1)!.trim()});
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
    'seguridad': 'seguridad',
    'vpn': 'vpn',
    'opciones de desarrollador': 'opciones_desarrollador',
    'red inalambrica': 'inalambrico',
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
