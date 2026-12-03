import 'package:share_plus/share_plus.dart';

import '../core/db/base_datos.dart';
import '../features/cards/tarjeta.dart';
import '../features/fase5/logica_fase5.dart';
import 'herramienta.dart';
import 'herramientas.dart';

List<Herramienta> crearHerramientasFase5(ServiciosAura s) => [
      _CrearCliente(s),
      _ListarClientes(s),
      _BorrarCliente(s),
      _CrearTrabajo(s),
      _ListarTrabajos(s),
      _CobrarTrabajo(s),
      _BorrarTrabajo(s),
      _IniciarSesion(s),
      _CerrarSesion(s),
      _ResumenTrabajo(s),
      _CrearBorradorTexto(s),
      _ListarBorradoresTexto(s),
      _MedirTexto(s),
      _BorrarBorradorTexto(s),
      _CrearTarjetaEstudio(s),
      _Repasar(s),
      _ResponderTarjeta(s),
      _BorrarTarjetaEstudio(s),
      _GuardarEnlace(s),
      _ListarEnlaces(s),
      _AbrirEnlace(s),
      _BorrarEnlace(s),
      _Exportar(s),
    ];

ResultadoHerramienta _fallo5(String titulo, String detalle) =>
    ResultadoHerramienta.fallo(Tarjeta.error(titulo, detalle), detalle);

