import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/db/base_datos.dart';
import '../core/platform/aura_nativo.dart';
import '../core/texto.dart';
import '../features/cards/tarjeta.dart';
import '../features/device_health/puntaje_salud.dart';
import '../features/finance/interpretar_gasto.dart';
import '../features/notes/embeddings.dart';
import '../features/finance/tasa_dolar.dart';
import '../features/reminders/conflictos.dart';
import 'calculos.dart';
import 'herramienta.dart';
import 'herramientas_fase2.dart';
import 'herramientas_fase3.dart';
import 'herramientas_fase4.dart';
import 'herramientas_fase5.dart';
import 'herramientas_v15.dart';

/// Dependencias reales que comparten las herramientas.
class ServiciosAura {
  ServiciosAura({
    required this.nativo,
    required this.db,
    required this.dio,
    required this.avisos,
    this.conectividad,
    this.dispositivo,
  });

  final AuraNativo nativo;
  final BaseDatos db;
  final Dio dio;
  final FlutterLocalNotificationsPlugin avisos;
  final Connectivity? conectividad;
  final DeviceInfoPlugin? dispositivo;
}

List<Herramienta> crearHerramientas(ServiciosAura s) => [
      _Hora(),
      _Bateria(s),
      _Salud(s),
      _Clima(s),
      _Notas(s),
      _BuscarNotas(s),
      _BorrarNota(s),
      _Recordatorio(s),
      _Temporizador(s),
      _AlarmaReloj(s),
      _Agenda(s),
      _CrearEvento(s),
      _Linterna(s),
      _Volumen(s),
      _VolumenRelativo(s),
      _Brillo(s),
      _AbrirApp(s),
      _AbrirAjuste(s),
      _Accion(s),
      _Llamar(s),
      _Sms(s),
      _Traducir(),
      _Calcular(),
      _Convertir(),
      _Buscar(s),
      _Dolar(s),
      _Gasto(s),
      _ListarGastos(s),
      _Red(s),
      _Notificaciones(s),
      _Vision(),
      ...crearHerramientasFase2(s),
      ...crearHerramientasFase3(s),
      ...crearHerramientasFase4(s),
      ...crearHerramientasFase5(s),
      ...crearHerramientasV15(s),
    ];

ResultadoHerramienta _error(String titulo, String detalle) =>
    ResultadoHerramienta.fallo(Tarjeta.error(titulo, detalle), detalle);

Future<bool> _pedir(Permission permiso) async {
  final estado = await permiso.request();
  return estado.isGranted;
}

/// Traduce un fallo nativo en una tarjeta que abre el ajuste correcto.
ResultadoHerramienta _desdeNativo(NativoException e, {required String ajuste, required String titulo}) {
  if (e.esPermiso) {
    final restringido = ajuste == 'accesibilidad' || ajuste == 'acceso_notificaciones';
    return ResultadoHerramienta.fallo(
      Tarjeta.permiso(
        titulo: titulo,
        explicacion: '${e.mensaje}. '
            '${restringido ? 'Si el interruptor está bloqueado, primero permita los ajustes restringidos: Información de la aplicación, menú de tres puntos, Permitir ajustes restringidos.' : ''}',
        ajuste: ajuste,
        restringido: restringido,
      ),
      e.mensaje,
    );
  }
  return _error(titulo, e.mensaje);
}

String _nombre(ContextoHerramienta ctx) => ctx.ajustes.nombreUsuario;

class _Hora extends Herramienta {
  @override
  String get nombre => 'hora';
  @override
  String get descripcion => 'Hora y fecha actuales del teléfono, sin internet.';

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ahora = DateTime.now();
    final hora = DateFormat('HH:mm', 'es').format(ahora);
    final fecha = DateFormat("EEEE d 'de' MMMM 'de' y", 'es').format(ahora);
    final voz = 'Por supuesto, ${_nombre(ctx)}. Son las $hora.';
    return ResultadoHerramienta(
      voz: voz,
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.hora,
        titulo: 'Hora',
        datos: {'hora': hora, 'fecha': fecha, 'iso': ahora.toIso8601String()},
      ),
      datos: {'hora': hora, 'fecha': fecha},
    );
  }
}

class _Bateria extends Herramienta {
  _Bateria(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'bateria';
  @override
  String get descripcion => 'Nivel, carga y temperatura de la batería, medidos por Android.';

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final datos = await s.nativo.bateria();
      final nivel = datos['nivel'];
      final temp = datos['temperatura'];
      final cargando = datos['cargando'] == true;
      final tempTexto = temp is num ? ' Temperatura ${temp.toStringAsFixed(1)} grados.' : ' La temperatura no está disponible en este equipo.';
      final voz = 'La batería está al $nivel por ciento${cargando ? ', cargando' : ''}.$tempTexto';
      return ResultadoHerramienta(
        voz: voz,
        tarjeta: Tarjeta(tipo: TiposTarjeta.bateria, titulo: 'Batería', datos: datos),
        datos: datos,
      );
    } on NativoException catch (e) {
      return _error('Batería', e.mensaje);
    }
  }
}

class _Salud extends Herramienta {
  _Salud(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'salud';
  @override
  String get descripcion => 'Puntaje 0-100 del teléfono según batería, almacenamiento, RAM y parche de seguridad.';

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    Map<String, dynamic>? bateria;
    Map<String, dynamic>? disco;
    Map<String, dynamic>? ram;
    String? version;
    DateTime? parche;
    String? errorParcial;
    List<Map<String, dynamic>>? uso;
    String? avisoUso;
    try {
      bateria = await s.nativo.bateria();
      disco = await s.nativo.almacenamiento();
      ram = await s.nativo.memoria();
    } on NativoException catch (e) {
      errorParcial = e.mensaje;
    }
    try {
      uso = await s.nativo.usoHoy();
    } on NativoException catch (e) {
      avisoUso = e.esPermiso
          ? 'Sin el acceso de uso no puedo decir qué aplicaciones estuvieron en primer plano hoy.'
          : e.mensaje;
    }
    try {
      final info = await (s.dispositivo ?? DeviceInfoPlugin()).androidInfo;
      version = 'Android ${info.version.release} (SDK ${info.version.sdkInt})';
      final textoParche = info.version.securityPatch;
      parche = textoParche == null ? null : DateTime.tryParse(textoParche);
    } catch (e) {
      errorParcial ??= 'No pude leer la versión de Android.';
    }
    double? fraccion(Map<String, dynamic>? mapa, String libre, String total) {
      final a = mapa?[libre];
      final b = mapa?[total];
      if (a is! num || b is! num || b <= 0) return null;
      return a / b;
    }

    final resultado = evaluarSalud(EntradaSalud(
      ahora: DateTime.now(),
      bateria: bateria?['nivel'] is num ? (bateria!['nivel'] as num).toInt() : null,
      porcentajeLibre: fraccion(disco, 'libre', 'total'),
      porcentajeRam: fraccion(ram, 'disponible', 'total'),
      fechaParche: parche,
      versionAndroid: version,
    ));
    final factores = [
      for (final f in resultado.factores)
        {
          'nombre': f.nombre,
          'puntos': f.disponible ? f.puntos : null,
          'explicacion': f.explicacion,
        },
    ];
    final puntaje = resultado.puntaje;
    var voz = puntaje == null
        ? 'No pude medir la salud del teléfono. ${errorParcial ?? ''}'
        : 'La salud del teléfono es $puntaje de 100, ${_nombre(ctx)}.';
    if (uso != null && uso.isNotEmpty) {
      voz = '$voz Hoy, ${uso.first['nombre']} estuvo ${uso.first['minutos']} minutos en primer plano.';
    } else if (avisoUso != null) {
      voz = '$voz $avisoUso';
    }
    return ResultadoHerramienta(
      voz: voz,
      exito: puntaje != null,
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.salud,
        titulo: 'Salud del teléfono',
        datos: {
          'puntaje': puntaje,
          'version': version,
          'factores': factores,
          'almacenamiento': ?disco,
          'memoria': ?ram,
          'aviso': ?errorParcial,
          'uso': ?uso,
          'avisoUso': ?avisoUso,
        },
        acciones: avisoUso == null
            ? const []
            : [AccionTarjeta.abrirAjuste('Abrir acceso de uso', 'acceso_uso')],
      ),
      datos: {'puntaje': puntaje, 'factores': factores},
    );
  }
}

