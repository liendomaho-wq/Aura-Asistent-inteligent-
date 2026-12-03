import '../core/platform/aura_nativo.dart';
import '../core/texto.dart';
import '../features/cards/tarjeta.dart';
import '../features/fase3/logica_fase3.dart';
import 'herramienta.dart';
import 'herramientas.dart';

List<Herramienta> crearHerramientasFase3(ServiciosAura s) => [
      _SaludSistema(s),
      _Accesibilidad(s),
      _EscalaTexto(s),
      _LeerPantalla(s),
      _Sensores(s),
      _CrearRutina(s),
      _ListarRutinas(s),
      _EjecutarRutina(s),
      _BorrarRutina(s),
      _Publicar(),
    ];

ResultadoHerramienta _fallo3(String titulo, String detalle) =>
    ResultadoHerramienta.fallo(Tarjeta.error(titulo, detalle), detalle);

class _SaludSistema extends Herramienta {
  _SaludSistema(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'salud_sistema';
  @override
  String get descripcion => 'Mediciones reales del sistema: térmico, corriente, pantalla, tiempo encendido y tamaño del APK. No cambia el puntaje 0-100.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final dato = await s.nativo.saludSistema();
      final memoria = await s.nativo.memoria();
      final termico = describirTermico(dato['termico']?.toString());
      final corriente = dato['corrienteMicroamperios'];
      final corrienteTexto = corriente is num
          ? 'Corriente que reporta Android: ${(corriente / 1000).toStringAsFixed(0)} mA. El signo depende del fabricante.'
          : 'Android no entregó la corriente de la batería.';
      final carga = dato['milisegundosParaCargar'];
      final cargaTexto = carga is num
          ? 'Tiempo estimado de carga que informa el sistema: ${(carga / 60000).round()} minutos.'
          : 'El sistema no estima cuánto falta para cargar.';
      final encendido = dato['encendidoMs'];
      final horas = encendido is num ? (encendido / 3600000).toStringAsFixed(1) : 'desconocido';
      final texto = '$termico\n'
          '$corrienteTexto\n'
          '$cargaTexto\n'
          'Encendido desde hace $horas horas.\n'
          'Pantalla: ${dato['anchoPx']}×${dato['altoPx']} px, ${dato['hercios']} Hz.\n'
          'Android ${dato['versionAndroid']} (SDK ${dato['sdk']}), ${dato['fabricante']} ${dato['modelo']}.\n'
          'Memoria baja ahora: ${memoria['bajaMemoria'] == true ? 'sí' : 'no'}.\n'
          'APK instalado: ${dato['apkBytes'] ?? 'no medido'} bytes.\n'
          'Estas cifras no entran en el puntaje 0-100.';
      return ResultadoHerramienta(
        voz: termico,
        tarjeta: Tarjeta(tipo: 'salud_sistema', titulo: 'Sistema', datos: {'texto': texto}),
      );
    } on NativoException catch (e) {
      return _fallo3('Sistema', e.mensaje);
    }
  }
}

class _Accesibilidad extends Herramienta {
  _Accesibilidad(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'accesibilidad';
  @override
  String get descripcion => 'Lee el tamaño de texto, la animación, TalkBack y el contraste que Android tiene activos.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final dato = await s.nativo.accesibilidadSistema();
      final servicios = (dato['servicios'] as List?)?.join('\n') ?? '';
      final texto = 'Escala de texto: ${dato['escalaTexto']}.\n'
          'Escala de animación: ${dato['escalaAnimacion']}.\n'
          'TalkBack detectado: ${dato['talkback'] == true ? 'sí' : 'no'}.\n'
          'Contraste alto: ${dato['contrasteAlto'] == true ? 'sí' : 'no'}.\n'
          'Ajuste de negrita (si Android lo informa): ${dato['negrita'] ?? 'no disponible'}.\n'
          'Puedo escribir ajustes del sistema: ${dato['puedeEscribir'] == true ? 'sí' : 'no'}.\n'
          'Servicios activos:\n${servicios.isEmpty ? 'ninguno listado' : servicios}';
      return ResultadoHerramienta(
        voz: 'El texto está a escala ${dato['escalaTexto']}. TalkBack ${dato['talkback'] == true ? 'parece activo' : 'no aparece entre los servicios'}.',
        tarjeta: Tarjeta(
          tipo: 'accesibilidad',
          titulo: 'Accesibilidad',
          datos: {'texto': texto},
          acciones: [
            AccionTarjeta.abrirAjuste('Abrir accesibilidad', 'accesibilidad'),
            AccionTarjeta.pantalla('Rutinas', 'rutinas'),
          ],
        ),
      );
    } on NativoException catch (e) {
      return _fallo3('Accesibilidad', e.mensaje);
    }
  }
}