class _CrearCliente extends Herramienta {
  _CrearCliente(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_cliente';
  @override
  String get descripcion => 'Guarda un cliente en el teléfono. No lo envía a ninguna plataforma.';
  @override
  List<Parametro> get parametros => const [
        Parametro('nombre', 'string', 'Nombre', requerido: true),
        Parametro('contacto', 'string', 'Teléfono o correo, tal como lo dice el usuario'),
        Parametro('nota', 'string', 'Nota corta'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = args.texto('nombre');
    if (nombre == null || nombre.length < 2) return _fallo5('Cliente', 'Dígame el nombre del cliente.');
    await s.db.crearCliente(nombre, contacto: args.texto('contacto'), nota: args.texto('nota'));
    return ResultadoHerramienta(
      voz: 'Guardé al cliente $nombre en este teléfono.',
      tarjeta: Tarjeta.texto('Cliente', '«$nombre» quedó en la base local. No lo subí a ninguna plataforma.'),
    );
  }
}

class _ListarClientes extends Herramienta {
  _ListarClientes(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_clientes';
  @override
  String get descripcion => 'Lista los clientes guardados en el teléfono.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final lista = await s.db.listarClientes();
    if (lista.isEmpty) {
      return ResultadoHerramienta(
        voz: 'No hay clientes.',
        tarjeta: Tarjeta.texto('Clientes', 'No hay clientes. Diga «nuevo cliente» y el nombre.'),
      );
    }
    final texto = lista.map((c) => '${c.nombre}${c.contacto == null ? '' : ' · ${c.contacto}'}').join('\n');
    return ResultadoHerramienta(
      voz: 'Tiene ${lista.length} clientes.',
      tarjeta: Tarjeta(tipo: 'clientes', titulo: 'Clientes', datos: {'texto': texto}, acciones: [
        AccionTarjeta.pantalla('Abrir trabajo', 'trabajo'),
      ]),
    );
  }
}

class _BorrarCliente extends Herramienta {
  _BorrarCliente(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrar_cliente';
  @override
  String get descripcion => 'Borra un cliente si no tiene trabajos. Pide confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final cliente = await _unCliente(s, args.texto('nombre') ?? '');
    if (cliente is String) return _fallo5('Cliente', cliente);
    final fila = cliente as Cliente;
    final trabajos = await s.db.trabajosDeCliente(fila.id);
    if (trabajos > 0) {
      return _fallo5('Cliente', '«${fila.nombre}» tiene $trabajos trabajos. Bórrelos antes. No borro el historial de montos a la vez.');
    }
    final ok = await ctx.confirmar('Borrar cliente', 'Se borrará «${fila.nombre}» de este teléfono.');
    if (!ok) return _fallo5('Cliente', 'Cancelado.');
    await s.db.borrarCliente(fila.id);
    return ResultadoHerramienta(voz: 'Borré a ${fila.nombre}.', tarjeta: Tarjeta.texto('Cliente', '«${fila.nombre}» ya no está.'));
  }
}

class _CrearTrabajo extends Herramienta {
  _CrearTrabajo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_trabajo';
  @override
  String get descripcion => 'Anota un trabajo para un cliente ya guardado, con el monto que diga el usuario. No emite factura ni cobra.';
  @override
  List<Parametro> get parametros => const [
        Parametro('pedido', 'string', 'Por ejemplo: logo para María por 50 dólares', requerido: true),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final pedido = interpretarPedidoTrabajo(args.texto('pedido') ?? '');
    if (pedido.titulo.length < 2) return _fallo5('Trabajo', 'Dígame el trabajo. Por ejemplo: «nuevo trabajo logo para María por 50 dólares».');
    if (pedido.cliente == null) return _fallo5('Trabajo', 'Falta el cliente. Use «para» y un cliente que ya exista.');
    final cliente = await _unCliente(s, pedido.cliente!);
    if (cliente is String) return _fallo5('Trabajo', cliente);
    final fila = cliente as Cliente;
    await s.db.crearTrabajo(fila.id, pedido.titulo, monto: pedido.monto, moneda: pedido.moneda);
    final precio = pedido.monto == null ? 'sin monto' : '${pedido.monto} ${pedido.moneda}';
    return ResultadoHerramienta(
      voz: 'Anoté ${pedido.titulo} para ${fila.nombre}, $precio.',
      tarjeta: Tarjeta.texto('Trabajo', '«${pedido.titulo}» quedó como presupuesto para ${fila.nombre}. $precio. No cobré nada y no emití factura fiscal.'),
    );
  }
}

class _ListarTrabajos extends Herramienta {
  _ListarTrabajos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_trabajos';
  @override
  String get descripcion => 'Lista los trabajos guardados, con estado y monto anotado.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = await _textoTrabajos(s);
    return ResultadoHerramienta(
      voz: texto == null ? 'No hay trabajos.' : 'Estos son los trabajos anotados.',
      tarjeta: Tarjeta(
        tipo: 'trabajos',
        titulo: 'Trabajos',
        datos: {'texto': texto ?? 'No hay trabajos. Diga «nuevo trabajo» y el título, para quién y el monto.'},
        acciones: [AccionTarjeta.pantalla('Abrir trabajo', 'trabajo')],
      ),
    );
  }
}

class _CobrarTrabajo extends Herramienta {
  _CobrarTrabajo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'cobrar_trabajo';
  @override
  String get descripcion => 'Marca un trabajo como cobrado. No mueve dinero ni genera una factura fiscal.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Título del trabajo', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final trabajo = await _unTrabajo(s, args.texto('titulo') ?? '');
    if (trabajo is String) return _fallo5('Cobro', trabajo);
    final fila = trabajo as Trabajo;
    if (fila.estado == 'cobrado') return _fallo5('Cobro', '«${fila.titulo}» ya está marcado como cobrado.');
    final ok = await ctx.confirmar(
      'Marcar cobrado',
      'Marcaré «${fila.titulo}» como cobrado. Aura no mueve dinero ni emite factura fiscal.',
    );
    if (!ok) return _fallo5('Cobro', 'Cancelado.');
    await s.db.marcarCobrado(fila.id);
    return ResultadoHerramienta(
      voz: 'Marqué ${fila.titulo} como cobrado. No moví dinero.',
      tarjeta: Tarjeta.texto('Cobro', '«${fila.titulo}» figura como cobrado en este teléfono. No hubo un pago real desde Aura.'),
    );
  }
}

class _BorrarTrabajo extends Herramienta {
  _BorrarTrabajo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrar_trabajo';
  @override
  String get descripcion => 'Borra un trabajo y sus marcas de tiempo, con confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Título', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final trabajo = await _unTrabajo(s, args.texto('titulo') ?? '');
    if (trabajo is String) return _fallo5('Trabajo', trabajo);
    final fila = trabajo as Trabajo;
    final ok = await ctx.confirmar('Borrar trabajo', 'Se borrará «${fila.titulo}» y sus marcas de tiempo.');
    if (!ok) return _fallo5('Trabajo', 'Cancelado.');
    await s.db.borrarTrabajo(fila.id);
    return ResultadoHerramienta(voz: 'Borré ${fila.titulo}.', tarjeta: Tarjeta.texto('Trabajo', '«${fila.titulo}» ya no está.'));
  }
}

