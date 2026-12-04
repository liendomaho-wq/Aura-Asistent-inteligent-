import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/platform/aura_nativo.dart';
import '../core/texto.dart';
import '../features/cards/tarjeta.dart';
import '../features/communication/gmail_borrador.dart';
import '../features/fase2/logica_fase2.dart';
import '../features/notes/embeddings.dart';
import 'herramienta.dart';
import 'herramientas.dart';

const guiaGmail = 'Para crear borradores hace falta un proyecto de Google Cloud a su nombre:\n'
    '1. Entre en console.cloud.google.com y cree un proyecto.\n'
    '2. Active la API de Gmail.\n'
    '3. En la pantalla de consentimiento, añada su cuenta como usuario de prueba y el alcance gmail.compose. No use gmail.send: Aura no envía correo.\n'
    '4. Cree un cliente OAuth de tipo Android con el paquete com.aura.asistente y la huella SHA-1 del certificado con el que instaló el APK.\n'
    '5. Si Google se lo pide, cree también un cliente de tipo Web y pegue ese identificador en Ajustes, campo «Cliente de Google».\n'
    'Sin ese registro, el inicio de sesión falla con un error de configuración. No es un fallo de la red.';

const guiaAsistente = 'Para dejar a Aura como asistente predeterminado:\n'
    'Ajustes → Aplicaciones → Apps predeterminadas → Asistente digital → Aura Asistente Inteligente.\n'
    'Al invocarla, la app se abre y escucha. El reconocedor que Android exige en el servicio no transcribe: la escucha la hace Aura.\n'
    'En algunos teléfonos una app instalada fuera de Play Store no aparece en esa lista. Si no aparece, Android no la ofrece y no puedo forzarla.';

const guiaGeminiEnVivo = 'La conversación simultánea de Gemini (los dos hablan a la vez por un canal de audio) no está en esta versión. '
    'El modo seguimiento es por turnos: Aura escucha, responde y vuelve a escuchar. '
    'La frase «Oye Aura» usa Vosk en el teléfono, sin clave de pago.';

List<Herramienta> crearHerramientasFase2(ServiciosAura s) => [
      _Tarea(s),
      _Tareas(s),
      _CompletarTarea(s),
      _Habito(s),
      _Habitos(s),
      _MarcarHabito(s),
      _Pomodoro(),
      _Briefing(s),
      _Pdf(s),
      _Acta(s),
      _Archivos(),
      _Musica(s),
      _Llamadas(s),
      _FiltroLlamadas(s),
      _Borrador(s),
      _ResponderAviso(s),
      _ResumenAvisos(s),
      _Compartir(),
      _Seguimiento(),
      _GuiaVoz(),
      _IndexarNotas(s),
    ];

ResultadoHerramienta _fallo(String titulo, String detalle) =>
    ResultadoHerramienta.fallo(Tarjeta.error(titulo, detalle), detalle);

ResultadoHerramienta _deNativo(String titulo, NativoException e) {
  if (e.esPermiso) {
    return ResultadoHerramienta.fallo(
      Tarjeta.permiso(titulo: titulo, explicacion: e.mensaje, ajuste: 'acceso_notificaciones', restringido: true),
      e.mensaje,
    );
  }
  return _fallo(titulo, e.mensaje);
}

class _Tarea extends Herramienta {
  _Tarea(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_tarea';
  @override
  String get descripcion => 'Anota una tarea local en el teléfono.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Qué hay que hacer', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = args.texto('titulo');
    if (titulo == null) return _fallo('Tarea', 'Falta el texto de la tarea.');
    await s.db.crearTarea(titulo, null);
    final abiertas = await s.db.tareasAbiertas();
    return ResultadoHerramienta(
      voz: 'Tarea anotada. Tiene ${abiertas.length} pendientes.',
      tarjeta: Tarjeta(tipo: 'tarea', titulo: 'Tarea', datos: {'texto': titulo, 'pendientes': abiertas.length}),
    );
  }
}