class _EscalaTexto extends Herramienta {
  _EscalaTexto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'escala_texto';
  @override
  String get descripcion => 'Cambia la escala de texto del sistema entre 0,85 y 1,30 si hay permiso de escribir ajustes.';
  @override
  List<Parametro> get parametros => const [Parametro('escala', 'number', 'Entre 0.85 y 1.30', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final pedida = args.numero('escala');
    if (pedida == null) return _fallo3('Texto', 'Dígame una escala, por ejemplo 1.15.');
    final escala = limitarEscalaTexto(pedida);
    final ok = await ctx.confirmar('Tamaño del texto', 'Cambiaré la escala del sistema a $escala. Afecta a las demás aplicaciones.');
    if (!ok) return ResultadoHerramienta(voz: 'No cambié el tamaño del texto.', tarjeta: Tarjeta.texto('Texto', 'Sin cambios.'));
    try {
      final aplicada = await s.nativo.fijarEscalaTexto(escala);
      return ResultadoHerramienta(
        voz: 'Dejé la escala de texto en $aplicada.',
        tarjeta: Tarjeta(tipo: 'accesibilidad', titulo: 'Texto', datos: {'texto': 'Escala aplicada: $aplicada'}),
      );
    } on NativoException catch (e) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(titulo: 'Texto', explicacion: e.mensaje, ajuste: 'escribir_ajustes'),
        e.mensaje,
      );
    }
  }
}

class _LeerPantalla extends Herramienta {
  _LeerPantalla(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'leer_pantalla';
  @override
  String get descripcion => 'Lee el texto visible de la ventana actual. No lo guarda. Requiere el servicio de accesibilidad.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar(
      'Leer la pantalla',
      'Leeré el texto visible ahora mismo. No lo guardo ni lo publico.',
    );
    if (!ok) return ResultadoHerramienta(voz: 'No leí la pantalla.', tarjeta: Tarjeta.texto('Pantalla', 'Sin lectura.'));
    try {
      final dato = await s.nativo.leerVentana();
      final textos = [for (final t in (dato['textos'] as List? ?? const [])) t.toString()];
      if (textos.isEmpty) {
        return ResultadoHerramienta(
          voz: 'La ventana no tenía texto visible.',
          tarjeta: Tarjeta.texto('Pantalla', 'No había texto en ${dato['paquete'] ?? 'la ventana'}.'),
        );
      }
      final muestra = textos.take(3).join('. ');
      return ResultadoHerramienta(
        voz: 'Veo ${textos.length} textos. Los primeros: $muestra',
        tarjeta: Tarjeta(
          tipo: 'pantalla',
          titulo: 'Texto visible',
          datos: {'texto': 'Paquete: ${dato['paquete']}\n\n${textos.join('\n')}\n\nNo se guardó.'},
        ),
      );
    } on NativoException catch (e) {
      return ResultadoHerramienta.fallo(
        Tarjeta.permiso(
          titulo: 'Pantalla',
          explicacion: e.mensaje,
          ajuste: 'accesibilidad',
          restringido: true,
        ),
        e.mensaje,
      );
    }
  }
}

class _Sensores extends Herramienta {
  _Sensores(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'sensores';
  @override
  String get descripcion => 'Lista los sensores que Android expone. No inventa lecturas.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final lista = await s.nativo.sensores();
      if (lista.isEmpty) {
        return ResultadoHerramienta(voz: 'Android no listó sensores.', tarjeta: Tarjeta.texto('Sensores', 'Ninguno.'));
      }
      return ResultadoHerramienta(
        voz: 'El teléfono expone ${lista.length} sensores. No leí sus valores.',
        tarjeta: Tarjeta(tipo: 'sensores', titulo: 'Sensores', datos: {'texto': lista.join('\n')}),
      );
    } on NativoException catch (e) {
      return _fallo3('Sensores', e.mensaje);
    }
  }
}