class _IniciarSesion extends Herramienta {
  _IniciarSesion(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'iniciar_horas';
  @override
  String get descripcion => 'Guarda la hora de inicio de un trabajo. No hay un temporizador en segundo plano.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Trabajo', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final trabajo = await _unTrabajo(s, args.texto('titulo') ?? '');
    if (trabajo is String) return _fallo5('Horas', trabajo);
    final fila = trabajo as Trabajo;
    final abierta = await s.db.sesionAbierta(fila.id);
    if (abierta != null) {
      return _fallo5('Horas', '«${fila.titulo}» ya tiene una sesión abierta desde ${abierta.inicio.hour}:${abierta.inicio.minute.toString().padLeft(2, '0')}.');
    }
    await s.db.iniciarSesion(fila.id);
    return ResultadoHerramienta(
      voz: 'Anoté el inicio de ${fila.titulo}.',
      tarjeta: Tarjeta.texto('Horas', 'Inicio guardado para «${fila.titulo}». El tiempo será la diferencia hasta que usted lo cierre. Si cierra Aura, la marca sigue en el teléfono.'),
    );
  }
}

class _CerrarSesion extends Herramienta {
  _CerrarSesion(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'cerrar_horas';
  @override
  String get descripcion => 'Cierra la sesión abierta y guarda los minutos reales entre las dos marcas.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Trabajo', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final trabajo = await _unTrabajo(s, args.texto('titulo') ?? '');
    if (trabajo is String) return _fallo5('Horas', trabajo);
    final fila = trabajo as Trabajo;
    final abierta = await s.db.sesionAbierta(fila.id);
    if (abierta == null) return _fallo5('Horas', '«${fila.titulo}» no tiene una sesión abierta.');
    final fin = DateTime.now();
    final minutos = minutosEntre(abierta.inicio, fin);
    if (minutos == null) return _fallo5('Horas', 'La hora de fin es anterior al inicio. No guardé la sesión.');
    final aviso = minutos >= 24 * 60
        ? ' Pasaron ${describirMinutos(minutos)}. No hubo un reloj en segundo plano: es la diferencia entre las dos marcas.'
        : '';
    final ok = await ctx.confirmar('Cerrar horas', 'Guardaré ${describirMinutos(minutos)} en «${fila.titulo}».$aviso');
    if (!ok) return _fallo5('Horas', 'Cancelado. La sesión sigue abierta.');
    await s.db.cerrarSesion(abierta.id, fin);
    return ResultadoHerramienta(
      voz: 'Guardé ${describirMinutos(minutos)} en ${fila.titulo}.',
      tarjeta: Tarjeta.texto('Horas', '«${fila.titulo}»: ${describirMinutos(minutos)}.$aviso'),
    );
  }
}

class _ResumenTrabajo extends Herramienta {
  _ResumenTrabajo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'resumen_trabajo';
  @override
  String get descripcion => 'Suma los montos anotados por moneda y las horas cerradas. No convierte divisas ni inventa lo cobrado.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final trabajos = await s.db.listarTrabajos();
    final clientes = await s.db.listarClientes();
    if (trabajos.isEmpty) {
      return ResultadoHerramienta(voz: 'No hay trabajos para resumir.', tarjeta: Tarjeta.texto('Trabajo', 'No hay trabajos anotados.'));
    }
    final lineas = [
      for (final t in trabajos)
        if (t.monto != null) LineaCobro(moneda: t.moneda, monto: t.monto!, cobrado: t.estado == 'cobrado'),
    ];
    final resumen = resumirCobros(lineas);
    final dinero = resumen.isEmpty
        ? 'No hay montos anotados.'
        : resumen.map((r) => '${r.moneda}: cobrado ${r.cobrado}, pendiente ${r.pendiente}.').join('\n');
    final horas = StringBuffer();
    for (final t in trabajos) {
      final sesiones = await s.db.sesionesDe(t.id);
      final cerradas = sesiones.where((x) => x.fin != null);
      final minutos = cerradas.fold<int>(0, (s, x) => s + (minutosEntre(x.inicio, x.fin!) ?? 0));
      final abierta = sesiones.any((x) => x.fin == null);
      final cliente = clientes.where((c) => c.id == t.clienteId).map((c) => c.nombre).firstOrNull ?? 'sin cliente';
      horas.writeln('${t.titulo} ($cliente): ${describirMinutos(minutos)} cerrados${abierta ? ', con una sesión abierta' : ''}.');
    }
    final texto = '$dinero\nNo convertí monedas ni comprobé pagos en un banco.\n$horas\n$avisoNoPublica';
    return ResultadoHerramienta(
      voz: 'Resumí los montos anotados, sin convertir monedas.',
      tarjeta: Tarjeta(tipo: 'trabajo', titulo: 'Resumen de trabajo', datos: {'texto': texto}),
    );
  }
}