class _Clima extends Herramienta {
  _Clima(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'clima';
  @override
  String get descripcion => 'Clima actual con Open-Meteo. Usa la ubicación o una ciudad escrita.';
  @override
  List<Parametro> get parametros => const [
        Parametro('ciudad', 'string', 'Ciudad, si no se usa la ubicación del teléfono'),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ciudadPedida = args.texto('ciudad');
    double? lat;
    double? lon;
    String lugar = ciudadPedida ?? '';
    if (ciudadPedida == null) {
      final servicio = await Geolocator.isLocationServiceEnabled();
      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (!servicio || permiso == LocationPermission.denied || permiso == LocationPermission.deniedForever) {
        return ResultadoHerramienta.fallo(
          Tarjeta.permiso(
            titulo: 'Ubicación',
            explicacion: 'Sin ubicación no puedo saber el clima de donde está. Diga, por ejemplo, «clima en Maracaibo», o active la ubicación.',
            ajuste: 'ubicacion',
            etiquetaBoton: 'Abrir ubicación',
          ),
          'Necesito una ciudad o la ubicación.',
        );
      }
      try {
        final posicion = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 12),
          ),
        );
        lat = posicion.latitude;
        lon = posicion.longitude;
        lugar = 'su ubicación';
      } catch (e) {
        return _error('Clima', 'No obtuve la ubicación. Pruebe «clima en Caracas».');
      }
    } else {
      final geo = await _get('https://geocoding-api.open-meteo.com/v1/search', {
        'name': ciudadPedida,
        'count': 1,
        'language': 'es',
      });
      final resultados = geo?['results'];
      if (geo == null || resultados is! List || resultados.isEmpty) {
        return _error('Clima', 'No encontré la ciudad «$ciudadPedida».');
      }
      final primero = Map<String, dynamic>.from(resultados.first as Map);
      lat = (primero['latitude'] as num).toDouble();
      lon = (primero['longitude'] as num).toDouble();
      lugar = '${primero['name']}, ${primero['country'] ?? ''}'.trim();
    }
    final pronostico = await _get('https://api.open-meteo.com/v1/forecast', {
      'latitude': lat,
      'longitude': lon,
      'current': 'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
      'timezone': 'auto',
    });
    final actual = pronostico?['current'];
    if (pronostico == null || actual is! Map) {
      return _error('Clima', 'Open-Meteo no respondió. No invento el clima.');
    }
    final temp = actual['temperature_2m'];
    final codigo = actual['weather_code'];
    final condicion = describirCodigoClima(codigo is num ? codigo.toInt() : -1);
    final voz = 'En $lugar, $condicion, $temp grados.';
    return ResultadoHerramienta(
      voz: voz,
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.clima,
        titulo: lugar,
        datos: {
          'lugar': lugar,
          'temperatura': temp,
          'humedad': actual['relative_humidity_2m'],
          'viento': actual['wind_speed_10m'],
          'condicion': condicion,
          'codigo': codigo,
          'fuente': 'Open-Meteo',
        },
      ),
      datos: {'lugar': lugar, 'temperatura': temp, 'condicion': condicion},
    );
  }

  Future<Map<String, dynamic>?> _get(String url, Map<String, dynamic> query) async {
    try {
      final r = await s.dio.get<dynamic>(url, queryParameters: query);
      if (r.statusCode == 200 && r.data is Map) return Map<String, dynamic>.from(r.data as Map);
    } catch (_) {}
    return null;
  }
}

/// Códigos WMO que devuelve Open-Meteo.
String describirCodigoClima(int codigo) {
  if (codigo == 0) return 'cielo despejado';
  if (codigo <= 3) return 'parcialmente nublado';
  if (codigo == 45 || codigo == 48) return 'niebla';
  if (codigo >= 51 && codigo <= 57) return 'llovizna';
  if (codigo >= 61 && codigo <= 67) return 'lluvia';
  if (codigo >= 71 && codigo <= 77) return 'nieve';
  if (codigo >= 80 && codigo <= 82) return 'chubascos';
  if (codigo >= 95) return 'tormenta';
  if (codigo < 0) return 'condición no informada';
  return 'condición $codigo';
}

class _Notas extends Herramienta {
  _Notas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_nota';
  @override
  String get descripcion => 'Guarda una nota en el teléfono.';
  @override
  List<Parametro> get parametros => const [
        Parametro('contenido', 'string', 'Texto de la nota', requerido: true),
        Parametro('titulo', 'string', 'Título corto. Si falta, se usa el inicio del texto'),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final contenido = args.texto('contenido');
    if (contenido == null) return _error('Nota', 'Falta el texto de la nota.');
    final titulo = args.texto('titulo') ?? (contenido.length > 42 ? '${contenido.substring(0, 42)}…' : contenido);
    final id = await s.db.crearNota(titulo, contenido);
    final conVector = await guardarVectorNota(s.db, s.dio, ctx.ajustes, id, '$titulo\n$contenido');
    return ResultadoHerramienta(
      voz: conVector
          ? 'Nota guardada, ${_nombre(ctx)}. También guardé su vector para buscarla por significado.'
          : 'Nota guardada, ${_nombre(ctx)}. Sin vector: se buscará por palabras.',
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.notas,
        titulo: 'Nota guardada',
        datos: {'notas': [{'id': id, 'titulo': titulo, 'contenido': contenido}]},
      ),
      datos: {'id': id, 'titulo': titulo},
    );
  }
}

class _BuscarNotas extends Herramienta {
  _BuscarNotas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'buscar_notas';
  @override
  String get descripcion => 'Busca notas guardadas. Sin consulta, lista las recientes.';
  @override
  List<Parametro> get parametros => const [Parametro('consulta', 'string', 'Texto a buscar')];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final consulta = args.texto('consulta') ?? '';
    if (consulta.isNotEmpty) {
      final semantica = await buscarPorVector(s.db, s.dio, ctx.ajustes, consulta);
      if (semantica != null && semantica.isNotEmpty) {
        final lista = [
          for (final n in semantica)
            {'id': n.id, 'titulo': n.titulo, 'contenido': n.contenido, 'similitud': n.puntos.toStringAsFixed(2)},
        ];
        return ResultadoHerramienta(
          voz: 'Encontré ${semantica.length} ${semantica.length == 1 ? 'nota' : 'notas'} por similitud del texto.',
          tarjeta: Tarjeta(
            tipo: TiposTarjeta.notas,
            titulo: 'Notas por significado',
            datos: {
              'notas': lista,
              'consulta': consulta,
              'aviso': 'La similitud usa vectores de Gemini. No lee otras aplicaciones.',
            },
          ),
          datos: {'cantidad': semantica.length, 'modo': 'vectores'},
        );
      }
    }
    final filas = consulta.isEmpty ? await s.db.ultimasNotas() : await s.db.buscarNotas(consulta);
    if (filas.isEmpty) {
      return ResultadoHerramienta(
        voz: 'No hay notas${consulta.isEmpty ? '' : ' con ese texto'}.',
        tarjeta: Tarjeta.texto('Notas', 'No encontré notas${consulta.isEmpty ? '' : ' para «$consulta»'}.'),
        datos: {'cantidad': 0},
      );
    }
    final lista = [
      for (final n in filas)
        {'id': n.id, 'titulo': n.titulo, 'contenido': n.contenido},
    ];
    return ResultadoHerramienta(
      voz: 'Encontré ${filas.length} ${filas.length == 1 ? 'nota' : 'notas'}.',
      tarjeta: Tarjeta(tipo: TiposTarjeta.notas, titulo: 'Notas', datos: {'notas': lista, 'consulta': consulta}),
      datos: {'cantidad': filas.length, 'notas': lista},
    );
  }
}