class _CrearRutina extends Herramienta {
  _CrearRutina(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_rutina';
  @override
  String get descripcion =>
      'Guarda una rutina local. Pasos permitidos: abrir_ajuste, abrir_app, global, linterna, volumen, no_molestar. No publica ni envía mensajes.';
  @override
  List<Parametro> get parametros => const [
        Parametro('nombre', 'string', 'Nombre', requerido: true),
        Parametro('pasos', 'array', 'Lista de pasos con accion', requerido: true),
        Parametro('umbral_bateria', 'integer', 'Si la batería baja de este porcentaje al abrir Aura, se avisa. No se ejecuta sola.'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = args.texto('nombre');
    final crudos = args['pasos'];
    if (nombre == null || crudos is! List) return _fallo3('Rutina', 'Faltan el nombre o los pasos.');
    try {
      final pasos = interpretarPasos(crudos);
      final umbral = args.entero('umbral_bateria');
      if (umbral != null && (umbral < 1 || umbral > 100)) {
        return _fallo3('Rutina', 'El umbral de batería tiene que estar entre 1 y 100.');
      }
      final resumen = pasos.map(describirPaso).join('\n');
      final ok = await ctx.confirmar('Guardar rutina', '$nombre\n$resumen');
      if (!ok) return ResultadoHerramienta(voz: 'No guardé la rutina.', tarjeta: Tarjeta.texto('Rutina', 'Sin cambios.'));
      await s.db.crearRutina(nombre, pasosAJson(pasos), umbral);
      return ResultadoHerramienta(
        voz: 'Rutina $nombre guardada. No se ejecuta sola.',
        tarjeta: Tarjeta(tipo: 'rutina', titulo: nombre, datos: {'texto': resumen}),
      );
    } on RutinaInvalida catch (e) {
      return _fallo3('Rutina', e.mensaje);
    }
  }
}

class _ListarRutinas extends Herramienta {
  _ListarRutinas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_rutinas';
  @override
  String get descripcion => 'Lista las rutinas guardadas en el teléfono.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final lista = await s.db.listarRutinas();
    if (lista.isEmpty) {
      return ResultadoHerramienta(
        voz: 'No hay rutinas. Puede crear Noche o Ahorro desde la pantalla de rutinas.',
        tarjeta: Tarjeta(
          tipo: 'rutina',
          titulo: 'Rutinas',
          datos: {'texto': 'No hay rutinas.'},
          acciones: [AccionTarjeta.pantalla('Abrir rutinas', 'rutinas')],
        ),
      );
    }
    final texto = lista.map((r) {
      final umbral = r.umbralBateria == null ? '' : ' · avisa bajo ${r.umbralBateria} %';
      return '${r.nombre}$umbral';
    }).join('\n');
    return ResultadoHerramienta(
      voz: 'Tiene ${lista.length} rutinas.',
      tarjeta: Tarjeta(
        tipo: 'rutina',
        titulo: 'Rutinas',
        datos: {'texto': texto},
        acciones: [
          for (final r in lista.take(4))
            AccionTarjeta.herramienta('Ejecutar ${r.nombre}', 'ejecutar_rutina', {'nombre': r.nombre}),
          AccionTarjeta.pantalla('Abrir rutinas', 'rutinas'),
        ],
      ),
    );
  }
}

class _EjecutarRutina extends Herramienta {
  _EjecutarRutina(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'ejecutar_rutina';
  @override
  String get descripcion => 'Ejecuta una rutina guardada, después de confirmación. Se detiene en el primer paso que falle.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre de la rutina', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = normalizar(args.texto('nombre') ?? '');
    final lista = await s.db.listarRutinas();
    final coinciden = lista.where((r) => normalizar(r.nombre).contains(nombre)).toList();
    if (coinciden.length != 1) return _fallo3('Rutina', 'Dígame una sola rutina que exista.');
    final rutina = coinciden.first;
    List<PasoRutina> pasos;
    try {
      pasos = pasosDesdeJson(rutina.pasos);
    } on RutinaInvalida catch (e) {
      return _fallo3('Rutina', e.mensaje);
    }
    final resumen = pasos.map(describirPaso).join('\n');
    final ok = await ctx.confirmar('Ejecutar ${rutina.nombre}', resumen);
    if (!ok) return ResultadoHerramienta(voz: 'No ejecuté la rutina.', tarjeta: Tarjeta.texto('Rutina', 'Cancelada.'));
    final hechos = <String>[];
    for (final paso in pasos) {
      try {
        hechos.add(await _ejecutarPaso(s, paso));
      } on NativoException catch (e) {
        return ResultadoHerramienta(
          voz: 'Me detuve en «${describirPaso(paso)}»: ${e.mensaje}',
          tarjeta: Tarjeta(
            tipo: 'rutina',
            titulo: rutina.nombre,
            datos: {'texto': 'Hecho:\n${hechos.join('\n')}\n\nDetenida: ${describirPaso(paso)}\n${e.mensaje}'},
          ),
          exito: false,
        );
      }
    }
    return ResultadoHerramienta(
      voz: 'Terminé la rutina ${rutina.nombre}.',
      tarjeta: Tarjeta(tipo: 'rutina', titulo: rutina.nombre, datos: {'texto': hechos.join('\n')}),
    );
  }
}

Future<String> _ejecutarPaso(ServiciosAura s, PasoRutina paso) async {
  switch (paso.accion) {
    case 'abrir_ajuste':
      final abierto = await s.nativo.abrirAjuste(paso.datos['ajuste'] ?? '');
      return 'Ajuste abierto: $abierto';
    case 'abrir_app':
      final buscado = normalizar(paso.datos['nombre'] ?? '');
      final apps = await s.nativo.listarApps();
      final coinciden = apps.where((a) => normalizar('${a['nombre']}').contains(buscado)).toList();
      if (coinciden.length != 1) {
        throw NativoException('SIN_APP', 'No hay una sola app que coincida con «${paso.datos['nombre']}».');
      }
      final abierta = await s.nativo.abrirApp('${coinciden.first['paquete']}');
      if (!abierta) {
        throw NativoException('SIN_APP', 'Android no abrió ${coinciden.first['nombre']}.');
      }
      return 'Abrí ${coinciden.first['nombre']}.';
    case 'global':
      final via = await s.nativo.accionGlobal(paso.datos['cual'] ?? '');
      return 'Acción ${paso.datos['cual']} por $via.';
    case 'linterna':
      final on = paso.datos['encender'] != 'false';
      await s.nativo.linterna(on);
      return on ? 'Linterna encendida.' : 'Linterna apagada.';
    case 'volumen':
      final flujo = paso.datos['flujo'] ?? 'media';
      final porcentaje = int.parse(paso.datos['porcentaje']!);
      await s.nativo.fijarVolumen(flujo, porcentaje);
      return 'Volumen $flujo al $porcentaje %.';
    case 'no_molestar':
      final activar = paso.datos['activar'] != 'false';
      await s.nativo.noMolestar(activar);
      return activar ? 'No molestar activado.' : 'No molestar quitado.';
    default:
      throw NativoException('PASO', 'Paso no ejecutable.');
  }
}

class _BorrarRutina extends Herramienta {
  _BorrarRutina(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrar_rutina';
  @override
  String get descripcion => 'Borra una rutina guardada, con confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = normalizar(args.texto('nombre') ?? '');
    final lista = await s.db.listarRutinas();
    final coinciden = lista.where((r) => normalizar(r.nombre).contains(nombre)).toList();
    if (coinciden.length != 1) return _fallo3('Rutina', 'Dígame una sola rutina que exista.');
    final ok = await ctx.confirmar('Borrar rutina', 'Se borrará «${coinciden.first.nombre}».');
    if (!ok) return ResultadoHerramienta(voz: 'No borré la rutina.', tarjeta: Tarjeta.texto('Rutina', 'Sin cambios.'));
    await s.db.borrarRutina(coinciden.first.id);
    return ResultadoHerramienta(
      voz: 'Borré ${coinciden.first.nombre}.',
      tarjeta: Tarjeta.texto('Rutina', 'Borrada: ${coinciden.first.nombre}'),
    );
  }
}

class _Publicar extends Herramienta {
  @override
  String get nombre => 'publicar';
  @override
  String get descripcion => 'Aura no publica en redes. Si el usuario insiste, se lo dice y ofrece la hoja de compartir, que él confirma.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Texto que quería publicar')];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = args.texto('texto') ?? '';
    return ResultadoHerramienta(
      voz: 'No publico en redes. No hay conexión con ninguna. Si quiere, abra la hoja de compartir y elija usted.',
      tarjeta: Tarjeta(
        tipo: 'texto',
        titulo: 'Redes',
        datos: {'texto': 'Aura no publica en Instagram, X, Facebook ni TikTok. Nada se envió.'},
        acciones: texto.isEmpty
            ? const []
            : [AccionTarjeta.herramienta('Abrir hoja de compartir', 'compartir', {'texto': texto})],
      ),
      exito: false,
    );
  }
}