class _CrearBorradorTexto extends Herramienta {
  _CrearBorradorTexto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrador_texto';
  @override
  String get descripcion => 'Guarda un texto propio en el teléfono. No lo publica.';
  @override
  List<Parametro> get parametros => const [
        Parametro('titulo', 'string', 'Título', requerido: true),
        Parametro('cuerpo', 'string', 'Texto'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = args.texto('titulo');
    if (titulo == null) return _fallo5('Borrador', 'Falta el título.');
    final cuerpo = args.texto('cuerpo') ?? '';
    await s.db.crearBorradorTexto(titulo, cuerpo);
    final palabras = contarPalabras(cuerpo);
    return ResultadoHerramienta(
      voz: 'Guardé el borrador $titulo. No lo publiqué.',
      tarjeta: Tarjeta.texto(
        'Borrador',
        '«$titulo» quedó en el teléfono. $palabras palabras, unos ${minutosLectura(palabras)} min a 200 por minuto. $avisoNoPublica',
      ),
    );
  }
}

class _ListarBorradoresTexto extends Herramienta {
  _ListarBorradoresTexto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_borradores_texto';
  @override
  String get descripcion => 'Lista los borradores de texto guardados.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final lista = await s.db.listarBorradoresTexto();
    if (lista.isEmpty) {
      return ResultadoHerramienta(voz: 'No hay borradores de texto.', tarjeta: Tarjeta.texto('Borradores', 'No hay textos. Diga «nuevo borrador» y el título.'));
    }
    final texto = lista.map((b) => '${b.titulo}: ${contarPalabras(b.cuerpo)} palabras').join('\n');
    return ResultadoHerramienta(
      voz: 'Tiene ${lista.length} borradores.',
      tarjeta: Tarjeta(tipo: 'borradores', titulo: 'Borradores', datos: {'texto': texto}, acciones: [
        AccionTarjeta.pantalla('Abrir borradores', 'borradores'),
      ]),
    );
  }
}

class _MedirTexto extends Herramienta {
  _MedirTexto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'medir_texto';
  @override
  String get descripcion => 'Cuenta palabras de un texto o del borrador nombrado. El tiempo de lectura es un cálculo a 200 palabras por minuto.';
  @override
  List<Parametro> get parametros => const [
        Parametro('titulo', 'string', 'Título del borrador, si no se pasa el texto'),
        Parametro('texto', 'string', 'Texto a medir'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    var texto = args.texto('texto');
    if (texto == null) {
      final titulo = (args.texto('titulo') ?? '').toLowerCase();
      final lista = await s.db.listarBorradoresTexto();
      final coinciden = lista.where((b) => b.titulo.toLowerCase().contains(titulo)).toList();
      if (titulo.isEmpty || coinciden.isEmpty) return _fallo5('Texto', 'No hay texto que medir.');
      if (coinciden.length > 1) return _fallo5('Texto', 'Hay varios borradores parecidos.');
      texto = coinciden.first.cuerpo;
    }
    final palabras = contarPalabras(texto);
    final minutos = minutosLectura(palabras);
    return ResultadoHerramienta(
      voz: '$palabras palabras, unos $minutos minutos a 200 por minuto.',
      tarjeta: Tarjeta.texto('Texto', '$palabras palabras.\nUnos $minutos minutos si se leen 200 por minuto. No medí su velocidad.'),
    );
  }
}

class _BorrarBorradorTexto extends Herramienta {
  _BorrarBorradorTexto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrar_borrador_texto';
  @override
  String get descripcion => 'Borra un borrador de texto, con confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Título', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = (args.texto('titulo') ?? '').toLowerCase();
    final lista = await s.db.listarBorradoresTexto();
    final coinciden = lista.where((b) => b.titulo.toLowerCase().contains(titulo)).toList();
    if (titulo.isEmpty || coinciden.isEmpty) return _fallo5('Borrador', 'No encontré ese borrador.');
    if (coinciden.length > 1) return _fallo5('Borrador', 'Hay varios borradores parecidos.');
    final ok = await ctx.confirmar('Borrar borrador', 'Se borrará «${coinciden.first.titulo}».');
    if (!ok) return _fallo5('Borrador', 'Cancelado.');
    await s.db.borrarBorradorTexto(coinciden.first.id);
    return ResultadoHerramienta(voz: 'Borré el borrador.', tarjeta: Tarjeta.texto('Borrador', '«${coinciden.first.titulo}» ya no está.'));
  }
}