class _Tareas extends Herramienta {
  _Tareas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_tareas';
  @override
  String get descripcion => 'Lista las tareas que aún no están hechas.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final abiertas = await s.db.tareasAbiertas();
    if (abiertas.isEmpty) {
      return ResultadoHerramienta(voz: 'No tiene tareas pendientes.', tarjeta: Tarjeta.texto('Tareas', 'No hay tareas pendientes.'));
    }
    final texto = abiertas.map((t) => '• ${t.titulo}').join('\n');
    return ResultadoHerramienta(
      voz: 'Tiene ${abiertas.length} ${abiertas.length == 1 ? 'tarea' : 'tareas'}.',
      tarjeta: Tarjeta(tipo: 'tarea', titulo: 'Tareas', datos: {'texto': texto}),
    );
  }
}

class _CompletarTarea extends Herramienta {
  _CompletarTarea(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'completar_tarea';
  @override
  String get descripcion => 'Marca como hecha la tarea cuyo título se parece al indicado.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Texto de la tarea', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = normalizar(args.texto('titulo') ?? '');
    final abiertas = await s.db.tareasAbiertas();
    final coinciden = abiertas.where((t) => normalizar(t.titulo).contains(titulo)).toList();
    if (coinciden.isEmpty) return _fallo('Tarea', 'No encontré una tarea pendiente con ese texto.');
    if (coinciden.length > 1) {
      return _fallo('Tarea', 'Hay varias parecidas: ${coinciden.map((t) => t.titulo).join(', ')}. Sea más preciso.');
    }
    await s.db.completarTarea(coinciden.first.id, true);
    return ResultadoHerramienta(
      voz: 'Marqué «${coinciden.first.titulo}» como hecha.',
      tarjeta: Tarjeta(tipo: 'tarea', titulo: 'Tarea hecha', datos: {'texto': coinciden.first.titulo}),
    );
  }
}

class _Habito extends Herramienta {
  _Habito(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_habito';
  @override
  String get descripcion => 'Crea un hábito para marcar cada día.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre del hábito', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = args.texto('nombre');
    if (nombre == null) return _fallo('Hábito', 'Falta el nombre.');
    await s.db.crearHabito(nombre);
    return ResultadoHerramienta(
      voz: 'Hábito «$nombre» creado.',
      tarjeta: Tarjeta(tipo: 'habito', titulo: 'Hábito', datos: {'texto': nombre}),
    );
  }
}

class _Habitos extends Herramienta {
  _Habitos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_habitos';
  @override
  String get descripcion => 'Lista los hábitos y si hoy ya se marcaron.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final hoy = diaLocal(DateTime.now());
    final habitos = await s.db.listarHabitos();
    if (habitos.isEmpty) {
      return ResultadoHerramienta(voz: 'No hay hábitos.', tarjeta: Tarjeta.texto('Hábitos', 'Todavía no creó hábitos.'));
    }
    final lineas = <String>[];
    for (final habito in habitos) {
      final marcas = await s.db.marcasDe(habito.id);
      final hoyMarcado = marcas.any((m) => m.dia == hoy);
      final racha = rachaHabito(marcas.map((m) => m.dia), DateTime.now());
      lineas.add('${habito.nombre}: ${hoyMarcado ? 'hoy sí' : 'hoy no'} · racha $racha');
    }
    return ResultadoHerramienta(
      voz: 'Tiene ${habitos.length} hábitos.',
      tarjeta: Tarjeta(tipo: 'habito', titulo: 'Hábitos', datos: {'texto': lineas.join('\n')}),
    );
  }
}

class _MarcarHabito extends Herramienta {
  _MarcarHabito(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'marcar_habito';
  @override
  String get descripcion => 'Marca un hábito como cumplido hoy.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre del hábito', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = normalizar(args.texto('nombre') ?? '');
    final habitos = await s.db.listarHabitos();
    final coinciden = habitos.where((h) => normalizar(h.nombre).contains(nombre)).toList();
    if (coinciden.length != 1) return _fallo('Hábito', 'Dígame un solo hábito que exista.');
    final hoy = diaLocal(DateTime.now());
    await s.db.marcarHabito(coinciden.first.id, hoy);
    final marcas = await s.db.marcasDe(coinciden.first.id);
    final racha = rachaHabito(marcas.map((m) => m.dia), DateTime.now());
    return ResultadoHerramienta(
      voz: 'Marqué ${coinciden.first.nombre}. Lleva $racha ${racha == 1 ? 'día' : 'días'} seguidos.',
      tarjeta: Tarjeta(tipo: 'habito', titulo: 'Hábito de hoy', datos: {'texto': '${coinciden.first.nombre}\nRacha: $racha'}),
    );
  }
}

