import 'dart:ui' as ui;

import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../core/platform/aura_nativo.dart';
import '../features/cards/tarjeta.dart';
import '../features/fase4/logica_fase4.dart';
import 'herramienta.dart';
import 'herramientas.dart';

List<Herramienta> crearHerramientasFase4(ServiciosAura s) => [
      _Camaras(s),
      _Foto(),
      _Ubicacion(s),
      _GuardarLugar(s),
      _ListarLugares(s),
      _Distancia(s),
      _BorrarLugar(s),
      _Seguridad(s),
    ];

ResultadoHerramienta _fallo4(String titulo, String detalle) =>
    ResultadoHerramienta.fallo(Tarjeta.error(titulo, detalle), detalle);

Future<Position?> _posicionAproximada() async {
  final servicio = await Geolocator.isLocationServiceEnabled();
  var permiso = await Geolocator.checkPermission();
  if (permiso == LocationPermission.denied) {
    permiso = await Geolocator.requestPermission();
  }
  if (!servicio || permiso == LocationPermission.denied || permiso == LocationPermission.deniedForever) {
    return null;
  }
  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 12)),
  );
}

ResultadoHerramienta _sinUbicacion() => ResultadoHerramienta.fallo(
      Tarjeta.permiso(
        titulo: 'Ubicación',
        explicacion: 'No hay ubicación aproximada. Aura no sigue su posición en segundo plano. Active la ubicación o conceda el permiso.',
        ajuste: 'ubicacion',
        etiquetaBoton: 'Abrir ubicación',
      ),
      'Necesito el permiso de ubicación.',
    );

String _textoPosicion(Position posicion) {
  final precision = posicion.accuracy.isFinite ? '${posicion.accuracy.round()} metros' : 'no informada';
  return 'Ubicación aproximada: ${posicion.latitude.toStringAsFixed(5)}, ${posicion.longitude.toStringAsFixed(5)}.\n'
      'Precisión que reporta el teléfono: $precision.\n'
      'No hay seguimiento en segundo plano y estas coordenadas no se suben.';
}

class _Camaras extends Herramienta {
  _Camaras(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'camaras';
  @override
  String get descripcion => 'Lista las cámaras que Android declara: cara, flash y distancias focales. No describe lo que ven.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final lista = await s.nativo.camaras();
      if (lista.isEmpty) return _fallo4('Cámaras', 'Android no declaró ninguna cámara.');
      final lineas = [
        for (final camara in lista)
          'Cámara ${camara['id']} (${camara['cara']}): flash ${camara['flash'] == true ? 'sí' : 'no'}'
          '${camara['focales'] == null ? '' : ', focales ${camara['focales']} mm'}.',
      ];
      final texto = lineas.join('\n');
      return ResultadoHerramienta(
        voz: 'Encontré ${lista.length} cámaras.',
        tarjeta: Tarjeta(tipo: 'camaras', titulo: 'Cámaras', datos: {'texto': texto}),
      );
    } on NativoException catch (e) {
      return _fallo4('Cámaras', e.mensaje);
    }
  }
}

class _Foto extends Herramienta {
  @override
  String get nombre => 'foto';
  @override
  String get descripcion => 'Abre la cámara y guarda la foto en el teléfono. Informa tamaño y resolución. No describe la escena ni la sube.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('Tomar foto', 'Abriré la cámara. La foto queda en este teléfono. No la envío ni la describo.');
    if (!ok) return _fallo4('Foto', 'Cancelado.');
    try {
      final archivo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85);
      if (archivo == null) return _fallo4('Foto', 'No se tomó ninguna foto.');
      final bytes = await archivo.readAsBytes();
      var resolucion = 'no pude leer la resolución';
      try {
        final codec = await ui.instantiateImageCodec(bytes);
        final cuadro = await codec.getNextFrame();
        resolucion = '${cuadro.image.width}×${cuadro.image.height} px';
        cuadro.image.dispose();
        codec.dispose();
      } catch (_) {}
      final texto = 'Foto guardada en el teléfono.\n'
          'Tamaño: ${bytes.length} bytes.\n'
          'Resolución: $resolucion.\n'
          'Ruta local: ${archivo.path}\n'
          'No la envié y no describo lo que hay en la imagen. Para leer texto impreso use «lee esto».';
      return ResultadoHerramienta(
        voz: 'La foto quedó en el teléfono. No la envié.',
        tarjeta: Tarjeta(
          tipo: 'foto',
          titulo: 'Foto',
          datos: {'texto': texto},
          acciones: [AccionTarjeta.pantalla('Leer texto de otra foto', 'ocr')],
        ),
      );
    } catch (e) {
      return _fallo4('Foto', 'No pude usar la cámara. Si negó el permiso, ábralo en los ajustes de la aplicación.');
    }
  }
}