class _BorrarNota extends Herramienta {
  _BorrarNota(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrar_nota';
  @override
  String get descripcion => 'Borra una nota por su id, después de confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('id', 'integer', 'Identificador de la nota', requerido: true)];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final id = args.entero('id');
    if (id == null) return _error('Nota', 'Falta el identificador.');
    final ok = await ctx.confirmar('Borrar nota', 'Se eliminará la nota $id. No se puede deshacer.');
    if (!ok) {
      return ResultadoHerramienta(
        voz: 'De acuerdo, no la borro.',
        tarjeta: Tarjeta.texto('Nota', 'No se borró nada.'),
        datos: {'cancelado': true},
      );
    }
    final n = await s.db.borrarNota(id);
    if (n == 0) return _error('Nota', 'No existe una nota con ese identificador.');
    return ResultadoHerramienta(
      voz: 'Nota borrada.',
      tarjeta: Tarjeta.texto('Nota', 'Borré la nota $id.'),
      datos: {'borrados': n},
    );
  }
}

class _Recordatorio extends Herramienta {
  _Recordatorio(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'recordatorio';
  @override
  String get descripcion => 'Programa un aviso en la fecha y hora indicadas.';
  @override
  List<Parametro> get parametros => const [
        Parametro('texto', 'string', 'Qué hay que recordar', requerido: true),
        Parametro('anio', 'integer', 'Año', requerido: true),
        Parametro('mes', 'integer', 'Mes', requerido: true),
        Parametro('dia', 'integer', 'Día', requerido: true),
        Parametro('hora', 'integer', 'Hora en formato 24 h', requerido: true),
        Parametro('minuto', 'integer', 'Minuto', requerido: true),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = args.texto('texto') ?? 'Recordatorio';
    final anio = args.entero('anio');
    final mes = args.entero('mes');
    final dia = args.entero('dia');
    final hora = args.entero('hora');
    final minuto = args.entero('minuto');
    if ([anio, mes, dia, hora, minuto].contains(null)) {
      return _error('Recordatorio', 'Falta la fecha o la hora.');
    }
    final cuando = DateTime(anio!, mes!, dia!, hora!, minuto!);
    if (!cuando.isAfter(DateTime.now())) {
      return _error('Recordatorio', 'Esa hora ya pasó. Dígame una hora futura.');
    }
    if (!await _pedir(Permission.notification)) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(
          titulo: 'Notificaciones',
          explicacion: 'Sin permiso de notificaciones no puedo avisarle.',
          ajuste: 'notificaciones',
        ),
        'Falta el permiso de notificaciones.',
      );
    }
    final android = s.avisos.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    var exacto = await android?.canScheduleExactNotifications() ?? false;
    if (!exacto) {
      await android?.requestExactAlarmsPermission();
      exacto = await android?.canScheduleExactNotifications() ?? false;
    }
    final id = await s.db.crearRecordatorio(texto, cuando, exacto);
    final momento = tz.TZDateTime.from(cuando, tz.local);
    await s.avisos.zonedSchedule(
      id: id,
      title: 'Aura',
      body: texto,
      scheduledDate: momento,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'aura_recordatorios',
          'Recordatorios de Aura',
          channelDescription: 'Avisos que usted pidió a Aura',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: exacto
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
    final horaTexto = DateFormat('HH:mm, EEEE d MMM', 'es').format(cuando);
    final modo = exacto
        ? 'Quedó programado a la hora exacta.'
        : 'Android no concedió alarmas exactas: el aviso puede llegar unos minutos antes o después.';
    final tarjeta = Tarjeta(
      tipo: TiposTarjeta.recordatorio,
      titulo: 'Recordatorio',
      datos: {'texto': texto, 'cuando': horaTexto, 'exacto': exacto},
      acciones: exacto ? const [] : [AccionTarjeta.abrirAjuste('Permitir alarmas exactas', 'alarmas_exactas')],
    );
    return ResultadoHerramienta(
      voz: 'Listo, ${_nombre(ctx)}. Le aviso a las $horaTexto. $modo',
      tarjeta: tarjeta,
      datos: {'id': id, 'exacto': exacto, 'cuando': cuando.toIso8601String()},
    );
  }
}

class _Temporizador extends Herramienta {
  _Temporizador(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'temporizador';
  @override
  String get descripcion => 'Temporizador con la app de reloj del teléfono.';
  @override
  List<Parametro> get parametros => const [
        Parametro('segundos', 'integer', 'Duración en segundos', requerido: true),
        Parametro('texto', 'string', 'Etiqueta'),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final segundos = args.entero('segundos');
    if (segundos == null || segundos <= 0) return _error('Temporizador', 'La duración no es válida.');
    final texto = args.texto('texto') ?? 'Aura';
    try {
      await s.nativo.temporizador(segundos, texto);
    } on NativoException catch (e) {
      return _error('Temporizador', e.mensaje);
    }
    return ResultadoHerramienta(
      voz: 'Pedí a la app de reloj un temporizador de $segundos segundos. Si no aparece, ábrala y compruebe.',
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.recordatorio,
        titulo: 'Temporizador',
        datos: {'texto': texto, 'segundos': segundos, 'reloj': true},
      ),
      datos: {'segundos': segundos},
    );
  }
}

class _AlarmaReloj extends Herramienta {
  _AlarmaReloj(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'alarma_reloj';
  @override
  String get descripcion => 'Crea una alarma en la app de reloj del teléfono.';
  @override
  List<Parametro> get parametros => const [
        Parametro('hora', 'integer', 'Hora 0-23', requerido: true),
        Parametro('minuto', 'integer', 'Minuto', requerido: true),
        Parametro('texto', 'string', 'Etiqueta'),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final hora = args.entero('hora');
    final minuto = args.entero('minuto') ?? 0;
    if (hora == null) return _error('Alarma', 'Falta la hora.');
    final ok = await ctx.confirmar('Crear alarma', 'Crearé una alarma a las $hora:${minuto.toString().padLeft(2, '0')} en la app de reloj.');
    if (!ok) {
      return ResultadoHerramienta(voz: 'De acuerdo, no creo la alarma.', tarjeta: Tarjeta.texto('Alarma', 'No se creó la alarma.'), datos: {'cancelado': true});
    }
    try {
      await s.nativo.alarma(hora, minuto, args.texto('texto') ?? 'Aura');
    } on NativoException catch (e) {
      return _error('Alarma', e.mensaje);
    }
    return ResultadoHerramienta(
      voz: 'Pedí la alarma a la app de reloj. Conviene abrirla y confirmar que quedó activa.',
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.recordatorio,
        titulo: 'Alarma',
        datos: {'hora': hora, 'minuto': minuto, 'reloj': true},
      ),
      datos: {'hora': hora, 'minuto': minuto},
    );
  }
}

class _Agenda extends Herramienta {
  _Agenda(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'agenda';
  @override
  String get descripcion => 'Eventos del calendario de hoy.';

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    if (!await _pedir(Permission.calendarFullAccess)) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(
          titulo: 'Calendario',
          explicacion: 'Sin permiso de calendario no puedo leer sus citas.',
          ajuste: 'info_app',
          etiquetaBoton: 'Ajustes de la app',
        ),
        'Falta el permiso de calendario.',
      );
    }
    final ahora = DateTime.now();
    final inicio = DateTime(ahora.year, ahora.month, ahora.day);
    final fin = inicio.add(const Duration(days: 1));
    try {
      final eventos = await s.nativo.eventos(inicio, fin);
      final voz = eventos.isEmpty ? 'Hoy no tiene eventos en el calendario.' : 'Hoy tiene ${eventos.length} ${eventos.length == 1 ? 'evento' : 'eventos'}.';
      return ResultadoHerramienta(
        voz: voz,
        tarjeta: Tarjeta(tipo: TiposTarjeta.calendario, titulo: 'Hoy', datos: {'eventos': eventos}),
        datos: {'cantidad': eventos.length, 'eventos': eventos},
      );
    } on NativoException catch (e) {
      return _desdeNativo(e, ajuste: 'info_app', titulo: 'Calendario');
    }
  }
}