class _CrearTarjetaEstudio extends Herramienta {
  _CrearTarjetaEstudio(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_tarjeta';
  @override
  String get descripcion => 'Crea una tarjeta de estudio con la pregunta y la respuesta que diga el usuario. No descarga cursos.';
  @override
  List<Parametro> get parametros => const [
        Parametro('frente', 'string', 'Pregunta', requerido: true),
        Parametro('reverso', 'string', 'Respuesta', requerido: true),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final frente = args.texto('frente');
    final reverso = args.texto('reverso');
    if (frente == null || reverso == null) return _fallo5('Estudio', 'Hace falta la pregunta y la respuesta.');
    await s.db.crearTarjetaEstudio(frente, reverso);
    return ResultadoHerramienta(
      voz: 'Guardé la tarjeta.',
      tarjeta: Tarjeta.texto('Estudio', 'Pregunta: $frente\nLa respuesta queda guardada para el repaso. No la busqué en internet.'),
    );
  }
}

class _Repasar extends Herramienta {
  _Repasar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'repasar';
  @override
  String get descripcion => 'Muestra la siguiente tarjeta que ya toca repasar. La respuesta no se dice hasta que usted responda.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ahora = DateTime.now();
    final tarjeta = await s.db.siguienteTarjeta(ahora);
    if (tarjeta == null) {
      final todas = await s.db.listarTarjetasEstudio();
      if (todas.isEmpty) return ResultadoHerramienta(voz: 'No hay tarjetas.', tarjeta: Tarjeta.texto('Estudio', 'No hay tarjetas. Diga «nueva tarjeta» con la pregunta y la respuesta.'));
      final proxima = todas.first.proxima;
      return ResultadoHerramienta(
        voz: 'Hoy no toca ninguna tarjeta.',
        tarjeta: Tarjeta.texto('Estudio', 'La siguiente es el ${proxima.year}-${proxima.month.toString().padLeft(2, '0')}-${proxima.day.toString().padLeft(2, '0')}.'),
      );
    }
    await s.db.marcarTarjetaEnCurso(tarjeta.id);
    return ResultadoHerramienta(
      voz: 'La pregunta es: ${tarjeta.frente}. Diga si la sabía.',
      tarjeta: Tarjeta(
        tipo: 'estudio',
        titulo: 'Repaso',
        datos: {'texto': tarjeta.frente},
        acciones: [
          AccionTarjeta.herramienta('La sabía', 'responder_tarjeta', {'id': tarjeta.id, 'sabia': true}),
          AccionTarjeta.herramienta('No la sabía', 'responder_tarjeta', {'id': tarjeta.id, 'sabia': false}),
        ],
      ),
    );
  }
}