class _Pomodoro extends Herramienta {
  @override
  String get nombre => 'pomodoro';
  @override
  String get descripcion => 'Abre el temporizador Pomodoro real de 25 minutos de trabajo y 5 de descanso.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    await ctx.navegar('pomodoro');
    return ResultadoHerramienta(
      voz: 'Abro el Pomodoro. Veinticinco minutos de trabajo y cinco de descanso. El tiempo corre en la pantalla.',
      tarjeta: Tarjeta(
        tipo: 'pomodoro',
        titulo: 'Pomodoro',
        datos: {'texto': '25:00 de trabajo y luego 05:00 de descanso. No es una cuenta inventada: el reloj de la pantalla avanza cada segundo.'},
      ),
    );
  }
}

class _Briefing extends Herramienta {
  _Briefing(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'briefing';
  @override
  String get descripcion => 'Resumen de este momento: tareas, hábitos de hoy, recordatorios y batería. No inventa el clima si no se consulta aparte.';
  @override
  List<Parametro> get parametros => const [
        Parametro('avisar', 'boolean', 'true para avisar cada día a las 8. El aviso no incluye las tareas.'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tareas = await s.db.tareasAbiertas();
    final habitos = await s.db.listarHabitos();
    final hoy = diaLocal(DateTime.now());
    final sinMarcar = <String>[];
    for (final habito in habitos) {
      final marcas = await s.db.marcasDe(habito.id);
      if (!marcas.any((m) => m.dia == hoy)) sinMarcar.add(habito.nombre);
    }
    final avisos = await s.db.recordatoriosPendientes();
    String bateria = 'batería no disponible';
    try {
      final dato = await s.nativo.bateria();
      final nivel = dato['nivel'];
      if (nivel is num) bateria = 'batería al ${nivel.toInt()} por ciento';
    } on NativoException {
      bateria = 'no pude leer la batería';
    }
    String evento = 'No consulté el calendario.';
    try {
      final ahora = DateTime.now();
      final lista = await s.nativo.eventos(ahora, ahora.add(const Duration(days: 2)));
      if (lista.isEmpty) {
        evento = 'No hay eventos en las próximas 48 horas.';
      } else {
        final primero = lista.first;
        evento = 'Próximo evento: ${primero['titulo'] ?? 'sin título'}.';
      }
    } on NativoException catch (e) {
      evento = e.mensaje;
    }
    String clima = 'No consulté el clima.';
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 8)),
      );
      final respuesta = await s.dio.get<dynamic>(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': pos.latitude,
          'longitude': pos.longitude,
          'current': 'temperature_2m',
        },
      );
      final actual = respuesta.data is Map ? (respuesta.data as Map)['current'] : null;
      final grados = actual is Map ? actual['temperature_2m'] : null;
      clima = grados is num
          ? 'Temperatura actual ${grados.toStringAsFixed(0)} grados, según Open-Meteo y una posición aproximada.'
          : 'Open-Meteo no devolvió la temperatura. No invento el clima.';
    } catch (_) {
      clima = 'No consulté el clima: no hubo posición o el servicio no respondió.';
    }
    final texto = 'Tareas pendientes: ${tareas.isEmpty ? 'ninguna' : tareas.map((t) => t.titulo).join(', ')}.\n'
        'Hábitos sin marcar hoy: ${sinMarcar.isEmpty ? 'ninguno' : sinMarcar.join(', ')}.\n'
        'Recordatorios próximos: ${avisos.isEmpty ? 'ninguno' : avisos.take(3).map((r) => r.texto).join(', ')}.\n'
        '${bateria[0].toUpperCase()}${bateria.substring(1)}.\n'
        '$evento\n'
        '$clima';
    var avisoProgramado = '';
    if (args.booleano('avisar') == true) {
      avisoProgramado = await _programarAvisoDiario(s);
    }
    return ResultadoHerramienta(
      voz: 'Resumen: ${tareas.length} tareas, ${sinMarcar.length} hábitos sin marcar y $bateria. $avisoProgramado',
      tarjeta: Tarjeta(tipo: 'briefing', titulo: 'Resumen', datos: {'texto': '$texto\n$avisoProgramado'.trim()}),
    );
  }
}