class _CrearEvento extends Herramienta {
  _CrearEvento(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_evento';
  @override
  String get descripcion => 'Crea un evento. Avisa si choca con otro.';
  @override
  List<Parametro> get parametros => const [
        Parametro('titulo', 'string', 'Título', requerido: true),
        Parametro('inicio', 'string', 'Inicio ISO 8601', requerido: true),
        Parametro('fin', 'string', 'Fin ISO 8601', requerido: true),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = args.texto('titulo');
    final inicio = DateTime.tryParse(args.texto('inicio') ?? '');
    final fin = DateTime.tryParse(args.texto('fin') ?? '');
    if (titulo == null || inicio == null || fin == null || !fin.isAfter(inicio)) {
      return _error('Calendario', 'El evento necesita título, inicio y fin válidos.');
    }
    if (!await _pedir(Permission.calendarFullAccess)) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(titulo: 'Calendario', explicacion: 'Falta el permiso de calendario.', ajuste: 'info_app'),
        'Falta el permiso de calendario.',
      );
    }
    try {
      final existentes = await s.nativo.eventos(inicio.subtract(const Duration(days: 1)), fin.add(const Duration(days: 1)));
      final choques = eventosEnConflicto(existentes, inicio.millisecondsSinceEpoch, fin.millisecondsSinceEpoch);
      final detalle = choques.isEmpty
          ? 'Crearé «$titulo».'
          : 'Choca con: ${choques.map((e) => e['titulo']).join(', ')}. ¿Lo creo de todas formas?';
      final ok = await ctx.confirmar('Crear evento', detalle);
      if (!ok) {
        return ResultadoHerramienta(
          voz: 'No creé el evento.',
          tarjeta: Tarjeta(tipo: TiposTarjeta.calendario, titulo: 'Sin cambios', datos: {'conflictos': choques}),
          datos: {'cancelado': true, 'conflictos': choques.length},
        );
      }
      final creado = await s.nativo.crearEvento(titulo, inicio, fin, null);
      return ResultadoHerramienta(
        voz: 'Evento creado en ${creado['calendario']}.',
        tarjeta: Tarjeta(
          tipo: TiposTarjeta.calendario,
          titulo: titulo,
          datos: {'creado': creado, 'conflictos': choques, 'inicio': inicio.toIso8601String()},
        ),
        datos: creado,
      );
    } on NativoException catch (e) {
      return _desdeNativo(e, ajuste: 'info_app', titulo: 'Calendario');
    }
  }
}

class _Linterna extends Herramienta {
  _Linterna(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'linterna';
  @override
  String get descripcion => 'Enciende o apaga la linterna.';
  @override
  List<Parametro> get parametros => const [Parametro('encender', 'boolean', 'true enciende, false apaga', requerido: true)];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final encender = args.booleano('encender') ?? true;
    if (!await _pedir(Permission.camera)) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(titulo: 'Linterna', explicacion: 'Android pide el permiso de cámara para usar el flash, aunque Aura no toma fotos.', ajuste: 'info_app'),
        'Falta el permiso de cámara para el flash.',
      );
    }
    try {
      await s.nativo.linterna(encender);
    } on NativoException catch (e) {
      return _error('Linterna', e.mensaje);
    }
    final voz = encender ? 'Linterna encendida.' : 'Linterna apagada.';
    return ResultadoHerramienta(
      voz: voz,
      tarjeta: Tarjeta(tipo: TiposTarjeta.control, titulo: 'Linterna', datos: {'encendida': encender}),
      datos: {'encendida': encender},
    );
  }
}

class _Volumen extends Herramienta {
  _Volumen(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'volumen';
  @override
  String get descripcion => 'Lee o fija el volumen de media, timbre o alarma, de 0 a 100.';
  @override
  List<Parametro> get parametros => const [
        Parametro('flujo', 'string', 'media, timbre o alarma', valores: ['media', 'timbre', 'alarma']),
        Parametro('porcentaje', 'integer', 'Si se omite, solo informa el volumen actual'),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final flujo = args.texto('flujo') ?? 'media';
    final porcentaje = args.entero('porcentaje');
    try {
      final actual = porcentaje == null ? await s.nativo.volumen() : null;
      final aplicado = porcentaje == null ? null : await s.nativo.fijarVolumen(flujo, porcentaje);
      final datos = actual ?? {'flujo': flujo, 'porcentaje': aplicado};
      final voz = porcentaje == null
          ? 'Volumen de media ${actual!['media']} por ciento, timbre ${actual['timbre']}, alarma ${actual['alarma']}.'
          : 'Volumen de $flujo al $aplicado por ciento.';
      return ResultadoHerramienta(
        voz: voz,
        tarjeta: Tarjeta(tipo: TiposTarjeta.control, titulo: 'Volumen', datos: Map<String, dynamic>.from(datos)),
        datos: Map<String, dynamic>.from(datos),
      );
    } on NativoException catch (e) {
      return _error('Volumen', e.mensaje);
    }
  }
}

class _VolumenRelativo extends Herramienta {
  _VolumenRelativo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'volumen_relativo';
  @override
  String get descripcion => 'Sube o baja un flujo de volumen 10 puntos.';
  @override
  List<Parametro> get parametros => const [
        Parametro('flujo', 'string', 'media, timbre o alarma'),
        Parametro('subir', 'boolean', 'true sube, false baja', requerido: true),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final flujo = args.texto('flujo') ?? 'media';
    final subir = args.booleano('subir') ?? true;
    try {
      final actual = await s.nativo.volumen();
      final base = (actual[flujo] as num?)?.toInt() ?? 0;
      final destino = (base + (subir ? 10 : -10)).clamp(0, 100);
      final aplicado = await s.nativo.fijarVolumen(flujo, destino);
      return ResultadoHerramienta(
        voz: 'Volumen de $flujo al $aplicado por ciento.',
        tarjeta: Tarjeta(tipo: TiposTarjeta.control, titulo: 'Volumen', datos: {'flujo': flujo, 'porcentaje': aplicado}),
        datos: {'porcentaje': aplicado},
      );
    } on NativoException catch (e) {
      return _error('Volumen', e.mensaje);
    }
  }
}

class _Brillo extends Herramienta {
  _Brillo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'brillo';
  @override
  String get descripcion => 'Ajusta el brillo. Sin permiso de escritura solo cambia la ventana de Aura.';
  @override
  List<Parametro> get parametros => const [Parametro('porcentaje', 'integer', 'De 1 a 100', requerido: true)];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final porcentaje = args.entero('porcentaje');
    if (porcentaje == null) return _error('Brillo', 'Dígame un porcentaje, por ejemplo «brillo 40».');
    try {
      final resultado = await s.nativo.brillo(porcentaje);
      final sistema = resultado['sistema'] == true;
      final voz = sistema
          ? 'Brillo del sistema al ${resultado['porcentaje']} por ciento.'
          : 'Cambié el brillo solo dentro de Aura. Para el brillo de todo el teléfono conceda «modificar ajustes del sistema».';
      return ResultadoHerramienta(
        voz: voz,
        tarjeta: Tarjeta(
          tipo: TiposTarjeta.control,
          titulo: 'Brillo',
          datos: resultado,
          acciones: sistema ? const [] : [AccionTarjeta.abrirAjuste('Permitir modificar ajustes', 'escribir_ajustes')],
        ),
        datos: resultado,
      );
    } on NativoException catch (e) {
      return _error('Brillo', e.mensaje);
    }
  }
}