class _Ubicacion extends Herramienta {
  _Ubicacion(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'ubicacion';
  @override
  String get descripcion => 'Ubicación aproximada actual, con la precisión que reporta el teléfono. No hay seguimiento en segundo plano.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final posicion = await _posicionAproximada();
      if (posicion == null) return _sinUbicacion();
      final texto = _textoPosicion(posicion);
      return ResultadoHerramienta(
        voz: 'Tengo una ubicación aproximada, con ${posicion.accuracy.round()} metros de precisión.',
        tarjeta: Tarjeta(
          tipo: 'ubicacion',
          titulo: 'Ubicación',
          datos: {'texto': texto, 'latitud': posicion.latitude, 'longitud': posicion.longitude},
          acciones: [
            AccionTarjeta.url('Abrir en el mapa', 'geo:${posicion.latitude},${posicion.longitude}'),
            AccionTarjeta.pantalla('Lugares guardados', 'lugares'),
          ],
        ),
      );
    } catch (_) {
      return _fallo4('Ubicación', 'El teléfono no entregó una posición. No invento coordenadas.');
    }
  }
}

class _GuardarLugar extends Herramienta {
  _GuardarLugar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'guardar_lugar';
  @override
  String get descripcion => 'Guarda la ubicación aproximada actual con un nombre, solo en este teléfono.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre del lugar', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = args.texto('nombre');
    if (nombre == null || nombre.length < 2) return _fallo4('Lugar', 'Dígame el nombre. Por ejemplo: «guarda este lugar como casa».');
    try {
      final posicion = await _posicionAproximada();
      if (posicion == null) return _sinUbicacion();
      final ok = await ctx.confirmar(
        'Guardar lugar',
        'Guardaré «$nombre» con estas coordenadas aproximadas:\n${posicion.latitude.toStringAsFixed(5)}, ${posicion.longitude.toStringAsFixed(5)}\nPrecisión: ${posicion.accuracy.round()} metros. Solo en este teléfono.',
      );
      if (!ok) return _fallo4('Lugar', 'Cancelado.');
      await s.db.guardarLugar(nombre, posicion.latitude, posicion.longitude, posicion.accuracy);
      return ResultadoHerramienta(
        voz: 'Guardé $nombre en este teléfono.',
        tarjeta: Tarjeta.texto('Lugar guardado', '«$nombre» quedó en la base local. No lo subí.'),
      );
    } catch (_) {
      return _fallo4('Lugar', 'No obtuve la posición. No guardé nada.');
    }
  }
}

class _ListarLugares extends Herramienta {
  _ListarLugares(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'listar_lugares';
  @override
  String get descripcion => 'Lista los lugares guardados en este teléfono.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final lista = await s.db.listarLugares();
    if (lista.isEmpty) {
      return ResultadoHerramienta(
        voz: 'No hay lugares guardados.',
        tarjeta: Tarjeta.texto('Lugares', 'No hay lugares. Diga «guarda este lugar como casa» cuando esté allí.'),
      );
    }
    final texto = lista.map((l) => '${l.nombre}: ${l.latitud.toStringAsFixed(5)}, ${l.longitud.toStringAsFixed(5)}').join('\n');
    return ResultadoHerramienta(
      voz: 'Tiene ${lista.length} lugares guardados.',
      tarjeta: Tarjeta(
        tipo: 'lugares',
        titulo: 'Lugares',
        datos: {'texto': texto},
        acciones: [AccionTarjeta.pantalla('Abrir lugares', 'lugares')],
      ),
    );
  }
}

class _Distancia extends Herramienta {
  _Distancia(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'distancia';
  @override
  String get descripcion => 'Distancia en línea recta desde la ubicación actual hasta un lugar guardado. No es una ruta.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre del lugar guardado', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = (args.texto('nombre') ?? '').toLowerCase();
    if (nombre.isEmpty) return _fallo4('Distancia', 'Dígame el lugar. Por ejemplo: «a cuánto estoy de casa».');
    final lista = await s.db.listarLugares();
    final coinciden = lista.where((l) => l.nombre.toLowerCase().contains(nombre)).toList();
    if (coinciden.isEmpty) return _fallo4('Distancia', 'No hay un lugar guardado que coincida con «$nombre».');
    if (coinciden.length > 1) return _fallo4('Distancia', 'Hay varios lugares parecidos. Sea más preciso.');
    final lugar = coinciden.first;
    try {
      final posicion = await _posicionAproximada();
      if (posicion == null) return _sinUbicacion();
      final metros = distanciaMetros(posicion.latitude, posicion.longitude, lugar.latitud, lugar.longitud);
      final texto = 'Hasta «${lugar.nombre}» hay ${describirDistancia(metros)} en línea recta.\n'
          'Su precisión actual es de ${posicion.accuracy.round()} metros, así que la distancia puede variar en ese margen.\n'
          'No calculé calles ni tráfico.';
      return ResultadoHerramienta(
        voz: 'Hasta ${lugar.nombre} hay ${describirDistancia(metros)} en línea recta.',
        tarjeta: Tarjeta(tipo: 'distancia', titulo: 'Distancia', datos: {'texto': texto}),
      );
    } catch (_) {
      return _fallo4('Distancia', 'No obtuve su posición. No calculé la distancia.');
    }
  }
}