Future<String> _programarAvisoDiario(ServiciosAura s) async {
  final permiso = await Permission.notification.request();
  if (!permiso.isGranted) {
    return 'No programé el aviso de las 8: sin permiso de notificaciones.';
  }
  final android = s.avisos.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  var exacto = await android?.canScheduleExactNotifications() ?? false;
  if (!exacto) {
    await android?.requestExactAlarmsPermission();
    exacto = await android?.canScheduleExactNotifications() ?? false;
  }
  final ahora = tz.TZDateTime.now(tz.local);
  var cuando = tz.TZDateTime(tz.local, ahora.year, ahora.month, ahora.day, 8);
  if (!cuando.isAfter(ahora)) cuando = cuando.add(const Duration(days: 1));
  await s.avisos.zonedSchedule(
    id: 110,
    scheduledDate: cuando,
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        'aura_briefing',
        'Resumen de Aura',
        channelDescription: 'Aviso para abrir el resumen. No incluye sus tareas.',
      ),
    ),
    androidScheduleMode: exacto ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
    title: 'Resumen de Aura',
    body: 'Abra Aura para el resumen de hoy. Esta notificación no incluye las tareas, para no mostrar datos de otro día.',
    matchDateTimeComponents: DateTimeComponents.time,
  );
  return exacto
      ? 'Cada día a las 8 le aviso para abrir el resumen. El aviso no lleva la lista de tareas.'
      : 'Pedí un aviso diario a las 8, pero Android no concedió la hora exacta: puede llegar unos minutos antes o después. El aviso no lleva la lista de tareas.';
}

class _Pdf extends Herramienta {
  _Pdf(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'leer_pdf';
  @override
  String get descripcion => 'El usuario elige un PDF. Se extrae el texto y, si hay clave, Gemini lo resume usando solo ese texto.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ruta = await ctx.navegar('pdf');
    if (ruta == null || ruta.isEmpty) return _fallo('PDF', 'No eligió un archivo.');
    final texto = await extraerTextoPdf(ruta);
    if (texto.trim().isEmpty) {
      return _fallo('PDF', 'Este PDF no tiene una capa de texto. Si es un escaneo, use la lectura de imagen, no este lector.');
    }
    final recorte = texto.length > 6000 ? texto.substring(0, 6000) : texto;
    if (!ctx.ajustes.tieneGemini) {
      return ResultadoHerramienta(
        voz: 'Leí el texto del PDF. Sin clave de Gemini no hago un resumen.',
        tarjeta: Tarjeta(tipo: 'pdf', titulo: 'Texto del PDF', datos: {'texto': recorte}),
      );
    }
    try {
      final respuesta = await s.dio.post<dynamic>(
        'https://generativelanguage.googleapis.com/v1beta/models/${ctx.ajustes.modeloGemini}:generateContent',
        queryParameters: {'key': ctx.ajustes.claveGemini},
        data: {
          'systemInstruction': {
            'parts': [
              {'text': 'Resume en español solo el texto que te doy. Si no está en el texto, di que no aparece. No inventes.'},
            ],
          },
          'contents': [
            {'role': 'user', 'parts': [{'text': recorte}]},
          ],
        },
      );
      final partes = (((respuesta.data as Map)['candidates'] as List).first as Map)['content']['parts'] as List;
      final resumen = partes.map((p) => (p as Map)['text'] ?? '').join('\n').trim();
      if (resumen.isEmpty) {
        return ResultadoHerramienta(
          voz: 'El modelo no devolvió texto. Le muestro el PDF.',
          tarjeta: Tarjeta(tipo: 'pdf', titulo: 'Texto del PDF', datos: {'texto': recorte}),
        );
      }
      return ResultadoHerramienta(
        voz: resumen,
        tarjeta: Tarjeta(tipo: 'pdf', titulo: 'Resumen del PDF', datos: {'texto': resumen, 'aviso': 'Resumen de Gemini a partir del texto extraído, no del archivo entero si era muy largo.'}),
      );
    } catch (e) {
      return ResultadoHerramienta(
        voz: 'No pude resumirlo. Le dejo el texto.',
        tarjeta: Tarjeta(tipo: 'pdf', titulo: 'Texto del PDF', datos: {'texto': recorte, 'aviso': 'Gemini no respondió: $e'}),
      );
    }
  }
}