class _AbrirApp extends Herramienta {
  _AbrirApp(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'abrir_app';
  @override
  String get descripcion => 'Abre una aplicación instalada por su nombre.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre visible de la app', requerido: true)];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final paqueteDirecto = args.texto('paquete');
    if (paqueteDirecto != null) {
      final abierta = await s.nativo.abrirApp(paqueteDirecto);
      if (!abierta) return _error('Aplicaciones', 'Android no permitió abrir esa aplicación.');
      final visible = args.texto('nombre') ?? paqueteDirecto;
      return ResultadoHerramienta(
        voz: 'Abro $visible.',
        tarjeta: Tarjeta(tipo: TiposTarjeta.control, titulo: 'Aplicación', datos: {'nombre': visible, 'abierta': true}),
        datos: {'abierta': true},
      );
    }
    final buscado = normalizar(args.texto('nombre') ?? '');
    if (buscado.isEmpty) return _error('Aplicaciones', 'Dígame qué aplicación abrir.');
    final apps = await s.nativo.listarApps();
    final exactas = apps.where((a) => normalizar(a['nombre']?.toString() ?? '') == buscado).toList();
    final parciales = exactas.isNotEmpty
        ? exactas
        : apps.where((a) => normalizar(a['nombre']?.toString() ?? '').contains(buscado)).take(6).toList();
    if (parciales.isEmpty) {
      return _error('Aplicaciones', 'No encontré una app llamada «${args.texto('nombre')}» entre las que tienen icono.');
    }
    if (parciales.length > 1 && exactas.length != 1) {
      return ResultadoHerramienta(
        voz: 'Hay varias aplicaciones parecidas. Elija una.',
        tarjeta: Tarjeta(
          tipo: TiposTarjeta.lista,
          titulo: 'Aplicaciones',
          datos: {
            'elementos': [for (final a in parciales) a['nombre']],
          },
          acciones: [
            for (final a in parciales)
              AccionTarjeta.herramienta(a['nombre'].toString(), 'abrir_app', {'nombre': a['nombre'], 'paquete': a['paquete']}),
          ],
        ),
        datos: {'opciones': parciales.length},
      );
    }
    final elegida = exactas.length == 1 ? exactas.first : parciales.first;
    final paquete = args.texto('paquete') ?? elegida['paquete'].toString();
    final abierta = await s.nativo.abrirApp(paquete);
    if (!abierta) return _error('Aplicaciones', 'Android no permitió abrir ${elegida['nombre']}.');
    return ResultadoHerramienta(
      voz: 'Abro ${elegida['nombre']}.',
      tarjeta: Tarjeta(tipo: TiposTarjeta.control, titulo: 'Aplicación', datos: {'nombre': elegida['nombre'], 'abierta': true}),
      datos: {'abierta': true, 'nombre': elegida['nombre']},
    );
  }
}

class _AbrirAjuste extends Herramienta {
  _AbrirAjuste(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'abrir_ajuste';
  @override
  String get descripcion => 'Abre un panel de ajustes de Android.';
  @override
  List<Parametro> get parametros => const [Parametro('ajuste', 'string', 'Clave del ajuste', requerido: true)];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ajuste = args.texto('ajuste') ?? 'general';
    final abierto = await s.nativo.abrirAjuste(ajuste);
    final distinto = abierto != ajuste;
    return ResultadoHerramienta(
      voz: distinto
          ? 'Ese panel no existe en este teléfono. Abrí la información de la aplicación.'
          : 'Abro el ajuste.',
      tarjeta: Tarjeta(tipo: TiposTarjeta.control, titulo: 'Ajustes', datos: {'pedido': ajuste, 'abierto': abierto}),
      datos: {'abierto': abierto},
    );
  }
}

class _Accion extends Herramienta {
  _Accion(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'accion';
  @override
  String get descripcion => 'Acción global: bloquear, notificaciones, ajustes_rapidos, captura, inicio, atras, recientes.';
  @override
  List<Parametro> get parametros => const [Parametro('accion', 'string', 'Nombre de la acción', requerido: true)];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final accion = args.texto('accion') ?? '';
    final ok = await ctx.confirmar('Confirmar', 'Aura ejecutará: $accion.');
    if (!ok) {
      return ResultadoHerramienta(voz: 'De acuerdo, no hago nada.', tarjeta: Tarjeta.texto('Acción', 'Cancelada.'), datos: {'cancelado': true});
    }
    try {
      final via = await s.nativo.accionGlobal(accion);
      return ResultadoHerramienta(
        voz: 'Hecho, por $via.',
        tarjeta: Tarjeta(tipo: TiposTarjeta.control, titulo: 'Acción', datos: {'accion': accion, 'via': via}),
        datos: {'via': via},
      );
    } on NativoException catch (e) {
      final ajuste = accion == 'bloquear' ? 'accesibilidad' : 'accesibilidad';
      return _desdeNativo(e, ajuste: ajuste, titulo: 'Accesibilidad');
    }
  }
}

class _Llamar extends Herramienta {
  _Llamar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'llamar';
  @override
  String get descripcion => 'Llama a un contacto o número, siempre con confirmación.';
  @override
  List<Parametro> get parametros => const [
        Parametro('destino', 'string', 'Nombre o número'),
        Parametro('numero', 'string', 'Número ya resuelto'),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final directo = args.texto('numero');
    if (directo != null) return _marcar(directo, args.texto('destino') ?? directo, ctx);
    final destino = args.texto('destino') ?? '';
    if (destino.isEmpty) return _error('Llamada', 'Dígame a quién llamar.');
    if (RegExp(r'^[+\d][\d\s-]{5,}$').hasMatch(destino)) return _marcar(destino, destino, ctx);
    if (!await _pedir(Permission.contacts)) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(titulo: 'Contactos', explicacion: 'Sin contactos no puedo buscar ese nombre. Puede dictarme el número.', ajuste: 'info_app'),
        'Falta el permiso de contactos.',
      );
    }
    final encontrados = await s.nativo.buscarContactos(destino);
    if (encontrados.isEmpty) return _error('Llamada', 'No encontré a «$destino» en los contactos.');
    if (encontrados.length > 1) {
      return ResultadoHerramienta(
        voz: 'Hay varios contactos. Elija uno.',
        tarjeta: Tarjeta(
          tipo: TiposTarjeta.comunicacion,
          titulo: 'Contactos',
          datos: {'contactos': encontrados},
          acciones: [
            for (final c in encontrados)
              AccionTarjeta.herramienta('${c['nombre']} ${c['numero']}', 'llamar', {'numero': c['numero'], 'destino': c['nombre']}),
          ],
        ),
        datos: {'opciones': encontrados.length},
      );
    }
    final unico = encontrados.first;
    return _marcar(unico['numero'].toString(), unico['nombre'].toString(), ctx);
  }

  Future<ResultadoHerramienta> _marcar(String numero, String nombre, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('Llamar', 'Llamaré a $nombre, $numero.');
    if (!ok) {
      return ResultadoHerramienta(voz: 'No llamo.', tarjeta: Tarjeta.texto('Llamada', 'Llamada cancelada.'), datos: {'cancelado': true});
    }
    if (!await _pedir(Permission.phone)) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(titulo: 'Teléfono', explicacion: 'Sin el permiso de teléfono no marco la llamada. El número es $numero.', ajuste: 'info_app'),
        'Falta el permiso para llamar.',
      );
    }
    try {
      await s.nativo.llamar(numero);
    } on NativoException catch (e) {
      return _error('Llamada', e.mensaje);
    }
    return ResultadoHerramienta(
      voz: 'Llamando a $nombre.',
      tarjeta: Tarjeta(tipo: TiposTarjeta.comunicacion, titulo: 'Llamada', datos: {'nombre': nombre, 'numero': numero, 'estado': 'marcada'}),
      datos: {'numero': numero},
    );
  }
}