class _ResponderTarjeta extends Herramienta {
  _ResponderTarjeta(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'responder_tarjeta';
  @override
  String get descripcion => 'Registra si el usuario sabía la tarjeta en curso y calcula el próximo repaso con SM-2.';
  @override
  List<Parametro> get parametros => const [
        Parametro('sabia', 'boolean', 'true si la sabía', requerido: true),
        Parametro('id', 'integer', 'Identificador, si viene de un botón'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final sabia = args.booleano('sabia');
    if (sabia == null) return _fallo5('Estudio', 'Diga «la sabía» o «no la sabía».');
    final id = args.entero('id');
    final tarjeta = id == null ? await s.db.tarjetaEnCurso() : (await s.db.listarTarjetasEstudio()).where((t) => t.id == id).firstOrNull;
    if (tarjeta == null) return _fallo5('Estudio', 'No hay una tarjeta en repaso. Diga «repasar».');
    final estado = aplicarRepaso(
      sabia: sabia,
      facilidad: tarjeta.facilidad,
      intervaloDias: tarjeta.intervaloDias,
      repeticiones: tarjeta.repeticiones,
      ahora: DateTime.now(),
    );
    await s.db.guardarRepaso(
      tarjeta.id,
      facilidad: estado.facilidad,
      intervalo: estado.intervaloDias,
      repeticiones: estado.repeticiones,
      proxima: estado.proxima,
    );
    final voz = sabia ? 'La respuesta era: ${tarjeta.reverso}.' : 'La respuesta era: ${tarjeta.reverso}. Volverá mañana.';
    return ResultadoHerramienta(
      voz: voz,
      tarjeta: Tarjeta.texto(
        'Estudio',
        'Respuesta: ${tarjeta.reverso}\nPróximo repaso: ${estado.proxima.year}-${estado.proxima.month.toString().padLeft(2, '0')}-${estado.proxima.day.toString().padLeft(2, '0')} (${estado.intervaloDias} días).\n«La sabía» cuenta como 5 y «no la sabía» como 1 en el algoritmo SM-2.',
      ),
    );
  }
}

class _BorrarTarjetaEstudio extends Herramienta {
  _BorrarTarjetaEstudio(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrar_tarjeta';
  @override
  String get descripcion => 'Borra una tarjeta de estudio, con confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('frente', 'string', 'Pregunta', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final frente = (args.texto('frente') ?? '').toLowerCase();
    final lista = await s.db.listarTarjetasEstudio();
    final coinciden = lista.where((t) => t.frente.toLowerCase().contains(frente)).toList();
    if (frente.isEmpty || coinciden.isEmpty) return _fallo5('Estudio', 'No encontré esa tarjeta.');
    if (coinciden.length > 1) return _fallo5('Estudio', 'Hay varias tarjetas parecidas.');
    final ok = await ctx.confirmar('Borrar tarjeta', 'Se borrará la pregunta «${coinciden.first.frente}».');
    if (!ok) return _fallo5('Estudio', 'Cancelado.');
    await s.db.borrarTarjetaEstudio(coinciden.first.id);
    return ResultadoHerramienta(voz: 'Borré la tarjeta.', tarjeta: Tarjeta.texto('Estudio', 'La tarjeta ya no está.'));
  }
}

class _GuardarEnlace extends Herramienta {
  _GuardarEnlace(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'guardar_enlace';
  @override
  String get descripcion => 'Guarda un enlace http o https para abrirlo después. No lee la página ni inicia sesión.';
  @override
  List<Parametro> get parametros => const [
        Parametro('nombre', 'string', 'Nombre', requerido: true),
        Parametro('url', 'string', 'Dirección http o https', requerido: true),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = args.texto('nombre');
    final url = enlaceHttp(args.texto('url') ?? '');
    if (nombre == null || url == null) return _fallo5('Enlace', 'Hace falta un nombre y una dirección http o https. Otros esquemas no se guardan.');
    await s.db.guardarEnlace(nombre, url.toString());
    return ResultadoHerramienta(
      voz: 'Guardé el enlace $nombre. No abrí la página.',
      tarjeta: Tarjeta.texto('Enlace', '«$nombre» apunta a ${url.scheme}://${url.host}. No leí la página ni guardé una sesión.'),
    );
  }
}

class _ListarEnlaces extends Herramienta {
  _ListarEnlaces(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_enlaces';
  @override
  String get descripcion => 'Lista los enlaces guardados.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final lista = await s.db.listarEnlaces();
    if (lista.isEmpty) return ResultadoHerramienta(voz: 'No hay enlaces.', tarjeta: Tarjeta.texto('Enlaces', 'No hay enlaces guardados.'));
    final texto = lista.map((e) => '${e.nombre}: ${e.url}').join('\n');
    return ResultadoHerramienta(
      voz: 'Tiene ${lista.length} enlaces.',
      tarjeta: Tarjeta(tipo: 'enlaces', titulo: 'Enlaces', datos: {'texto': texto}),
    );
  }
}

class _AbrirEnlace extends Herramienta {
  _AbrirEnlace(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'abrir_enlace';
  @override
  String get descripcion => 'Abre un enlace guardado en el navegador, con confirmación. No publica nada.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = (args.texto('nombre') ?? '').toLowerCase();
    final lista = await s.db.listarEnlaces();
    final coinciden = lista.where((e) => e.nombre.toLowerCase().contains(nombre)).toList();
    if (nombre.isEmpty || coinciden.isEmpty) return _fallo5('Enlace', 'No encontré ese enlace.');
    if (coinciden.length > 1) return _fallo5('Enlace', 'Hay varios enlaces parecidos.');
    final uri = enlaceHttp(coinciden.first.url);
    if (uri == null) return _fallo5('Enlace', 'La dirección guardada ya no es http o https. No la abrí.');
    final ok = await ctx.confirmar('Abrir enlace', 'Abriré ${uri.scheme}://${uri.host} en otra aplicación. Aura no publica nada.');
    if (!ok) return _fallo5('Enlace', 'Cancelado.');
    return ResultadoHerramienta(
      voz: 'Puede abrir el enlace.',
      tarjeta: Tarjeta(
        tipo: 'enlace',
        titulo: coinciden.first.nombre,
        datos: {'texto': 'Toque para abrir ${uri.toString()} fuera de Aura.'},
        acciones: [AccionTarjeta.url('Abrir', uri.toString())],
      ),
    );
  }
}

class _BorrarEnlace extends Herramienta {
  _BorrarEnlace(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrar_enlace';
  @override
  String get descripcion => 'Borra un enlace guardado, con confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = (args.texto('nombre') ?? '').toLowerCase();
    final lista = await s.db.listarEnlaces();
    final coinciden = lista.where((e) => e.nombre.toLowerCase().contains(nombre)).toList();
    if (nombre.isEmpty || coinciden.isEmpty) return _fallo5('Enlace', 'No encontré ese enlace.');
    if (coinciden.length > 1) return _fallo5('Enlace', 'Hay varios enlaces parecidos.');
    final ok = await ctx.confirmar('Borrar enlace', 'Se borrará «${coinciden.first.nombre}».');
    if (!ok) return _fallo5('Enlace', 'Cancelado.');
    await s.db.borrarEnlace(coinciden.first.id);
    return ResultadoHerramienta(voz: 'Borré el enlace.', tarjeta: Tarjeta.texto('Enlace', '«${coinciden.first.nombre}» ya no está.'));
  }
}

class _Exportar extends Herramienta {
  _Exportar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'exportar';
  @override
  String get descripcion => 'Arma un CSV de datos locales y abre la hoja de compartir si el usuario confirma. No lo publica.';
  @override
  List<Parametro> get parametros => const [
        Parametro('tipo', 'string', 'gastos, clientes, trabajos, lugares, borradores, tarjetas o enlaces', requerido: true),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tipo = (args.texto('tipo') ?? '').toLowerCase();
    final csv = await _csv(s, tipo);
    if (csv == null) return _fallo5('Exportar', 'Puedo exportar gastos, clientes, trabajos, lugares, borradores, tarjetas o enlaces.');
    if (csv.isEmpty) return _fallo5('Exportar', 'No hay datos de ese tipo.');
    final extra = switch (tipo) {
      'tarjetas' => ' El archivo incluye las respuestas.',
      'lugares' => ' El archivo incluye las coordenadas.',
      _ => '',
    };
    final ok = await ctx.confirmar('Exportar $tipo', 'Abriré la hoja de compartir con un CSV.$extra $avisoNoPublica');
    if (!ok) return _fallo5('Exportar', 'Cancelado.');
    await SharePlus.instance.share(ShareParams(text: csv, title: 'Aura $tipo'));
    return ResultadoHerramienta(
      voz: 'Abrí la hoja de compartir. No lo publiqué.',
      tarjeta: Tarjeta.texto('Exportar', 'El CSV de $tipo está en la hoja de compartir. $avisoNoPublica'),
    );
  }
}

Future<String?> _csv(ServiciosAura s, String tipo) async {
  switch (tipo) {
    case 'gastos':
      final lista = await s.db.listarGastos();
      if (lista.isEmpty) return '';
      return csvTabla(
        ['fecha', 'monto', 'moneda', 'monto_usd', 'tasa', 'categoria', 'descripcion'],
        [
          for (final g in lista)
            [
              g.fecha.toIso8601String(),
              '${g.monto}',
              g.moneda,
              '${g.montoUsd ?? ''}',
              '${g.tasa ?? ''}',
              g.categoria,
              g.descripcion,
            ],
        ],
      );
    case 'clientes':
      final lista = await s.db.listarClientes();
      if (lista.isEmpty) return '';
      return csvTabla(
        ['nombre', 'contacto', 'nota'],
        [
          for (final c in lista) [c.nombre, c.contacto ?? '', c.nota ?? ''],
        ],
      );
    case 'trabajos':
      final trabajos = await s.db.listarTrabajos();
      if (trabajos.isEmpty) return '';
      final clientes = await s.db.listarClientes();
      final filas = <List<String>>[];
      for (final t in trabajos) {
        final cliente = clientes.where((c) => c.id == t.clienteId).map((c) => c.nombre).firstOrNull ?? '';
        final sesiones = await s.db.sesionesDe(t.id);
        final minutos = sesiones.where((x) => x.fin != null).fold<int>(0, (s, x) => s + (minutosEntre(x.inicio, x.fin!) ?? 0));
        filas.add([cliente, t.titulo, t.estado, '${t.monto ?? ''}', t.moneda, '$minutos']);
      }
      return csvTabla(['cliente', 'titulo', 'estado', 'monto', 'moneda', 'minutos_cerrados'], filas);
    case 'lugares':
      final lista = await s.db.listarLugares();
      if (lista.isEmpty) return '';
      return csvTabla(
        ['nombre', 'latitud', 'longitud', 'precision_metros'],
        [
          for (final l in lista) [l.nombre, '${l.latitud}', '${l.longitud}', '${l.precisionMetros ?? ''}'],
        ],
      );
    case 'borradores':
      final lista = await s.db.listarBorradoresTexto();
      if (lista.isEmpty) return '';
      return csvTabla(
        ['titulo', 'cuerpo'],
        [
          for (final b in lista) [b.titulo, b.cuerpo],
        ],
      );
    case 'tarjetas':
      final lista = await s.db.listarTarjetasEstudio();
      if (lista.isEmpty) return '';
      return csvTabla(
        ['frente', 'reverso', 'proxima'],
        [
          for (final t in lista) [t.frente, t.reverso, t.proxima.toIso8601String()],
        ],
      );
    case 'enlaces':
      final lista = await s.db.listarEnlaces();
      if (lista.isEmpty) return '';
      return csvTabla(
        ['nombre', 'url'],
        [
          for (final e in lista) [e.nombre, e.url],
        ],
      );
    default:
      return null;
  }
}

Future<String?> _textoTrabajos(ServiciosAura s) async {
  final trabajos = await s.db.listarTrabajos();
  if (trabajos.isEmpty) return null;
  final clientes = await s.db.listarClientes();
  return [
    for (final t in trabajos)
      '${t.titulo} · ${clientes.where((c) => c.id == t.clienteId).map((c) => c.nombre).firstOrNull ?? 'sin cliente'} · ${t.estado}'
      '${t.monto == null ? '' : ' · ${t.monto} ${t.moneda}'}',
  ].join('\n');
}

Future<Object> _unCliente(ServiciosAura s, String nombre) async {
  final clave = nombre.toLowerCase().trim();
  if (clave.isEmpty) return 'Dígame el cliente.';
  final lista = await s.db.listarClientes();
  final coinciden = lista.where((c) => c.nombre.toLowerCase().contains(clave)).toList();
  if (coinciden.isEmpty) return 'No hay un cliente que coincida con «$nombre».';
  if (coinciden.length > 1) return 'Hay varios clientes parecidos. Sea más preciso.';
  return coinciden.first;
}

Future<Object> _unTrabajo(ServiciosAura s, String titulo) async {
  final clave = titulo.toLowerCase().trim();
  if (clave.isEmpty) return 'Dígame el trabajo.';
  final lista = await s.db.listarTrabajos();
  final coinciden = lista.where((t) => t.titulo.toLowerCase().contains(clave)).toList();
  if (coinciden.isEmpty) return 'No hay un trabajo que coincida con «$titulo».';
  if (coinciden.length > 1) return 'Hay varios trabajos parecidos. Sea más preciso.';
  return coinciden.first;
}