Future<String> extraerTextoPdf(String ruta) async {
  final documento = await PdfDocument.openFile(ruta);
  final buffer = StringBuffer();
  try {
    for (final pagina in documento.pages) {
      final texto = await pagina.loadText();
      final plano = texto?.fullText.trim() ?? '';
      if (plano.isNotEmpty) buffer.writeln(plano);
    }
  } finally {
    await documento.dispose();
  }
  return buffer.toString().trim();
}

class _Acta extends Herramienta {
  _Acta(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'acta_reunion';
  @override
  String get descripcion => 'Graba una reunión, la transcribe con el modelo offline si está descargado y redacta un acta sin inventar hablantes.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Título de la reunión')];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final transcripcion = await ctx.navegar('grabar');
    if (transcripcion == null || transcripcion.trim().isEmpty) {
      return _fallo('Acta', 'No hubo transcripción. Sin audio entendido no redacto un acta.');
    }
    final titulo = args.texto('titulo') ?? 'Reunión';
    final acta = actaLocal(titulo: titulo, transcripcion: transcripcion, cuando: DateTime.now());
    await s.db.guardarActa(titulo, transcripcion, acta, null);
    return ResultadoHerramienta(
      voz: 'Guardé el acta con la transcripción. No separé voces porque el teléfono no identifica quién habla.',
      tarjeta: Tarjeta(tipo: 'acta', titulo: titulo, datos: {'texto': acta}),
    );
  }
}

class _Archivos extends Herramienta {
  @override
  String get nombre => 'archivos';
  @override
  String get descripcion => 'Lista los archivos privados de Aura, no el almacenamiento completo del teléfono.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final carpeta = await getApplicationDocumentsDirectory();
    final entradas = carpeta.listSync().whereType<File>().take(40).toList();
    if (entradas.isEmpty) {
      return ResultadoHerramienta(
        voz: 'La carpeta privada de Aura está vacía. Para un archivo de Descargas, compártalo hacia Aura o elija un PDF.',
        tarjeta: Tarjeta.texto('Archivos', 'No hay archivos en la carpeta privada de Aura. No puedo listar todo el teléfono.'),
      );
    }
    final texto = entradas.map((f) => '${f.uri.pathSegments.last} · ${f.lengthSync()} bytes').join('\n');
    return ResultadoHerramienta(
      voz: 'Hay ${entradas.length} archivos en la carpeta privada de Aura.',
      tarjeta: Tarjeta(tipo: 'archivos', titulo: 'Archivos de Aura', datos: {'texto': texto}),
    );
  }
}