class _Sms extends Herramienta {
  _Sms(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'sms';
  @override
  String get descripcion => 'Envía un SMS tras confirmación. Informa si la operadora lo rechaza.';
  @override
  List<Parametro> get parametros => const [
        Parametro('destino', 'string', 'Nombre o número'),
        Parametro('mensaje', 'string', 'Texto del SMS', requerido: true),
        Parametro('numero', 'string', 'Número ya resuelto'),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    var mensaje = args.texto('mensaje');
    var destino = args.texto('destino') ?? '';
    final frase = args.texto('frase');
    if (frase != null && (mensaje == null || destino.isEmpty)) {
      final separado = RegExp(r'(?:a|al)\s+(.+?)\s+(?:diciendo|que diga|:)\s+(.+)$', caseSensitive: false).firstMatch(frase);
      destino = destino.isEmpty ? (separado?.group(1)?.trim() ?? '') : destino;
      mensaje ??= separado?.group(2)?.trim();
    }
    if (mensaje == null || mensaje.isEmpty) return _error('SMS', 'Falta el texto del mensaje.');
    final numero = args.texto('numero');
    if (numero != null) return _enviar(numero, destino.isEmpty ? numero : destino, mensaje, ctx);
    if (destino.isEmpty) return _error('SMS', 'Dígame a quién escribir.');
    if (RegExp(r'^[+\d][\d\s-]{5,}$').hasMatch(destino)) return _enviar(destino, destino, mensaje, ctx);
    if (!await _pedir(Permission.contacts)) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(titulo: 'Contactos', explicacion: 'Sin contactos no busco el nombre. Dicte el número.', ajuste: 'info_app'),
        'Falta el permiso de contactos.',
      );
    }
    final encontrados = await s.nativo.buscarContactos(destino);
    if (encontrados.isEmpty) return _error('SMS', 'No encontré a «$destino».');
    if (encontrados.length > 1) {
      return ResultadoHerramienta(
        voz: 'Hay varios contactos. Elija el destinatario.',
        tarjeta: Tarjeta(
          tipo: TiposTarjeta.comunicacion,
          titulo: 'SMS',
          datos: {'mensaje': mensaje},
          acciones: [
            for (final c in encontrados)
              AccionTarjeta.herramienta('${c['nombre']}', 'sms', {'numero': c['numero'], 'destino': c['nombre'], 'mensaje': mensaje}),
          ],
        ),
        datos: {'opciones': encontrados.length},
      );
    }
    final unico = encontrados.first;
    return _enviar(unico['numero'].toString(), unico['nombre'].toString(), mensaje, ctx);
  }

  Future<ResultadoHerramienta> _enviar(String numero, String nombre, String mensaje, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('Enviar SMS', 'Enviaré a $nombre ($numero): «$mensaje».');
    if (!ok) {
      return ResultadoHerramienta(voz: 'No envío el mensaje.', tarjeta: Tarjeta.texto('SMS', 'Mensaje cancelado.'), datos: {'cancelado': true});
    }
    if (!await _pedir(Permission.sms)) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(titulo: 'SMS', explicacion: 'Sin el permiso de SMS no envío el mensaje.', ajuste: 'info_app'),
        'Falta el permiso de SMS.',
      );
    }
    try {
      await s.nativo.enviarSms(numero, mensaje);
    } on NativoException catch (e) {
      return _error('SMS', e.mensaje);
    }
    return ResultadoHerramienta(
      voz: 'Android confirmó el envío a $nombre. Aura no puede saber si la otra persona lo recibió.',
      tarjeta: Tarjeta(tipo: TiposTarjeta.comunicacion, titulo: 'SMS enviado', datos: {'nombre': nombre, 'numero': numero, 'mensaje': mensaje}),
      datos: {'enviado': true},
    );
  }
}

class _Traducir extends Herramienta {
  @override
  String get nombre => 'traducir';
  @override
  String get descripcion => 'Traduce en el teléfono con ML Kit. La primera vez descarga el idioma.';
  @override
  List<Parametro> get parametros => const [
        Parametro('texto', 'string', 'Texto a traducir', requerido: true),
        Parametro('destino', 'string', 'Idioma destino: en, pt, fr, it, de o es', requerido: true),
        Parametro('origen', 'string', 'Idioma origen. Por defecto español'),
      ];

  static const _idiomas = {
    'es': TranslateLanguage.spanish,
    'en': TranslateLanguage.english,
    'pt': TranslateLanguage.portuguese,
    'fr': TranslateLanguage.french,
    'it': TranslateLanguage.italian,
    'de': TranslateLanguage.german,
    'ingles': TranslateLanguage.english,
    'english': TranslateLanguage.english,
    'portugues': TranslateLanguage.portuguese,
    'frances': TranslateLanguage.french,
    'italiano': TranslateLanguage.italian,
    'aleman': TranslateLanguage.german,
    'espanol': TranslateLanguage.spanish,
  };

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    var texto = args.texto('texto');
    var destinoNombre = args.texto('destino');
    final frase = args.texto('frase');
    if (frase != null) {
      final m = RegExp(r'traduc\w*\s+(?:al?\s+)?([a-záéíóúñ]+)\s*[:\s]\s*(.+)$', caseSensitive: false).firstMatch(frase);
      destinoNombre ??= m?.group(1);
      texto ??= m?.group(2)?.trim();
    }
    if (texto == null || texto.isEmpty) return _error('Traducción', 'Falta el texto.');
    final destino = _idiomas[normalizar(destinoNombre ?? 'en')];
    final origen = _idiomas[normalizar(args.texto('origen') ?? 'es')] ?? TranslateLanguage.spanish;
    if (destino == null) {
      return _error('Traducción', 'Idioma no disponible sin conexión. Use inglés, portugués, francés, italiano, alemán o español.');
    }
    if (destino == origen) return _error('Traducción', 'El origen y el destino son el mismo idioma.');
    final gestor = OnDeviceTranslatorModelManager();
    try {
      for (final idioma in {origen, destino}) {
        if (!await gestor.isModelDownloaded(idioma.bcpCode)) {
          final bajo = await gestor.downloadModel(idioma.bcpCode, isWifiRequired: false);
          if (!bajo) {
            return _error('Traducción', 'No pude descargar el modelo de ${idioma.bcpCode}. Hace falta conexión la primera vez.');
          }
        }
      }
      final traductor = OnDeviceTranslator(sourceLanguage: origen, targetLanguage: destino);
      try {
        final resultado = await traductor.translateText(texto);
        return ResultadoHerramienta(
          voz: resultado,
          tarjeta: Tarjeta(
            tipo: TiposTarjeta.traduccion,
            titulo: 'Traducción',
            datos: {'original': texto, 'traduccion': resultado, 'destino': destino.bcpCode, 'enDispositivo': true},
          ),
          datos: {'traduccion': resultado},
        );
      } finally {
        await traductor.close();
      }
    } catch (e) {
      return _error('Traducción', 'ML Kit no pudo traducir: $e');
    }
  }
}

class _Calcular extends Herramienta {
  @override
  String get nombre => 'calcular';
  @override
  String get descripcion => 'Calcula una expresión en el teléfono.';
  @override
  List<Parametro> get parametros => const [Parametro('expresion', 'string', 'Por ejemplo 15% de 80', requerido: true)];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final expresion = args.texto('expresion') ?? '';
    final resultado = calcularExpresion(expresion);
    if (resultado == null) return _error('Cálculo', 'No pude calcular «$expresion».');
    return ResultadoHerramienta(
      voz: 'El resultado es ${resultado.texto}.',
      tarjeta: Tarjeta(tipo: TiposTarjeta.calculo, titulo: 'Cálculo', datos: {'expresion': expresion, 'resultado': resultado.texto}),
      datos: {'resultado': resultado.valor},
    );
  }
}

class _Convertir extends Herramienta {
  @override
  String get nombre => 'convertir';
  @override
  String get descripcion => 'Convierte longitud, masa, volumen o temperatura.';
  @override
  List<Parametro> get parametros => const [
        Parametro('valor', 'number', 'Cantidad', requerido: true),
        Parametro('desde', 'string', 'Unidad de origen', requerido: true),
        Parametro('hacia', 'string', 'Unidad de destino', requerido: true),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final valor = args.numero('valor');
    final desde = args.texto('desde');
    final hacia = args.texto('hacia');
    if (valor == null || desde == null || hacia == null) return _error('Conversión', 'Dígame valor y unidades.');
    final conversion = convertirUnidades(valor, desde, hacia);
    if (conversion == null) return _error('Conversión', 'No convierto de $desde a $hacia.');
    final texto = '${formatearNumero(conversion.resultado)} ${conversion.unidadResultado}';
    return ResultadoHerramienta(
      voz: 'Son $texto.',
      tarjeta: Tarjeta(tipo: TiposTarjeta.conversion, titulo: 'Conversión', datos: {
        'valor': valor,
        'desde': conversion.desde,
        'hacia': conversion.hacia,
        'resultado': texto,
      }),
      datos: {'resultado': conversion.resultado, 'unidad': conversion.unidadResultado},
    );
  }
}