class _BorrarLugar extends Herramienta {
  _BorrarLugar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'borrar_lugar';
  @override
  String get descripcion => 'Borra un lugar guardado, con confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Nombre del lugar', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = (args.texto('nombre') ?? '').toLowerCase();
    final lista = await s.db.listarLugares();
    final coinciden = lista.where((l) => l.nombre.toLowerCase().contains(nombre)).toList();
    if (nombre.isEmpty || coinciden.isEmpty) return _fallo4('Lugar', 'No encontré ese lugar.');
    if (coinciden.length > 1) return _fallo4('Lugar', 'Hay varios lugares parecidos. Sea más preciso.');
    final lugar = coinciden.first;
    final ok = await ctx.confirmar('Borrar lugar', 'Se borrará «${lugar.nombre}» de este teléfono.');
    if (!ok) return _fallo4('Lugar', 'Cancelado.');
    await s.db.borrarLugar(lugar.id);
    return ResultadoHerramienta(voz: 'Borré ${lugar.nombre}.', tarjeta: Tarjeta.texto('Lugar', '«${lugar.nombre}» ya no está guardado.'));
  }
}

class _Seguridad extends Herramienta {
  _Seguridad(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'seguridad_equipo';
  @override
  String get descripcion => 'Postura de seguridad medible: bloqueo, cifrado, depuración, parche, VPN y DNS privado. No es un antivirus y no lee Play Protect.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final equipo = await s.nativo.seguridadEquipo();
      final red = await s.nativo.redSegura();
      final parche = fechaDeParche(equipo['parche']?.toString());
      final resultado = evaluarSeguridad(EntradaSeguridad(
        ahora: DateTime.now(),
        bloqueo: equipo['bloqueo'] is bool ? equipo['bloqueo'] as bool : null,
        cifrado: equipo['cifrado']?.toString(),
        adb: equipo['adb'] is bool ? equipo['adb'] as bool : null,
        desarrollador: equipo['desarrollador'] is bool ? equipo['desarrollador'] as bool : null,
        fechaParche: parche,
      ));
      final bio = switch (equipo['biometria']?.toString()) {
        'disponible' => 'Hay biometría registrada.',
        'sin_registrar' => 'El teléfono tiene biometría, pero no hay huella ni rostro registrados.',
        'sin_hardware' => 'No hay sensor biométrico.',
        'no_disponible' => 'El sensor biométrico no está disponible ahora.',
        _ => 'No pude leer la biometría.',
      };
      final puntaje = resultado.puntaje == null ? 'Sin puntaje: faltan datos.' : 'Puntaje ${resultado.puntaje} de 100, solo con lo medido.';
      final factores = resultado.factores.map((f) => '${f.nombre}: ${f.disponible ? '${f.puntos}' : 'sin dato'}. ${f.explicacion}').join('\n');
      final vpn = red['vpn'] == true ? 'Hay una VPN activa en la red actual.' : 'No veo una VPN en la red activa.';
      final texto = '$avisoNoEsAntivirus\n'
          '$puntaje\n'
          '$factores\n'
          '$bio\n'
          '$vpn\n'
          '${describirDns(red['dnsPrivado']?.toString())}\n'
          '${describirTipoWifi(red['tipoWifi']?.toString())}\n'
          'Wi-Fi conectado: ${red['wifi'] == true ? 'sí' : 'no'}. Datos móviles: ${red['datos'] == true ? 'sí' : 'no'}.';
      return ResultadoHerramienta(
        voz: '$avisoNoEsAntivirus $puntaje',
        tarjeta: Tarjeta(
          tipo: 'seguridad',
          titulo: 'Seguridad del teléfono',
          datos: {'texto': texto},
          acciones: [
            AccionTarjeta.abrirAjuste('Ajustes de seguridad', 'seguridad'),
            AccionTarjeta.abrirAjuste('VPN', 'vpn'),
            AccionTarjeta.abrirAjuste('Opciones de desarrollador', 'opciones_desarrollador'),
            AccionTarjeta.abrirAjuste('Red inalámbrica', 'inalambrico'),
          ],
        ),
      );
    } on NativoException catch (e) {
      return _fallo4('Seguridad', e.mensaje);
    }
  }
}