class _Musica extends Herramienta {
  _Musica(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'musica';
  @override
  String get descripcion => 'Pausa, reanuda o cambia la pista de la app que esté publicando una sesión de música. Requiere acceso a notificaciones.';
  @override
  List<Parametro> get parametros => const [
        Parametro('accion', 'string', 'estado, pausa, reproducir, siguiente o anterior', valores: ['estado', 'pausa', 'reproducir', 'siguiente', 'anterior']),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final accion = args.texto('accion') ?? 'estado';
    try {
      final dato = await s.nativo.musica(accion);
      final titulo = dato['titulo'] ?? 'sin título';
      final artista = dato['artista'] ?? '';
      return ResultadoHerramienta(
        voz: accion == 'estado' ? 'Suena $titulo.' : 'Listo: $accion.',
        tarjeta: Tarjeta(
          tipo: 'musica',
          titulo: 'Música',
          datos: {'texto': '$titulo${artista == '' ? '' : '\n$artista'}\nAcción: $accion'},
        ),
      );
    } on NativoException catch (e) {
      return _deNativo('Música', e);
    }
  }
}

class _Llamadas extends Herramienta {
  _Llamadas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'registro_llamadas';
  @override
  String get descripcion => 'Muestra las últimas llamadas del registro del teléfono.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final permitido = await s.nativo.pedirPermiso('registro_llamadas');
    if (!permitido) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(titulo: 'Llamadas', explicacion: 'Sin el registro de llamadas no puedo mostrarlas.', ajuste: 'info_app'),
        'Permiso denegado.',
      );
    }
    try {
      final filas = await s.nativo.registroLlamadas();
      if (filas.isEmpty) {
        return ResultadoHerramienta(voz: 'El registro está vacío.', tarjeta: Tarjeta.texto('Llamadas', 'No hay llamadas recientes.'));
      }
      final texto = filas.take(12).map((f) {
        final quien = (f['nombre'] ?? f['numero'] ?? 'número oculto').toString();
        return '${f['tipo']}: $quien';
      }).join('\n');
      return ResultadoHerramienta(
        voz: 'Estas son las últimas llamadas.',
        tarjeta: Tarjeta(tipo: 'llamadas', titulo: 'Llamadas', datos: {'texto': texto}),
      );
    } on NativoException catch (e) {
      return _fallo('Llamadas', e.mensaje);
    }
  }
}

class _FiltroLlamadas extends Herramienta {
  _FiltroLlamadas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'filtro_llamadas';
  @override
  String get descripcion => 'Guarda reglas para silenciar números o llamadas sin número. No usa una lista de spam.';
  @override
  List<Parametro> get parametros => const [
        Parametro('numero', 'string', 'Número a silenciar. Vacío si solo quiere ver las reglas.'),
        Parametro('desconocidos', 'boolean', 'Silenciar llamadas sin número'),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    String rol;
    try {
      rol = await s.nativo.pedirRolLlamadas();
    } on NativoException catch (e) {
      return _fallo('Filtro de llamadas', e.mensaje);
    }
    final actuales = await s.nativo.reglasLlamada();
    final numeros = [
      for (final n in (actuales['numeros'] as List? ?? const [])) n.toString(),
    ];
    final numero = args.texto('numero');
    final desconocidos = args.booleano('desconocidos') ?? actuales['desconocidos'] == true;
    if (numero == null && args.booleano('desconocidos') == null) {
      return ResultadoHerramienta(
        voz: rol == 'ya_concedido' ? 'Estas son las reglas.' : 'Android abrió el diálogo del filtro. Las reglas aún no rechazan llamadas hasta que lo conceda.',
        tarjeta: Tarjeta(
          tipo: 'llamadas',
          titulo: 'Filtro',
          datos: {'texto': 'Rol: $rol\nSin número: ${actuales['desconocidos'] == true ? 'silenciar' : 'dejar pasar'}\nNúmeros: ${numeros.isEmpty ? 'ninguno' : numeros.join(', ')}'},
        ),
      );
    }
    final ok = await ctx.confirmar(
      'Guardar filtro',
      'Las llamadas que coincidan se rechazarán. No hay lista externa de spam.',
    );
    if (!ok) return ResultadoHerramienta(voz: 'No cambié el filtro.', tarjeta: Tarjeta.texto('Filtro', 'Sin cambios.'));
    if (numero != null) numeros.add(numero);
    await s.nativo.guardarReglasLlamada(desconocidos: desconocidos, numeros: numeros);
    return ResultadoHerramienta(
      voz: 'Reglas guardadas. ${rol == 'ya_concedido' ? 'El filtro ya puede aplicarlas.' : 'Falta conceder el rol de filtro de llamadas.'}',
      tarjeta: Tarjeta(tipo: 'llamadas', titulo: 'Filtro guardado', datos: {'texto': numeros.join('\n')}),
    );
  }
}