class _Buscar extends Herramienta {
  _Buscar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'buscar';
  @override
  String get descripcion => 'Busca en Wikipedia en español y, si no hay artículo, en DuckDuckGo. Cita la fuente.';
  @override
  List<Parametro> get parametros => const [Parametro('consulta', 'string', 'Qué buscar', requerido: true)];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final consulta = args.texto('consulta');
    if (consulta == null) return _error('Búsqueda', 'Dígame qué buscar.');
    try {
      final wiki = await _wikipedia(consulta);
      if (wiki != null) return wiki;
      final ddg = await _duckduckgo(consulta);
      if (ddg != null) return ddg;
    } on DioException {
      return _error('Búsqueda', 'No hay conexión para buscar. No invento la respuesta.');
    }
    return _error('Búsqueda', 'No encontré una fuente para «$consulta».');
  }

  Future<ResultadoHerramienta?> _wikipedia(String consulta) async {
    final titulo = await _titulo(consulta);
    if (titulo == null) return null;
    final r = await s.dio.get<dynamic>(
      'https://es.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(titulo)}',
      options: Options(validateStatus: (c) => c != null && c < 500),
    );
    if (r.statusCode != 200 || r.data is! Map) return null;
    final mapa = Map<String, dynamic>.from(r.data as Map);
    final extracto = mapa['extract']?.toString() ?? '';
    if (extracto.isEmpty) return null;
    final url = (mapa['content_urls'] as Map?)?['desktop'];
    final enlace = url is Map ? url['page']?.toString() ?? '' : '';
    final habla = extracto.length > 280 ? '${extracto.substring(0, 280)}…' : extracto;
    return ResultadoHerramienta(
      voz: habla,
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.busqueda,
        titulo: mapa['title']?.toString() ?? titulo,
        datos: {'texto': extracto, 'fuente': 'Wikipedia en español', 'url': enlace},
        acciones: enlace.isEmpty ? const [] : [AccionTarjeta.url('Abrir fuente', enlace)],
      ),
      datos: {'titulo': mapa['title'], 'fuente': enlace},
    );
  }

  Future<String?> _titulo(String consulta) async {
    final directo = await s.dio.get<dynamic>(
      'https://es.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(consulta.replaceAll(' ', '_'))}',
      options: Options(validateStatus: (c) => c != null && c < 500),
    );
    if (directo.statusCode == 200) return consulta.replaceAll(' ', '_');
    final busca = await s.dio.get<dynamic>(
      'https://es.wikipedia.org/w/api.php',
      queryParameters: {'action': 'opensearch', 'search': consulta, 'limit': 1, 'namespace': 0, 'format': 'json'},
    );
    final data = busca.data;
    if (data is List && data.length > 1 && data[1] is List && (data[1] as List).isNotEmpty) {
      return (data[1] as List).first.toString().replaceAll(' ', '_');
    }
    return null;
  }

  Future<ResultadoHerramienta?> _duckduckgo(String consulta) async {
    final r = await s.dio.get<dynamic>(
      'https://api.duckduckgo.com/',
      queryParameters: {'q': consulta, 'format': 'json', 'no_html': 1, 'skip_disambig': 1},
    );
    if (r.data is! Map) return null;
    final mapa = Map<String, dynamic>.from(r.data as Map);
    final resumen = mapa['AbstractText']?.toString() ?? '';
    if (resumen.isEmpty) return null;
    final url = mapa['AbstractURL']?.toString() ?? '';
    return ResultadoHerramienta(
      voz: resumen,
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.busqueda,
        titulo: mapa['Heading']?.toString() ?? consulta,
        datos: {'texto': resumen, 'fuente': mapa['AbstractSource']?.toString() ?? 'DuckDuckGo', 'url': url},
        acciones: url.isEmpty ? const [] : [AccionTarjeta.url('Abrir fuente', url)],
      ),
      datos: {'fuente': url},
    );
  }
}

class _Dolar extends Herramienta {
  _Dolar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'dolar';
  @override
  String get descripcion => 'Tasa de referencia del dólar oficial en Venezuela. No es el BCV.';

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    TasaDolar? tasa;
    try {
      final primera = await s.dio.get<dynamic>(
        'https://ve.dolarapi.com/v1/dolares/oficial',
        options: Options(validateStatus: (c) => c != null && c < 500),
      );
      if (primera.statusCode == 200 && primera.data is Map) {
        tasa = interpretarDolarApi(Map<String, dynamic>.from(primera.data as Map));
      }
    } catch (_) {}
    if (tasa == null) {
      try {
        final segunda = await s.dio.get<dynamic>('https://bcv.today/api/v1/rate.json');
        if (segunda.statusCode == 200 && segunda.data is Map) {
          tasa = interpretarBcvToday(Map<String, dynamic>.from(segunda.data as Map));
        }
      } catch (_) {}
    }
    if (tasa == null) {
      return _error('Dólar', 'Ninguna fuente pública respondió con una tasa válida. No invento el valor.');
    }
    final texto = tasa.bolivaresPorDolar.toStringAsFixed(4);
    return ResultadoHerramienta(
      voz: 'La referencia es $texto bolívares por dólar. ${tasa.aviso}',
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.dolar,
        titulo: 'Dólar oficial, referencia',
        datos: {
          'tasa': tasa.bolivaresPorDolar,
          'fuente': tasa.fuente,
          'fecha': tasa.fecha,
          'aviso': tasa.aviso,
        },
      ),
      datos: {'tasa': tasa.bolivaresPorDolar, 'fuente': tasa.fuente, 'fecha': tasa.fecha},
    );
  }
}

class _Gasto extends Herramienta {
  _Gasto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'gasto';
  @override
  String get descripcion => 'Registra un gasto en dólares o bolívares.';
  @override
  List<Parametro> get parametros => const [
        Parametro('monto', 'number', 'Cantidad', requerido: true),
        Parametro('moneda', 'string', 'USD o VES'),
        Parametro('categoria', 'string', 'comida, transporte, servicios, salud, hogar u otro'),
        Parametro('descripcion', 'string', 'Nota'),
        Parametro('frase', 'string', 'Frase completa si el monto viene escrito'),
      ];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    GastoInterpretado? leido;
    final frase = args.texto('frase');
    if (frase != null) leido = interpretarGasto(frase);
    final monto = args.numero('monto') ?? leido?.monto;
    if (monto == null) return _error('Gasto', 'No entendí el monto.');
    final moneda = (args.texto('moneda') ?? leido?.moneda ?? 'USD').toUpperCase();
    final categoria = normalizarCategoria(args.texto('categoria') ?? leido?.categoria);
    final descripcion = args.texto('descripcion') ?? leido?.descripcion ?? categoria;
    double? tasa;
    double? usd = moneda == 'USD' ? monto : null;
    if (moneda == 'VES') {
      final consulta = await _Dolar(s).ejecutar(const {}, ctx);
      final valor = consulta.datos['tasa'];
      if (valor is num && valor > 0) {
        tasa = valor.toDouble();
        usd = monto / tasa;
      }
    }
    final id = await s.db.registrarGasto(GastosCompanion.insert(
      monto: monto,
      moneda: moneda,
      descripcion: descripcion,
      categoria: categoria,
      fecha: DateTime.now(),
      montoUsd: usd == null ? const Value.absent() : Value(usd),
      tasa: tasa == null ? const Value.absent() : Value(tasa),
    ));
    final aviso = moneda == 'VES' && tasa == null
        ? ' Lo guardé en bolívares. No había tasa para convertirlo.'
        : '';
    return ResultadoHerramienta(
      voz: 'Anoté $monto $moneda en $categoria.$aviso',
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.gastos,
        titulo: 'Gasto anotado',
        datos: {'id': id, 'monto': monto, 'moneda': moneda, 'categoria': categoria, 'usd': usd, 'tasa': tasa},
      ),
      datos: {'id': id},
    );
  }
}

class _ListarGastos extends Herramienta {
  _ListarGastos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_gastos';
  @override
  String get descripcion => 'Gastos de los últimos 30 días.';

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final desde = DateTime.now().subtract(const Duration(days: 30));
    final filas = await s.db.gastosDesde(desde);
    if (filas.isEmpty) {
      return ResultadoHerramienta(voz: 'No hay gastos anotados en 30 días.', tarjeta: Tarjeta.texto('Gastos', 'Aún no hay gastos.'), datos: {'cantidad': 0});
    }
    final porCategoria = <String, double>{};
    for (final g in filas) {
      final usd = g.montoUsd ?? (g.moneda == 'USD' ? g.monto : 0);
      porCategoria[g.categoria] = (porCategoria[g.categoria] ?? 0) + usd;
    }
    final lista = [
      for (final g in filas)
        {'monto': g.monto, 'moneda': g.moneda, 'categoria': g.categoria, 'descripcion': g.descripcion, 'usd': g.montoUsd},
    ];
    return ResultadoHerramienta(
      voz: 'En 30 días anotó ${filas.length} gastos.',
      tarjeta: Tarjeta(tipo: TiposTarjeta.gastos, titulo: 'Gastos', datos: {'gastos': lista, 'porCategoria': porCategoria}),
      datos: {'cantidad': filas.length, 'porCategoria': porCategoria},
    );
  }
}

class _Red extends Herramienta {
  _Red(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'red';
  @override
  String get descripcion => 'Tipo de red, IP local, latencia HTTP y una muestra de velocidad. No es un test de laboratorio.';

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tipos = await (s.conectividad ?? Connectivity()).checkConnectivity();
    final nombres = tipos.map((t) => t.name).toList();
    String? ip;
    try {
      final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4, includeLoopback: false);
      for (final interfaz in interfaces) {
        for (final direccion in interfaz.addresses) {
          if (!direccion.isLoopback) {
            ip = direccion.address;
            break;
          }
        }
        if (ip != null) break;
      }
    } catch (_) {
      ip = null;
    }
    int? latencia;
    int? variacion;
    String? falloLatencia;
    final muestras = <int>[];
    try {
      for (var i = 0; i < 3; i++) {
        final reloj = Stopwatch()..start();
        await s.dio.head<dynamic>(
          'https://www.gstatic.com/generate_204',
          options: Options(validateStatus: (c) => c != null && c < 500, receiveTimeout: const Duration(seconds: 8)),
        );
        reloj.stop();
        muestras.add(reloj.elapsedMilliseconds);
      }
      latencia = muestras.reduce((a, b) => a + b) ~/ muestras.length;
      final media = latencia.toDouble();
      variacion = (muestras.map((m) => (m - media).abs()).reduce((a, b) => a + b) / muestras.length).round();
    } catch (e) {
      falloLatencia = muestras.isEmpty ? 'No pude medir la latencia HTTP.' : null;
      if (muestras.isNotEmpty) latencia = muestras.reduce((a, b) => a + b) ~/ muestras.length;
    }
    int? rssi;
    try {
      final senal = await s.nativo.puente('senalWifi');
      final valor = senal['rssi'];
      if (valor is num) rssi = valor.toInt();
    } catch (_) {
      rssi = null;
    }
    double? mbps;
    int? bytes;
    String? falloVelocidad;
    try {
      final reloj = Stopwatch()..start();
      final descarga = await s.dio.get<List<int>>(
        'https://speed.cloudflare.com/__down?bytes=200000',
        options: Options(responseType: ResponseType.bytes, receiveTimeout: const Duration(seconds: 20)),
      );
      reloj.stop();
      bytes = descarga.data?.length ?? 0;
      final segundos = reloj.elapsedMilliseconds / 1000;
      if (bytes > 0 && segundos > 0) mbps = bytes * 8 / segundos / 1000000;
    } catch (_) {
      falloVelocidad = 'No pude descargar la muestra de velocidad.';
    }
    final voz = StringBuffer('Red: ${nombres.join(', ')}.');
    if (ip != null) voz.write(' IP local $ip.');
    if (latencia != null) voz.write(' Latencia HTTP media $latencia milisegundos.');
    if (mbps != null) voz.write(' Una muestra dio ${mbps.toStringAsFixed(1)} megabits por segundo.');
    return ResultadoHerramienta(
      voz: voz.toString(),
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.red,
        titulo: 'Red',
        datos: {
          'tipos': nombres,
          'ip': ip,
          'latenciaMs': latencia,
          'variacionMs': variacion,
          'rssi': rssi,
          'muestraBytes': bytes,
          'mbps': mbps,
          'aviso': 'La latencia es HTTP, no un ping ICMP. La variación es la desviación media de tres muestras. La señal Wi-Fi, si aparece, no incluye el nombre de la red. La velocidad es una sola descarga corta.',
          'falloLatencia': ?falloLatencia,
          'falloVelocidad': ?falloVelocidad,
        },
      ),
      datos: {'tipos': nombres, 'ip': ip, 'latenciaMs': latencia, 'mbps': mbps},
    );
  }
}

class _Notificaciones extends Herramienta {
  _Notificaciones(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'notificaciones';
  @override
  String get descripcion => 'Lee las notificaciones activas si el acceso está concedido.';

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final lista = await s.nativo.notificacionesActivas();
      if (lista.isEmpty) {
        return ResultadoHerramienta(
          voz: 'No hay notificaciones activas de otras aplicaciones.',
          tarjeta: Tarjeta.texto('Notificaciones', 'No hay notificaciones activas ahora mismo.'),
          datos: {'cantidad': 0},
        );
      }
      final acciones = <AccionTarjeta>[
        AccionTarjeta.herramienta('Resumir el texto visible', 'resumen_notificaciones', const {}),
      ];
      for (final aviso in lista.take(4)) {
        if (aviso['puedeResponder'] == true && aviso['clave'] != null) {
          acciones.add(AccionTarjeta.pantalla('Responder a ${aviso['app'] ?? 'la app'}', 'responder:${aviso['clave']}'));
        }
      }
      return ResultadoHerramienta(
        voz: 'Tiene ${lista.length} notificaciones activas. El resumen usa solo el texto visible, no el chat completo.',
        tarjeta: Tarjeta(
          tipo: TiposTarjeta.notificaciones,
          titulo: 'Notificaciones',
          datos: {'notificaciones': lista},
          acciones: acciones,
        ),
        datos: {'cantidad': lista.length},
      );
    } on NativoException catch (e) {
      return _desdeNativo(e, ajuste: 'acceso_notificaciones', titulo: 'Notificaciones');
    }
  }
}

class _Vision extends Herramienta {
  @override
  String get nombre => 'vision';
  @override
  String get descripcion => 'Abre el lector de texto (ocr) o de códigos QR.';
  @override
  List<Parametro> get parametros => const [Parametro('modo', 'string', 'ocr o qr', valores: ['ocr', 'qr'])];

  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final modo = args.texto('modo') ?? 'ocr';
    final texto = await ctx.navegar(modo == 'qr' ? 'qr' : 'ocr');
    if (texto == null || texto.trim().isEmpty) {
      return ResultadoHerramienta(
        voz: 'No leí nada.',
        tarjeta: Tarjeta.texto(modo == 'qr' ? 'QR' : 'Texto', 'No se obtuvo un resultado. Puede intentarlo de nuevo.'),
        datos: {'vacio': true},
        exito: false,
      );
    }
    return ResultadoHerramienta(
      voz: texto.length > 180 ? '${texto.substring(0, 180)}…' : texto,
      tarjeta: Tarjeta(
        tipo: modo == 'qr' ? TiposTarjeta.qr : TiposTarjeta.ocr,
        titulo: modo == 'qr' ? 'Código QR' : 'Texto leído',
        datos: {'texto': texto},
        acciones: [AccionTarjeta.copiar(texto)],
      ),
      datos: {'texto': texto},
    );
  }
}