class _Borrador extends Herramienta {
  _Borrador(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrador_correo';
  @override
  String get descripcion => 'Crea un borrador de Gmail. Nunca envía el mensaje.';
  @override
  List<Parametro> get parametros => const [
        Parametro('para', 'string', 'Destinatario', requerido: true),
        Parametro('asunto', 'string', 'Asunto', requerido: true),
        Parametro('cuerpo', 'string', 'Texto', requerido: true),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final para = args.texto('para');
    final asunto = args.texto('asunto');
    final cuerpo = args.texto('cuerpo');
    if (para == null || asunto == null || cuerpo == null) return _fallo('Correo', 'Faltan destinatario, asunto o texto.');
    final ok = await ctx.confirmar('Crear borrador', 'Se guardará un borrador para $para. Aura no lo envía.');
    if (!ok) return ResultadoHerramienta(voz: 'No creé el borrador.', tarjeta: Tarjeta.texto('Correo', 'Cancelado.'));
    try {
      final id = await crearBorradorGmail(
        dio: s.dio,
        cliente: ctx.ajustes.clienteGoogle,
        para: para,
        asunto: asunto,
        cuerpo: cuerpo,
      );
      return ResultadoHerramienta(
        voz: 'Borrador creado en Gmail. No lo envié.',
        tarjeta: Tarjeta(tipo: 'correo', titulo: 'Borrador', datos: {'texto': 'Para: $para\nAsunto: $asunto\nId: $id'}),
      );
    } on GmailNoConfigurado catch (e) {
      return ResultadoHerramienta.fallo(Tarjeta.texto('Gmail', '${e.mensaje}\n\n$guiaGmail'), e.mensaje);
    } catch (e) {
      return ResultadoHerramienta.fallo(Tarjeta.texto('Gmail', 'No pude crear el borrador: $e\n\n$guiaGmail'), 'No pude crear el borrador.');
    }
  }
}

class _ResponderAviso extends Herramienta {
  _ResponderAviso(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'responder_notificacion';
  @override
  String get descripcion => 'Responde una notificación que ofrezca campo de respuesta, después de confirmar. No inventa la conversación.';
  @override
  List<Parametro> get parametros => const [
        Parametro('clave', 'string', 'Clave de la notificación', requerido: true),
        Parametro('texto', 'string', 'Respuesta', requerido: true),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final clave = args.texto('clave');
    final texto = args.texto('texto');
    if (clave == null || texto == null) return _fallo('Respuesta', 'Faltan la notificación o el texto.');
    final ok = await ctx.confirmar('Responder', 'Se enviará: «$texto». Solo si esa notificación tiene un botón de respuesta.');
    if (!ok) return ResultadoHerramienta(voz: 'No envié la respuesta.', tarjeta: Tarjeta.texto('Notificación', 'Cancelado.'));
    try {
      await s.nativo.responderNotificacion(clave, texto);
      return ResultadoHerramienta(
        voz: 'Respuesta enviada a la aplicación de esa notificación.',
        tarjeta: Tarjeta(tipo: 'texto', titulo: 'Respuesta', datos: {'texto': texto}),
      );
    } on NativoException catch (e) {
      return _deNativo('Notificación', e);
    }
  }
}

class _ResumenAvisos extends Herramienta {
  _ResumenAvisos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'resumen_notificaciones';
  @override
  String get descripcion => 'Agrupa el texto visible de las notificaciones activas. No lee el historial de los chats.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final avisos = await s.nativo.notificacionesActivas();
      final resumen = resumirNotificaciones(avisos);
      return ResultadoHerramienta(
        voz: resumen.voz,
        tarjeta: Tarjeta(tipo: 'texto', titulo: 'Resumen de notificaciones', datos: {'texto': resumen.lineas.join('\n')}),
      );
    } on NativoException catch (e) {
      return _deNativo('Notificaciones', e);
    }
  }
}

class _Compartir extends Herramienta {
  @override
  String get nombre => 'compartir';
  @override
  String get descripcion => 'Abre la hoja de compartir de Android con un texto.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Texto a compartir', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = args.texto('texto');
    if (texto == null) return _fallo('Compartir', 'No hay texto.');
    final ok = await ctx.confirmar('Compartir', 'Abriré la hoja de compartir. Aura no publica sola en redes.');
    if (!ok) return ResultadoHerramienta(voz: 'No compartí nada.', tarjeta: Tarjeta.texto('Compartir', 'Cancelado.'));
    await SharePlus.instance.share(ShareParams(text: texto, title: 'Aura'));
    return ResultadoHerramienta(
      voz: 'Abrí la hoja de compartir.',
      tarjeta: Tarjeta(tipo: 'texto', titulo: 'Compartir', datos: {'texto': texto}),
    );
  }
}

class _Seguimiento extends Herramienta {
  @override
  String get nombre => 'seguimiento';
  @override
  String get descripcion => 'Activa o detiene la conversación por turnos. No es audio simultáneo con Gemini.';
  @override
  List<Parametro> get parametros => const [Parametro('activo', 'boolean', 'true para seguir escuchando', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final activo = args.booleano('activo') ?? true;
    return ResultadoHerramienta(
      voz: activo
          ? 'Sigo escuchando por turnos. Diga «gracias Aura» para parar. $guiaGeminiEnVivo'
          : 'Dejo de escuchar.',
      tarjeta: Tarjeta(tipo: 'texto', titulo: 'Seguimiento', datos: {'texto': guiaGeminiEnVivo, 'seguimiento': activo}),
    );
  }
}

class _GuiaVoz extends Herramienta {
  @override
  String get nombre => 'guia_voz';
  @override
  String get descripcion => 'Explica la frase Oye Aura, el botón flotante, los auriculares y el asistente predeterminado.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    return ResultadoHerramienta(
      voz: 'Le explico cómo activarme.',
      tarjeta: Tarjeta(
        tipo: 'texto',
        titulo: 'Voz',
        datos: {
          'texto': '$guiaGeminiEnVivo\n\n$guiaAsistente\n\n'
              'El botón del auricular llega a Aura solo mientras su notificación de escucha es la sesión de medios activa. Si otra app tiene la música, el botón es de esa app.\n'
              'El botón flotante solo aparece si concedió dibujar encima.',
        },
        acciones: [
          AccionTarjeta.abrirAjuste('Dibujar encima', 'superposicion'),
          AccionTarjeta.pantalla('Asistente predeterminado', 'asistente'),
        ],
      ),
    );
  }
}

class _IndexarNotas extends Herramienta {
  _IndexarNotas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'indexar_notas';
  @override
  String get descripcion => 'Calcula vectores de Gemini para las notas que aún no tienen. Sin clave, no hace nada.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    if (!ctx.ajustes.tieneGemini) {
      return _fallo('Notas', 'Sin clave de Gemini no puedo calcular vectores. La búsqueda por palabras sigue disponible.');
    }
    final pendientes = await s.db.notasSinVector();
    var hechas = 0;
    for (final nota in pendientes) {
      final ok = await guardarVectorNota(s.db, s.dio, ctx.ajustes, nota.id, '${nota.titulo}\n${nota.contenido}');
      if (ok) hechas++;
    }
    return ResultadoHerramienta(
      voz: hechas == 0 ? 'No pude calcular vectores nuevos.' : 'Calculé $hechas vectores.',
      tarjeta: Tarjeta(tipo: 'notas', titulo: 'Vectores', datos: {'notas': [], 'aviso': 'Notas sin vector revisadas: ${pendientes.length}. Vectores nuevos: $hechas.'}),
    );
  }
}

/// Elige un PDF y devuelve su ruta. Lo usa la pantalla cuando la herramienta pide navegar a «pdf».
Future<String?> elegirPdf() async {
  final elegido = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['pdf']);
  return elegido?.path;
}
