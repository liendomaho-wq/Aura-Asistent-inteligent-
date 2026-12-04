import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../core/db/base_datos.dart';
import '../core/platform/aura_nativo.dart';
import '../core/seguridad/cifrado_memoria.dart';
import '../features/cards/tarjeta.dart';
import '../features/communication/gmail_borrador.dart';
import '../features/fase4/logica_fase4.dart';
import '../features/fase5/logica_fase5.dart' hide avisoNoPublica;
import '../features/settings/ajustes.dart';
import '../features/v15/claves_servicio.dart';
import '../features/v15/logica_v15.dart';
import 'calculos.dart';
import 'herramienta.dart';
import 'herramientas.dart';

List<Herramienta> crearHerramientasV15(ServiciosAura s) => [
      _Personalidad(),
      _SmsLeer(s),
      _ActivarLecturaSms(s),
      _Colgar(s),
      _CrearContacto(s),
      _AbrirMensaje(),
      _GmailNoLeidos(s),
      _Pdf(s),
      _Bandeja(s),
      _Bluetooth(s),
      _PantallaEncendida(s),
      _Desinstalar(s),
      _Fondo(s),
      _Nfc(s),
      _Tocar(s),
      _Dictar(s),
      _Conduccion(),
      _Ocupado(),
      _Sos(s),
      _Contrasena(),
      _Boveda(s),
      _Totp(s),
      _Filtracion(),
      _EnlaceSeguro(s),
      _Virus(),
      _Puertos(),
      _Cve(s),
      _Caida(s),
      _Brujula(s),
      _Pasos(s),
      _Decibeles(s),
      _Cercanos(s),
      _Direccion(s),
      _Llegada(s),
      _CompartirUbicacion(s),
      _VisionGemini(s),
      _MateFoto(s),
      _Recibo(s),
      _TraducirFoto(s),
      _Qr(),
      _Respaldo(s),
      _Respirar(),
      _Animo(s),
      _Bienestar(s),
      _Rss(s),
      _Definicion(s),
      _Alimento(s),
      _Telegram(s),
      _Webhook(s),
      _Casa(s),
      _Github(s),
      _Youtube(s),
      _Factura(s),
      _Comision(),
      _Editorial(s),
      _Miniatura(),
      _QuizNotas(s),
      _Idioma(),
      _Corregir(s),
      _MapaMental(),
      _ConvertirFormato(),
      _Bulo(s),
      _Vecinos(s),
      _Atajo(s),
      _ModeloTarea(s),
      _Workana(),
      _Imposible(s),
      _Limpieza(s),
      _Plan(s),
      _UsoHistorico(s),
      _PermisosApps(s),
      _AlmacenDias(s),
      _Ram(s),
      _Zip(s),
      _Portapapeles(s),
      _CalidadTraduccion(),
      _PagoMovil(s),
      _ImagenGemini(s),
      _ResumirEnlace(s),
      _Codigo(s),
      _Ideas(s),
      _Plantilla(),
      _HashVirus(s),
      _Redimensionar(),
      _RedesCercanas(s),
      _Rastreadores(s),
      _Distraccion(s),
    ];

ResultadoHerramienta _mal(String titulo, String detalle) => ResultadoHerramienta.fallo(Tarjeta.error(titulo, detalle), detalle);

ResultadoHerramienta _bien(String titulo, String texto, {String? voz, List<AccionTarjeta> acciones = const []}) =>
    ResultadoHerramienta(
      voz: voz ?? texto,
      tarjeta: Tarjeta(tipo: 'v15', titulo: titulo, datos: {'texto': texto}, acciones: acciones),
    );

Future<String?> _gemini(ServiciosAura s, AjustesAura ajustes, String prompt, {List<int>? imagen, String? modelo}) async {
  if (!ajustes.tieneGemini) return null;
  final id = modelo ?? ajustes.modeloGemini;
  final partes = <Map<String, dynamic>>[
    {'text': prompt},
    if (imagen != null) {'inline_data': {'mime_type': 'image/jpeg', 'data': base64Encode(imagen)}},
  ];
  final respuesta = await s.dio.post<dynamic>(
    'https://generativelanguage.googleapis.com/v1beta/models/$id:generateContent',
    queryParameters: {'key': ajustes.claveGemini},
    data: {'contents': [{'parts': partes}]},
    options: Options(validateStatus: (c) => c != null && c < 500),
  );
  final data = respuesta.data;
  if (respuesta.statusCode != 200 || data is! Map) return null;
  final candidatos = data['candidates'];
  if (candidatos is! List || candidatos.isEmpty) return null;
  final partesRespuesta = (candidatos.first as Map)['content'];
  if (partesRespuesta is! Map) return null;
  final lista = partesRespuesta['parts'];
  if (lista is! List) return null;
  return lista.map((p) => p is Map ? p['text']?.toString() ?? '' : '').join('\n').trim();
}

class _Personalidad extends Herramienta {
  @override
  String get nombre => 'personalidad';
  @override
  String get descripcion => 'Cambia el tono a formal, casual o coach. Siempre de usted.';
  @override
  List<Parametro> get parametros => const [Parametro('modo', 'string', 'formal, casual o coach', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final modo = (args.texto('modo') ?? '').toLowerCase();
    if (!personalidades.contains(modo)) return _mal('Personalidad', 'Puedo usar formal, casual o coach.');
    // El guardado lo hace la pantalla al recibir la tarjeta de acción no. Se informa y la UI debe persistir.
    return _bien('Personalidad', 'Modo $modo. ${textoPersonalidad(modo)}', acciones: [
      AccionTarjeta.pantalla('Abrir ajustes', 'ajustes'),
    ]);
  }
}

class _SmsLeer extends Herramienta {
  _SmsLeer(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'leer_sms';
  @override
  String get descripcion => 'Lee en voz los SMS recientes, con confirmación. No los reenvía.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('Leer SMS', 'Leeré los últimos mensajes de la bandeja en este teléfono. No los envío a nadie.');
    if (!ok) return _mal('SMS', 'Cancelado.');
    try {
      await s.nativo.pedirPermiso('sms');
      final lista = await s.nativo.puenteLista('smsRecientes');
      if (lista.isEmpty) return _bien('SMS', 'La bandeja no devolvió mensajes.');
      final texto = lista.map((m) => '${m['de']}: ${m['texto']}').join('\n');
      return _bien('SMS', texto, voz: 'Leí ${lista.length} mensajes.');
    } on NativoException catch (e) {
      return _mal('SMS', e.mensaje);
    }
  }
}

class _ActivarLecturaSms extends Herramienta {
  _ActivarLecturaSms(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'avisar_sms';
  @override
  String get descripcion => 'Activa o apaga la lectura en voz de los SMS que lleguen. Pide confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('activo', 'boolean', 'true para leerlos al llegar', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final activo = args.booleano('activo') ?? false;
    final ok = await ctx.confirmar('SMS en voz', activo ? 'Leeré en voz los SMS que lleguen. No los guardo.' : 'Dejaré de leer los SMS que lleguen.');
    if (!ok) return _mal('SMS', 'Cancelado.');
    if (activo) {
      try {
        await s.nativo.pedirPermiso('sms');
      } on NativoException catch (e) {
        return _mal('SMS', e.mensaje);
      }
    }
    return _bien('SMS', activo ? 'Quedó pedido. Guarde el ajuste «leer SMS» en Ajustes para que el sistema lo respete al llegar un mensaje.' : 'Puede apagarlo en Ajustes.', acciones: [
      AccionTarjeta.pantalla('Abrir ajustes', 'ajustes'),
    ]);
  }
}

class _Colgar extends Herramienta {
  _Colgar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'colgar';
  @override
  String get descripcion => 'Pide a Android cortar la llamada actual. Muchos teléfonos solo lo permiten al marcador predeterminado.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('Colgar', 'Pediré a Android que corte la llamada actual.');
    if (!ok) return _mal('Llamada', 'Cancelado.');
    try {
      await s.nativo.pedirPermiso('colgar');
      final dato = await s.nativo.puente('colgarLlamada');
      final hecho = dato['hecho'] == true;
      return hecho
          ? _bien('Llamada', '${dato['motivo']}')
          : _mal('Llamada', '${dato['motivo']}');
    } on NativoException catch (e) {
      return _mal('Llamada', e.mensaje);
    }
  }
}

class _CrearContacto extends Herramienta {
  _CrearContacto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_contacto';
  @override
  String get descripcion => 'Crea un contacto con nombre y teléfono, con confirmación.';
  @override
  List<Parametro> get parametros => const [
        Parametro('nombre', 'string', 'Nombre', requerido: true),
        Parametro('telefono', 'string', 'Teléfono', requerido: true),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = args.texto('nombre');
    final telefono = args.texto('telefono');
    if (nombre == null || telefono == null) return _mal('Contacto', 'Hacen falta nombre y teléfono.');
    final ok = await ctx.confirmar('Crear contacto', 'Guardaré a $nombre, $telefono, en los contactos del teléfono.');
    if (!ok) return _mal('Contacto', 'Cancelado.');
    try {
      await s.nativo.pedirPermiso('contactos_escribir');
      await s.nativo.puente('crearContacto', {'nombre': nombre, 'telefono': telefono});
      return _bien('Contacto', 'Guardé a $nombre.');
    } on NativoException catch (e) {
      return _mal('Contacto', e.mensaje);
    }
  }
}

class _AbrirMensaje extends Herramienta {
  @override
  String get nombre => 'abrir_mensaje';
  @override
  String get descripcion => 'Abre un borrador mailto o wa.me. No envía el mensaje.';
  @override
  List<Parametro> get parametros => const [
        Parametro('canal', 'string', 'correo o whatsapp', requerido: true),
        Parametro('destino', 'string', 'Correo o teléfono', requerido: true),
        Parametro('texto', 'string', 'Texto'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final canal = (args.texto('canal') ?? '').toLowerCase();
    final destino = args.texto('destino');
    final texto = args.texto('texto') ?? '';
    if (destino == null) return _mal('Mensaje', 'Falta el destino.');
    final Uri uri;
    if (canal.startsWith('correo') || canal == 'email' || destino.contains('@')) {
      uri = Uri.parse('mailto:$destino?body=${Uri.encodeComponent(texto)}');
    } else if (canal.contains('whats') || canal == 'wa') {
      final numero = destino.replaceAll(RegExp(r'\D'), '');
      uri = Uri.parse('https://wa.me/$numero?text=${Uri.encodeComponent(texto)}');
    } else {
      return _mal('Mensaje', 'Diga correo o WhatsApp. No envío el mensaje yo.');
    }
    return _bien(
      'Mensaje',
      'Preparé el borrador. El botón abre la otra app. Aura no lo envía.\n$avisoNoPublica',
      acciones: [AccionTarjeta.url('Abrir', uri.toString())],
    );
  }
}

class _GmailNoLeidos extends Herramienta {
  _GmailNoLeidos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'correos_no_leidos';
  @override
  String get descripcion => 'Lista asuntos no leídos de Gmail si el alcance de lectura está concedido. No los marca como leídos ni los envía.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final asuntos = await listarNoLeidosGmail(dio: s.dio, cliente: ctx.ajustes.clienteGoogle);
      if (asuntos.isEmpty) return _bien('Correos', 'Gmail no devolvió no leídos. No marqué nada como leído.');
      return _bien('Correos', asuntos.join('\n'), voz: 'Hay ${asuntos.length} asuntos no leídos. No los marqué como leídos.');
    } on GmailNoConfigurado catch (e) {
      return _mal('Correos', e.mensaje);
    }
  }
}

class _Pdf extends Herramienta {
  _Pdf(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'crear_pdf';
  @override
  String get descripcion => 'Crea un PDF de texto en la carpeta de Aura y lo ofrece para compartir. No lo publica.';
  @override
  List<Parametro> get parametros => const [
        Parametro('titulo', 'string', 'Título', requerido: true),
        Parametro('texto', 'string', 'Cuerpo', requerido: true),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = args.texto('titulo') ?? 'Aura';
    final texto = args.texto('texto');
    if (texto == null) return _mal('PDF', 'No hay texto.');
    final ok = await ctx.confirmar('Crear PDF', 'Guardaré un PDF en el teléfono. $avisoNoPublica');
    if (!ok) return _mal('PDF', 'Cancelado.');
    final bytes = construirPdf(titulo, texto.split('\n'));
    final dir = await Directory.systemTemp.createTemp('aura');
    final archivo = File('${dir.path}/aura.pdf');
    await archivo.writeAsBytes(bytes);
    await SharePlus.instance.share(ShareParams(files: [XFile(archivo.path)], title: titulo));
    return _bien('PDF', 'Abrí la hoja de compartir con el PDF. $avisoNoPublica');
  }
}

class _Bandeja extends Herramienta {
  _Bandeja(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'clasificar_avisos';
  @override
  String get descripcion => 'Clasifica las notificaciones visibles en grupos. No lee el historial de WhatsApp ni envía borradores sola.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final lista = await s.nativo.notificacionesActivas();
      if (lista.isEmpty) return _bien('Avisos', 'No hay notificaciones visibles.');
      final grupos = <String, List<String>>{};
      for (final n in lista) {
        final app = '${n['app']}';
        final texto = '${n['titulo'] ?? ''} ${n['texto'] ?? ''}'.toLowerCase();
        final grupo = texto.contains('banco') || texto.contains('pago')
            ? 'dinero'
            : app.toLowerCase().contains('workana')
                ? 'workana'
                : 'otros';
        grupos.putIfAbsent(grupo, () => []).add('$app: ${n['titulo'] ?? ''}');
      }
      final texto = grupos.entries.map((e) => '${e.key}\n${e.value.join('\n')}').join('\n\n');
      return _bien('Avisos', 'Clasifiqué lo que está visible ahora. No preparé borradores ni publiqué nada.\n\n$texto');
    } on NativoException catch (e) {
      return _mal('Avisos', e.mensaje);
    }
  }
}

class _Bluetooth extends Herramienta {
  _Bluetooth(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'bluetooth';
  @override
  String get descripcion => 'Lista dispositivos Bluetooth emparejados.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      await s.nativo.pedirPermiso('bluetooth');
      final lista = await s.nativo.puenteLista('bluetoothEmparejados');
      if (lista.isEmpty) return _bien('Bluetooth', 'No hay dispositivos emparejados o el adaptador no respondió.');
      return _bien('Bluetooth', lista.map((d) => '${d['nombre']}').join('\n'));
    } on NativoException catch (e) {
      return _mal('Bluetooth', e.mensaje);
    }
  }
}

class _PantallaEncendida extends Herramienta {
  _PantallaEncendida(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'pantalla_encendida';
  @override
  String get descripcion => 'Mantiene encendida la pantalla de Aura mientras la app sigue abierta.';
  @override
  List<Parametro> get parametros => const [Parametro('activa', 'boolean', 'true para mantenerla', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final activa = args.booleano('activa') ?? true;
    final dato = await s.nativo.puente('pantallaEncendida', {'activa': activa});
    return _bien('Pantalla', '${dato['alcance']}');
  }
}

class _Desinstalar extends Herramienta {
  _Desinstalar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'desinstalar';
  @override
  String get descripcion => 'Abre la pantalla del sistema para desinstalar un paquete. Android pide la confirmación final.';
  @override
  List<Parametro> get parametros => const [Parametro('paquete', 'string', 'Nombre del paquete', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final paquete = args.texto('paquete');
    if (paquete == null) return _mal('Desinstalar', 'Dígame el paquete, por ejemplo com.ejemplo.app.');
    final ok = await ctx.confirmar('Desinstalar', 'Abriré la pantalla del sistema para $paquete. Android pedirá la confirmación final.');
    if (!ok) return _mal('Desinstalar', 'Cancelado.');
    try {
      await s.nativo.puente('desinstalar', {'paquete': paquete});
      return _bien('Desinstalar', 'Abrí la desinstalación de $paquete.');
    } on NativoException catch (e) {
      return _mal('Desinstalar', e.mensaje);
    }
  }
}

class _Fondo extends Herramienta {
  _Fondo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'fondo_pantalla';
  @override
  String get descripcion => 'Pone como fondo una foto que usted elige. Pide confirmación.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('Fondo', 'Elegirá una imagen y, si confirma, la pondré de fondo de pantalla.');
    if (!ok) return _mal('Fondo', 'Cancelado.');
    final archivo = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (archivo == null) return _mal('Fondo', 'No eligió imagen.');
    final segunda = await ctx.confirmar('Fondo', '¿Pongo esta imagen como fondo?');
    if (!segunda) return _mal('Fondo', 'Cancelado.');
    try {
      await s.nativo.puente('fondoPantalla', {'ruta': archivo.path});
      return _bien('Fondo', 'Android aceptó el cambio de fondo.');
    } on NativoException catch (e) {
      return _mal('Fondo', e.mensaje);
    }
  }
}

class _Nfc extends Herramienta {
  _Nfc(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'nfc';
  @override
  String get descripcion => 'Prepara la lectura NFC o escribe un texto si ya hay una etiqueta cerca. Escribir pide confirmación.';
  @override
  List<Parametro> get parametros => const [
        Parametro('accion', 'string', 'leer o escribir'),
        Parametro('texto', 'string', 'Texto a escribir'),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final accion = (args.texto('accion') ?? 'leer').toLowerCase();
    try {
      if (accion.startsWith('escrib')) {
        final texto = args.texto('texto');
        if (texto == null) return _mal('NFC', 'Dígame el texto.');
        final ok = await ctx.confirmar('Escribir NFC', 'Escribiré en la etiqueta que ya esté cerca: «$texto».');
        if (!ok) return _mal('NFC', 'Cancelado.');
        final dato = await s.nativo.puente('nfcEscribir', {'texto': texto});
        return _bien('NFC', dato['hecho'] == true ? 'Escribí la etiqueta.' : 'No pude escribir.');
      }
      final preparado = await s.nativo.puente('nfcPreparar');
      if (preparado['activo'] != true) return _bien('NFC', '${preparado['motivo']}');
      final ultimo = await s.nativo.puente('nfcUltimo');
      final texto = ultimo['texto']?.toString();
      if (texto == null || texto.isEmpty) return _bien('NFC', '${preparado['motivo']}');
      return _bien('NFC', texto);
    } on NativoException catch (e) {
      return _mal('NFC', e.mensaje);
    }
  }
}

class _Tocar extends Herramienta {
  _Tocar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'tocar_control';
  @override
  String get descripcion => 'Pulsa un control visible cuyo texto coincida, con confirmación y Accesibilidad activa.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Texto del control', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = args.texto('texto');
    if (texto == null) return _mal('Pantalla', 'Dígame qué debo pulsar.');
    final ok = await ctx.confirmar('Pulsar', 'Pulsaré un control que diga «$texto» en la ventana actual.');
    if (!ok) return _mal('Pantalla', 'Cancelado.');
    try {
      final dato = await s.nativo.puente('tocarTexto', {'texto': texto});
      return _bien('Pantalla', dato.values.join(' '));
    } on NativoException catch (e) {
      return _mal('Pantalla', e.mensaje);
    }
  }
}

class _Dictar extends Herramienta {
  _Dictar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'dictar_campo';
  @override
  String get descripcion => 'Escribe un texto en el campo con foco de otra app, con confirmación y Accesibilidad.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Texto', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = args.texto('texto');
    if (texto == null) return _mal('Dictado', 'No hay texto.');
    final ok = await ctx.confirmar('Escribir', 'Escribiré en el campo que tenga el foco:\n$texto');
    if (!ok) return _mal('Dictado', 'Cancelado.');
    try {
      await s.nativo.puente('escribirCampo', {'texto': texto});
      return _bien('Dictado', 'Pedí a Android escribir en el campo con foco.');
    } on NativoException catch (e) {
      return _mal('Dictado', e.mensaje);
    }
  }
}

class _Conduccion extends Herramienta {
  @override
  String get nombre => 'modo_conduccion';
  @override
  String get descripcion => 'Si está activo y hay acceso a notificaciones, Aura lee el título de las notificaciones nuevas.';
  @override
  List<Parametro> get parametros => const [Parametro('activo', 'boolean', 'true para activar', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final activo = args.booleano('activo') ?? false;
    final ok = await ctx.confirmar('Conducción', activo ? 'Leeré en voz el título de las notificaciones nuevas.' : 'Dejaré de leer notificaciones al llegar.');
    if (!ok) return _mal('Conducción', 'Cancelado.');
    return _bien(
      'Conducción',
      activo
          ? 'Active el interruptor en Ajustes. Solo funciona con acceso a notificaciones y no lee el cuerpo completo.'
          : 'Apáguelo en Ajustes.',
      acciones: [AccionTarjeta.pantalla('Abrir ajustes', 'ajustes')],
    );
  }
}

class _Ocupado extends Herramienta {
  @override
  String get nombre => 'mensaje_ocupado';
  @override
  String get descripcion => 'Guarda un texto de ocupado. No responde solo: cada envío pide confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Texto', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = args.texto('texto');
    if (texto == null) return _mal('Ocupado', 'Dígame el texto.');
    return _bien(
      'Ocupado',
      'No respondo solo. Si quiere usar «$texto», confírmelo en cada notificación con el botón de respuesta que ya existe. Guardar el texto en Ajustes no envía nada.',
      acciones: [AccionTarjeta.pantalla('Abrir ajustes', 'ajustes')],
    );
  }
}

class _Sos extends Herramienta {
  _Sos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'sos';
  @override
  String get descripcion => 'Envía un SMS con la ubicación aproximada a los contactos de emergencia guardados, con confirmación. No llama al 911 por su cuenta.';
  @override
  List<Parametro> get parametros => const [
        Parametro('nombre', 'string', 'Si viene, guarda un contacto de emergencia'),
        Parametro('telefono', 'string', 'Teléfono a guardar'),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = args.texto('nombre');
    final telefono = args.texto('telefono');
    if (nombre != null && telefono != null) {
      final ok = await ctx.confirmar('Emergencia', 'Guardaré a $nombre, $telefono, como contacto de emergencia en este teléfono.');
      if (!ok) return _mal('SOS', 'Cancelado.');
      await s.db.guardarEmergencia(nombre, telefono);
      return _bien('SOS', 'Guardé a $nombre. Aún no envié ningún mensaje.');
    }
    final contactos = await s.db.listarEmergencias();
    if (contactos.isEmpty) return _mal('SOS', 'No hay contactos de emergencia. Diga «SOS guarda a Ana 0412…».');
    Position? posicion;
    try {
      posicion = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 8)));
    } catch (_) {
      posicion = null;
    }
    final donde = posicion == null
        ? 'No obtuve la ubicación.'
        : 'Estoy cerca de ${posicion.latitude.toStringAsFixed(4)}, ${posicion.longitude.toStringAsFixed(4)} (precisión ${posicion.accuracy.round()} m).';
    final cuerpo = 'Mensaje de Aura, pedido por usted. $donde No es una llamada a emergencias.';
    final lista = contactos.map((c) => '${c.nombre} ${c.telefono}').join('\n');
    final ok = await ctx.confirmar('SOS', 'Enviaré este SMS a:\n$lista\n\n$cuerpo');
    if (!ok) return _mal('SOS', 'Cancelado. No envié nada.');
    final fallos = <String>[];
    for (final c in contactos) {
      try {
        await s.nativo.enviarSms(c.telefono, cuerpo);
      } on NativoException catch (e) {
        fallos.add('${c.nombre}: ${e.mensaje}');
      }
    }
    if (fallos.length == contactos.length) return _mal('SOS', fallos.join('\n'));
    return _bien('SOS', fallos.isEmpty ? 'Envié el SMS a los contactos guardados.' : 'Algunos fallaron:\n${fallos.join('\n')}');
  }
}

class _Contrasena extends Herramienta {
  @override
  String get nombre => 'contrasena';
  @override
  String get descripcion => 'Genera una contraseña o una frase con un banco local de palabras. No la guarda salvo que pida la bóveda.';
  @override
  List<Parametro> get parametros => const [Parametro('tipo', 'string', 'clave o frase')];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final aleatorio = Random.secure();
    final frase = (args.texto('tipo') ?? '').contains('frase');
    final valor = frase ? fraseSegura(5, aleatorio) : generarContrasena(20, aleatorio);
    return _bien('Contraseña', valor, voz: 'Generé una ${frase ? 'frase' : 'contraseña'}. No la guardé.', acciones: [
      AccionTarjeta.copiar(valor),
    ]);
  }
}

class _Boveda extends Herramienta {
  _Boveda(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'boveda';
  @override
  String get descripcion => 'Guarda o lista secretos cifrados en el teléfono. Mostrar uno pide confirmación.';
  @override
  List<Parametro> get parametros => const [
        Parametro('accion', 'string', 'guardar, listar o ver'),
        Parametro('nombre', 'string', 'Nombre'),
        Parametro('secreto', 'string', 'Secreto a guardar'),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final accion = (args.texto('accion') ?? 'listar').toLowerCase();
    final cifrado = CifradoMemoria(AlmacenClaveSeguro(const FlutterSecureStorage()));
    if (accion.startsWith('guard')) {
      final nombre = args.texto('nombre');
      final secreto = args.texto('secreto');
      if (nombre == null || secreto == null) return _mal('Bóveda', 'Hacen falta nombre y secreto.');
      final ok = await ctx.confirmar('Bóveda', 'Guardaré «$nombre» cifrado en este teléfono.');
      if (!ok) return _mal('Bóveda', 'Cancelado.');
      await s.db.guardarSecreto(nombre, await cifrado.cifrar(secreto));
      return _bien('Bóveda', 'Guardé «$nombre». No lo muestro.');
    }
    final lista = await s.db.listarSecretos();
    if (accion.startsWith('ver')) {
      final nombre = (args.texto('nombre') ?? '').toLowerCase();
      final coinciden = lista.where((e) => e.nombre.toLowerCase().contains(nombre)).toList();
      if (nombre.isEmpty || coinciden.length != 1) return _mal('Bóveda', 'Dígame un nombre que coincida con uno solo.');
      final ok = await ctx.confirmar('Ver secreto', 'Mostraré «${coinciden.first.nombre}» en la tarjeta.');
      if (!ok) return _mal('Bóveda', 'Cancelado.');
      final claro = await cifrado.descifrar(coinciden.first.secretoCifrado);
      return _bien('Bóveda', claro, voz: 'Lo mostré en la tarjeta. No lo leí en voz.');
    }
    if (lista.isEmpty) return _bien('Bóveda', 'No hay secretos guardados.');
    return _bien('Bóveda', lista.map((e) => e.nombre).join('\n'), voz: 'Tiene ${lista.length} secretos. No leí los valores.');
  }
}

class _Totp extends Herramienta {
  _Totp(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'totp';
  @override
  String get descripcion => 'Guarda una semilla TOTP cifrada y muestra el código de 30 segundos. Mostrarlo pide confirmación.';
  @override
  List<Parametro> get parametros => const [
        Parametro('accion', 'string', 'guardar o codigo'),
        Parametro('nombre', 'string', 'Nombre'),
        Parametro('secreto', 'string', 'Semilla Base32'),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final cifrado = CifradoMemoria(AlmacenClaveSeguro(const FlutterSecureStorage()));
    final accion = (args.texto('accion') ?? 'codigo').toLowerCase();
    if (accion.startsWith('guard')) {
      final nombre = args.texto('nombre');
      final secreto = args.texto('secreto');
      if (nombre == null || secreto == null) return _mal('TOTP', 'Hacen falta nombre y semilla.');
      final ok = await ctx.confirmar('Autenticador', 'Guardaré la semilla de $nombre cifrada en este teléfono.');
      if (!ok) return _mal('TOTP', 'Cancelado.');
      await s.db.guardarSemilla(nombre, await cifrado.cifrar(secreto));
      return _bien('TOTP', 'Guardé la semilla de $nombre.');
    }
    final nombre = (args.texto('nombre') ?? '').toLowerCase();
    final lista = await s.db.listarSemillas();
    final coinciden = lista.where((e) => e.nombre.toLowerCase().contains(nombre)).toList();
    if (nombre.isEmpty || coinciden.length != 1) return _mal('TOTP', 'Dígame el nombre de una sola cuenta.');
    final ok = await ctx.confirmar('Código', 'Mostraré el código de ${coinciden.first.nombre}.');
    if (!ok) return _mal('TOTP', 'Cancelado.');
    try {
      final semilla = await cifrado.descifrar(coinciden.first.secretoCifrado);
      final codigo = await totp(semilla, DateTime.now().toUtc());
      return _bien('TOTP', codigo, voz: 'El código está en la tarjeta. Caduca en menos de 30 segundos.');
    } on FormatException catch (e) {
      return _mal('TOTP', e.message);
    }
  }
}

class _Filtracion extends Herramienta {
  @override
  String get nombre => 'filtracion';
  @override
  String get descripcion => 'Consulta Pwned Passwords con los primeros 5 caracteres del SHA-1. Pide confirmación. No envía la contraseña completa.';
  @override
  List<Parametro> get parametros => const [Parametro('clave', 'string', 'Contraseña a revisar', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final clave = args.texto('clave');
    if (clave == null) return _mal('Filtración', 'No hay contraseña.');
    final ok = await ctx.confirmar('Filtración', 'Enviaré solo los primeros 5 caracteres del hash a Pwned Passwords. No envío la contraseña.');
    if (!ok) return _mal('Filtración', 'Cancelado.');
    final hex = (await sha1Hex(clave)).toUpperCase();
    final prefijo = hex.substring(0, 5);
    final sufijo = hex.substring(5);
    try {
      final respuesta = await Dio().get<String>(
        'https://api.pwnedpasswords.com/range/$prefijo',
        options: Options(headers: {'Add-Padding': 'true'}, responseType: ResponseType.plain),
      );
      final cuerpo = respuesta.data ?? '';
      final linea = cuerpo.split('\n').where((l) => l.toUpperCase().startsWith(sufijo)).toList();
      if (linea.isEmpty) return _bien('Filtración', 'Ese hash no apareció en la respuesta de Pwned Passwords. No es una garantía eterna.');
      final veces = linea.first.split(':').elementAtOrNull(1)?.trim() ?? 'varias';
      return _bien('Filtración', 'Ese hash apareció $veces veces en filtraciones públicas. Conviene cambiarla. No guardé la contraseña.');
    } catch (_) {
      return _mal('Filtración', 'Pwned Passwords no respondió. No invento el resultado.');
    }
  }
}

class _EnlaceSeguro extends Herramienta {
  _EnlaceSeguro(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'revisar_enlace';
  @override
  String get descripcion => 'Revisa un enlace con Safe Browsing si hay clave, y si no, mira el esquema y cabeceras TLS que el sitio devuelva.';
  @override
  List<Parametro> get parametros => const [Parametro('url', 'string', 'https://…', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final crudo = args.texto('url') ?? '';
    final uri = enlaceHttp(crudo);
    if (uri == null) return _mal('Enlace', 'Solo reviso http o https.');
    final clave = await ClavesServicio.leer('safebrowsing');
    final local = senalesPhishing(crudo);
    var remoto = 'No hay clave de Safe Browsing. No consulté a Google.';
    if (clave.isNotEmpty) {
      try {
        final respuesta = await s.dio.post<dynamic>(
          'https://safebrowsing.googleapis.com/v4/threatMatches:find',
          queryParameters: {'key': clave},
          data: {
            'client': {'clientId': 'aura', 'clientVersion': '1.5'},
            'threatInfo': {
              'threatTypes': ['MALWARE', 'SOCIAL_ENGINEERING', 'UNWANTED_SOFTWARE'],
              'platformTypes': ['ANY_PLATFORM'],
              'threatEntryTypes': ['URL'],
              'threatEntries': [{'url': uri.toString()}],
            },
          },
        );
        final matches = respuesta.data is Map ? (respuesta.data as Map)['matches'] : null;
        remoto = matches is List && matches.isNotEmpty
            ? 'Safe Browsing devolvió ${matches.length} coincidencia(s).'
            : 'Safe Browsing no devolvió coincidencias. No es una garantía.';
      } catch (_) {
        remoto = 'Safe Browsing no respondió. No invento el veredicto.';
      }
    }
    String cabeceras = '';
    try {
      final sitio = await s.dio.get<dynamic>(uri.toString(), options: Options(validateStatus: (c) => c != null && c < 500));
      final h = sitio.headers.map;
      final tiene = ['strict-transport-security', 'content-security-policy', 'x-content-type-options'];
      cabeceras = tiene.map((c) => '$c: ${h.containsKey(c) ? 'sí' : 'no'}').join('\n');
      cabeceras = 'HTTP ${sitio.statusCode}.\n$cabeceras';
    } catch (_) {
      cabeceras = 'No pude abrir el sitio para ver cabeceras.';
    }
    final extra = local.isEmpty ? 'No vi indicios locales obvios.' : local.map((e) => e.motivo).join('\n');
    return _bien('Enlace', '$extra\n$remoto\n$cabeceras');
  }
}

class _Virus extends Herramienta {
  @override
  String get nombre => 'virustotal';
  @override
  String get descripcion => 'Consulta VirusTotal por el hash de un archivo que usted elija. No sube el archivo. Hace falta su clave.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final clave = await ClavesServicio.leer('virustotal');
    if (clave.isEmpty) return _mal('VirusTotal', 'Falta la clave. Escríbala en Ajustes. No subo archivos.');
    return _bien('VirusTotal', 'Elija el archivo desde Archivos de Aura o compártalo. El hash se calcula en el teléfono. Esta versión consulta el hash si usted pega el SHA-256 en «revisar hash».', acciones: [
      AccionTarjeta.pantalla('Abrir ajustes', 'ajustes'),
    ]);
  }
}

class _Puertos extends Herramienta {
  @override
  String get nombre => 'puertos';
  @override
  String get descripcion => 'Prueba unos puertos en una IP privada de su red, con aviso y confirmación. No escanea internet.';
  @override
  List<Parametro> get parametros => const [Parametro('ip', 'string', 'IP privada', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ip = args.texto('ip') ?? '';
    if (!esIpPrivada(ip)) return _mal('Puertos', 'Solo pruebo direcciones privadas de su red (10.x, 172.16-31 o 192.168).');
    final ok = await ctx.confirmar('Puertos', 'Probaré los puertos 22, 80, 443 y 8080 en $ip. Es su red. No es un ataque a terceros.');
    if (!ok) return _mal('Puertos', 'Cancelado.');
    const puertos = [22, 80, 443, 8080];
    final abiertos = <int>[];
    for (final puerto in puertos) {
      try {
        final socket = await Socket.connect(ip, puerto, timeout: const Duration(milliseconds: 400));
        abiertos.add(puerto);
        await socket.close();
      } catch (_) {}
    }
    return _bien('Puertos', abiertos.isEmpty ? 'Ninguno de esos cuatro aceptó conexión.' : 'Aceptaron conexión: ${abiertos.join(', ')}.');
  }
}

class _Cve extends Herramienta {
  _Cve(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'cve';
  @override
  String get descripcion => 'Trae avisos recientes del NVD. El texto oficial está en inglés.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final respuesta = await s.dio.get<dynamic>('https://services.nvd.nist.gov/rest/json/cves/2.0', queryParameters: {'resultsPerPage': 5});
      final vulns = respuesta.data is Map ? (respuesta.data as Map)['vulnerabilities'] : null;
      if (vulns is! List || vulns.isEmpty) return _mal('CVE', 'El NVD no devolvió avisos. No invento vulnerabilidades.');
      final lineas = <String>[];
      for (final item in vulns.take(5)) {
        if (item is! Map) continue;
        final cve = item['cve'];
        if (cve is! Map) continue;
        final id = cve['id'] ?? '';
        final desc = cve['descriptions'];
        String texto = '';
        if (desc is List) {
          final en = desc.cast<Map>().where((d) => d['lang'] == 'en').map((d) => d['value']).firstOrNull;
          texto = en?.toString() ?? '';
        }
        lineas.add('$id\n${texto.length > 220 ? texto.substring(0, 220) : texto}');
      }
      return _bien('CVE', 'Texto del NVD en inglés. No lo traduje.\n\n${lineas.join('\n\n')}');
    } catch (_) {
      return _mal('CVE', 'El NVD no respondió.');
    }
  }
}

class _Caida extends Herramienta {
  _Caida(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'caida';
  @override
  String get descripcion => 'Observa el acelerómetro unos segundos con la app abierta. No es un detector médico.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final dato = await s.nativo.puente('vigilarCaida');
      final mag = dato['magnitud'];
      final numero = mag is num ? mag.toDouble() : 0.0;
      return _bien('Caída', textoCaida(dato['caida'] == true, numero));
    } on NativoException catch (e) {
      return _mal('Caída', e.mensaje);
    }
  }
}

class _Brujula extends Herramienta {
  _Brujula(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'brujula';
  @override
  String get descripcion => 'Lee brújula, presión y altitud estimada si los sensores responden.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final dato = await s.nativo.puente('lecturaSensores');
    if (dato['motivo'] != null && dato['grados'] == null && dato['presionHpa'] == null) {
      return _mal('Sensores', '${dato['motivo']}');
    }
    return _bien('Sensores', 'Grados: ${dato['grados'] ?? 'sin lectura'}\nPresión hPa: ${dato['presionHpa'] ?? 'sin lectura'}\nAltitud estimada m: ${dato['altitudMetros'] ?? 'sin lectura'}\n${dato['aviso'] ?? ''}');
  }
}

class _Pasos extends Herramienta {
  _Pasos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'pasos';
  @override
  String get descripcion => 'Lee el contador de pasos desde el último arranque, si el sensor existe.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final dato = await s.nativo.puente('pasos');
    if (dato['pasos'] == null) return _mal('Pasos', '${dato['motivo']}');
    return _bien('Pasos', '${dato['pasos']} pasos.\n${dato['aviso']}');
  }
}

class _Decibeles extends Herramienta {
  _Decibeles(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'decibeles';
  @override
  String get descripcion => 'Mide un instante de amplitud del micrófono. No está calibrado.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      await s.nativo.pedirPermiso('microfono');
      final dato = await s.nativo.puente('sonometro');
      if (dato['db'] == null) return _mal('Sonido', '${dato['motivo']}');
      return _bien('Sonido', '${dato['db']} dBFS aproximados.\n${dato['aviso']}');
    } on NativoException catch (e) {
      return _mal('Sonido', e.mensaje);
    }
  }
}

class _Cercanos extends Herramienta {
  _Cercanos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'lugares_cercanos';
  @override
  String get descripcion => 'Busca farmacias, bancos o restaurantes cercanos en OpenStreetMap. La ubicación es aproximada.';
  @override
  List<Parametro> get parametros => const [Parametro('tipo', 'string', 'farmacia, banco o restaurante')];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tipo = (args.texto('tipo') ?? 'farmacia').toLowerCase();
    final amenity = tipo.contains('banco') ? 'bank' : tipo.contains('restaur') ? 'restaurant' : 'pharmacy';
    try {
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 10)));
      final consulta = '[out:json];node["amenity"="$amenity"](around:1500,${pos.latitude},${pos.longitude});out 8;';
      final respuesta = await s.dio.post<dynamic>('https://overpass-api.de/api/interpreter', data: consulta, options: Options(contentType: 'text/plain'));
      final elementos = respuesta.data is Map ? (respuesta.data as Map)['elements'] : null;
      if (elementos is! List || elementos.isEmpty) return _bien('Cerca', 'OpenStreetMap no devolvió $tipo en 1,5 km. No invento locales.');
      final lineas = [
        for (final e in elementos.take(8))
          if (e is Map) '${(e['tags'] as Map?)?['name'] ?? 'sin nombre'}',
      ];
      return _bien('Cerca', 'Precisión de su posición: ${pos.accuracy.round()} m.\n${lineas.join('\n')}');
    } catch (_) {
      return _mal('Cerca', 'No obtuve la posición o OpenStreetMap no respondió.');
    }
  }
}

class _Direccion extends Herramienta {
  _Direccion(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'direccion';
  @override
  String get descripcion => 'Traduce la ubicación aproximada a una dirección con Nominatim, si responde.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 10)));
      final respuesta = await s.dio.get<dynamic>(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {'lat': pos.latitude, 'lon': pos.longitude, 'format': 'json'},
        options: Options(headers: {'User-Agent': 'AuraAsistente/1.5'}),
      );
      final display = respuesta.data is Map ? (respuesta.data as Map)['display_name'] : null;
      if (display == null) return _mal('Dirección', 'Nominatim no devolvió una dirección. No la invento.');
      return _bien('Dirección', '$display\nPrecisión aproximada: ${pos.accuracy.round()} metros.');
    } catch (_) {
      return _mal('Dirección', 'No obtuve la posición o Nominatim no respondió.');
    }
  }
}

class _Llegada extends Herramienta {
  _Llegada(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'aviso_llegada';
  @override
  String get descripcion => 'Al abrir Aura, avisa si está cerca de un lugar guardado. No vigila en segundo plano.';
  @override
  List<Parametro> get parametros => const [Parametro('nombre', 'string', 'Lugar guardado', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = (args.texto('nombre') ?? '').toLowerCase();
    final lugares = await s.db.listarLugares();
    final coinciden = lugares.where((l) => l.nombre.toLowerCase().contains(nombre)).toList();
    if (coinciden.length != 1) return _mal('Llegada', 'Dígame un lugar guardado, uno solo.');
    try {
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 10)));
      final metros = distanciaMetros(pos.latitude, pos.longitude, coinciden.first.latitud, coinciden.first.longitud);
      final cerca = metros < max(pos.accuracy, 200);
      return _bien(
        'Llegada',
        cerca
            ? 'Está a unos ${metros.round()} m de ${coinciden.first.nombre}. No vigilo con la app cerrada.'
            : 'Aún está a ${describirDistancia(metros)} de ${coinciden.first.nombre}. Vuelva a preguntar al abrir Aura. No hay geovalla en segundo plano.',
      );
    } catch (_) {
      return _mal('Llegada', 'No obtuve la posición.');
    }
  }
}

class _CompartirUbicacion extends Herramienta {
  _CompartirUbicacion(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'compartir_ubicacion';
  @override
  String get descripcion => 'Envía una vez la ubicación aproximada por SMS, con confirmación. No hay seguimiento en vivo.';
  @override
  List<Parametro> get parametros => const [Parametro('telefono', 'string', 'Destino', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final telefono = args.texto('telefono');
    if (telefono == null) return _mal('Ubicación', 'Dígame el número.');
    try {
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 10)));
      final texto = 'Mi ubicación aproximada: ${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)} (precisión ${pos.accuracy.round()} m). Enviada desde Aura a petición mía.';
      final ok = await ctx.confirmar('Enviar ubicación', 'Enviaré un SMS a $telefono:\n$texto');
      if (!ok) return _mal('Ubicación', 'Cancelado.');
      await s.nativo.enviarSms(telefono, texto);
      return _bien('Ubicación', 'Envié un solo SMS. No sigo compartiendo.');
    } on NativoException catch (e) {
      return _mal('Ubicación', e.mensaje);
    } catch (_) {
      return _mal('Ubicación', 'No obtuve la posición. No envié el SMS.');
    }
  }
}

class _VisionGemini extends Herramienta {
  _VisionGemini(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'que_es_esto';
  @override
  String get descripcion => 'Describe una foto con Gemini si hay clave, tras confirmación. Si no hay clave, no inventa la escena.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    if (!ctx.ajustes.tieneGemini) return _mal('Visión', 'Falta la clave de Gemini. No describo la escena.');
    final ok = await ctx.confirmar('Enviar foto', 'La foto saldrá del teléfono hacia Gemini. No la publico.');
    if (!ok) return _mal('Visión', 'Cancelado.');
    final archivo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70);
    if (archivo == null) return _mal('Visión', 'No hay foto.');
    final bytes = await archivo.readAsBytes();
    final texto = await _gemini(s, ctx.ajustes, 'Describe en español, con prudencia, lo que se ve. Si no estás seguro, dilo. No inventes marcas ni texto ilegible.', imagen: bytes, modelo: ctx.ajustes.modeloVision);
    if (texto == null || texto.isEmpty) return _mal('Visión', 'Gemini no devolvió una descripción. No invento la escena.');
    return _bien('Visión', texto);
  }
}

class _MateFoto extends Herramienta {
  _MateFoto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'mate_foto';
  @override
  String get descripcion => 'Lee una expresión de una foto con OCR y la calcula. Si el OCR no ve números, no inventa el resultado.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final archivo = await ImagePicker().pickImage(source: ImageSource.camera);
    if (archivo == null) return _mal('Foto', 'No hay foto.');
    final lector = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final resultado = await lector.processImage(InputImage.fromFilePath(archivo.path));
      final expresion = resultado.text.replaceAll(RegExp(r'[^0-9+\-*/().]'), '');
      final calculo = calcularExpresion(expresion);
      if (calculo == null) return _mal('Foto', 'El OCR leyó «${resultado.text}» y no es una cuenta que yo pueda resolver. No invento el número.');
      return _bien('Foto', 'Leí «${resultado.text}».\nResultado: ${calculo.texto}.');
    } finally {
      await lector.close();
    }
  }
}

class _Recibo extends Herramienta {
  _Recibo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'recibo';
  @override
  String get descripcion => 'Lee un monto en una foto y, si usted confirma, lo anota como gasto. Si no hay monto, no anota nada.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final archivo = await ImagePicker().pickImage(source: ImageSource.camera);
    if (archivo == null) return _mal('Recibo', 'No hay foto.');
    final lector = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final resultado = await lector.processImage(InputImage.fromFilePath(archivo.path));
      final monto = montoEnTexto(resultado.text);
      if (monto == null) return _mal('Recibo', 'No vi un monto con centavos en el texto. No anoté un gasto.\n${resultado.text}');
      final ok = await ctx.confirmar('Gasto', 'Anotaré $monto como gasto en dólares, porque no sé la moneda si el ticket no lo dice claro. ¿Sigo?');
      if (!ok) return _mal('Recibo', 'No anoté el gasto.');
      await s.db.registrarGasto(GastosCompanion.insert(
        monto: monto,
        moneda: 'USD',
        descripcion: 'Recibo leído por OCR',
        categoria: 'otro',
        fecha: DateTime.now(),
      ));
      return _bien('Recibo', 'Anoté $monto USD. Revise la moneda: el OCR no siempre la lee.');
    } finally {
      await lector.close();
    }
  }
}

class _TraducirFoto extends Herramienta {
  _TraducirFoto(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'traducir_foto';
  @override
  String get descripcion => 'Lee el texto de una foto y lo traduce en el teléfono. No es una capa sobre la cámara en vivo.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final archivo = await ImagePicker().pickImage(source: ImageSource.camera);
    if (archivo == null) return _mal('Traducción', 'No hay foto.');
    final lector = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final resultado = await lector.processImage(InputImage.fromFilePath(archivo.path));
      if (resultado.text.trim().isEmpty) return _mal('Traducción', 'No leí texto. No traduzco una escena vacía.');
      final traductor = OnDeviceTranslator(sourceLanguage: TranslateLanguage.english, targetLanguage: TranslateLanguage.spanish);
      try {
        final traduccion = await traductor.translateText(resultado.text);
        return _bien('Traducción', 'Texto leído:\n${resultado.text}\n\nTraducción al español (si el original no era inglés, puede salir mal):\n$traduccion\nNo es una capa en vivo sobre la cámara.');
      } finally {
        await traductor.close();
      }
    } finally {
      await lector.close();
    }
  }
}

class _Qr extends Herramienta {
  @override
  String get nombre => 'generar_qr';
  @override
  String get descripcion => 'Arma el contenido de un QR de texto, Wi-Fi o contacto y abre la pantalla que lo dibuja.';
  @override
  List<Parametro> get parametros => const [
        Parametro('tipo', 'string', 'texto, wifi o contacto'),
        Parametro('texto', 'string', 'Contenido o SSID'),
        Parametro('clave', 'string', 'Clave Wi-Fi o teléfono'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tipo = (args.texto('tipo') ?? 'texto').toLowerCase();
    final texto = args.texto('texto') ?? '';
    final clave = args.texto('clave') ?? '';
    final carga = tipo == 'wifi'
        ? cargaQrWifi(ssid: texto, clave: clave)
        : tipo == 'contacto'
            ? cargaQrContacto(nombre: texto, telefono: clave)
            : cargaQrTexto(texto);
    if (carga.trim().isEmpty) return _mal('QR', 'No hay contenido.');
    CargaQr.ultima = carga;
    return _bien('QR', carga, acciones: [AccionTarjeta.pantalla('Ver código', 'qr_generar')]);
  }
}

class CargaQr {
  static String ultima = '';
}

class _Respaldo extends Herramienta {
  _Respaldo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'respaldo';
  @override
  String get descripcion => 'Exporta notas cifradas a un archivo y abre la hoja de compartir. Restaurar lee un archivo que usted elija.';
  @override
  List<Parametro> get parametros => const [Parametro('accion', 'string', 'exportar')];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('Respaldo', 'Cifraré las notas y abriré la hoja de compartir. Usted elige si lo guarda en Drive. Aura no tiene sesión de Drive.');
    if (!ok) return _mal('Respaldo', 'Cancelado.');
    final cifrado = CifradoMemoria(AlmacenClaveSeguro(const FlutterSecureStorage()));
    final notas = await s.db.ultimasNotas(limite: 200);
    final plano = jsonEncode([
      for (final n in notas) {'titulo': n.titulo, 'contenido': n.contenido},
    ]);
    final paquete = await cifrado.cifrar(plano);
    final archivo = File('${Directory.systemTemp.path}/aura-notas.txt');
    await archivo.writeAsString(paquete);
    await SharePlus.instance.share(ShareParams(files: [XFile(archivo.path)], title: 'Respaldo de Aura'));
    return _bien('Respaldo', 'El archivo está cifrado con la clave de este teléfono. En otro teléfono no se abre. $avisoNoPublica');
  }
}

class _Respirar extends Herramienta {
  @override
  String get nombre => 'respirar';
  @override
  String get descripcion => 'Abre una guía de respiración 4-4-6. El tiempo es el de la pantalla.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    await ctx.navegar('respirar');
    return _bien('Respiración', 'Inspire 4, sostenga 4, suelte 6. El ritmo lo marca la pantalla, no un sensor.');
  }
}

class _Animo extends Herramienta {
  _Animo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'animo';
  @override
  String get descripcion => 'Anota un ánimo del 1 al 5 y muestra el promedio de lo guardado. No inventa una tendencia.';
  @override
  List<Parametro> get parametros => const [
        Parametro('valor', 'integer', 'De 1 a 5'),
        Parametro('nota', 'string', 'Nota opcional'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final valor = args.entero('valor');
    if (valor != null) {
      if (valor < 1 || valor > 5) return _mal('Ánimo', 'Use un número del 1 al 5.');
      await s.db.anotarAnimo(valor, args.texto('nota'));
    }
    final lista = await s.db.listarAnimos();
    if (lista.isEmpty) return _bien('Ánimo', 'No hay registros.');
    final promedio = lista.map((a) => a.valor).reduce((a, b) => a + b) / lista.length;
    return _bien('Ánimo', 'Registros: ${lista.length}. Promedio: ${promedio.toStringAsFixed(1)}. Es la media de lo que usted anotó, no un diagnóstico.');
  }
}

class _Bienestar extends Herramienta {
  _Bienestar(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'bienestar';
  @override
  String get descripcion => 'Crea un recordatorio de agua, medicina o pausa. Usa el mismo sistema de avisos.';
  @override
  List<Parametro> get parametros => const [
        Parametro('tipo', 'string', 'agua, medicina o pausa', requerido: true),
        Parametro('minutos', 'integer', 'Dentro de cuántos minutos', requerido: true),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tipo = (args.texto('tipo') ?? '').toLowerCase();
    final minutos = args.entero('minutos');
    if (minutos == null || minutos < 1) return _mal('Aviso', 'Dígame los minutos.');
    final etiqueta = tipo.contains('med') ? 'Medicina' : tipo.contains('pausa') ? 'Pausa' : 'Agua';
    final cuando = DateTime.now().add(Duration(minutes: minutos));
    await s.db.crearRecordatorio('$etiqueta: toca el aviso que pidió.', cuando, false);
    return _bien(etiqueta, 'Dejé un recordatorio de $etiqueta para dentro de $minutos minutos. Si faltan alarmas exactas, puede atrasarse.');
  }
}

class _Rss extends Herramienta {
  _Rss(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'rss';
  @override
  String get descripcion => 'Lee títulos de un RSS público de tecnología. No resume si no hay clave de Gemini.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final respuesta = await s.dio.get<String>('https://hnrss.org/frontpage', options: Options(responseType: ResponseType.plain));
      final cuerpo = respuesta.data ?? '';
      final titulos = RegExp(r'<title>([^<]+)</title>').allMatches(cuerpo).map((m) => m.group(1)!).skip(1).take(8).toList();
      if (titulos.isEmpty) return _mal('RSS', 'El feed no trajo títulos.');
      return _bien('RSS', 'Títulos de Hacker News, sin resumir:\n${titulos.join('\n')}');
    } catch (_) {
      return _mal('RSS', 'No pude leer el feed.');
    }
  }
}

class _Definicion extends Herramienta {
  _Definicion(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'definicion';
  @override
  String get descripcion => 'Busca una definición en el Wikcionario en español.';
  @override
  List<Parametro> get parametros => const [Parametro('palabra', 'string', 'Palabra', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final palabra = args.texto('palabra');
    if (palabra == null) return _mal('Definición', 'Dígame la palabra.');
    try {
      final respuesta = await s.dio.get<dynamic>(
        'https://es.wiktionary.org/w/api.php',
        queryParameters: {
          'action': 'query',
          'prop': 'extracts',
          'explaintext': 1,
          'titles': palabra,
          'format': 'json',
        },
      );
      final pages = ((respuesta.data as Map)['query'] as Map)['pages'] as Map;
      final pagina = pages.values.first;
      if (pagina is! Map || pagina['missing'] != null) return _mal('Definición', 'El Wikcionario no tiene «$palabra».');
      final extracto = pagina['extract']?.toString() ?? '';
      final corto = extracto.length > 700 ? extracto.substring(0, 700) : extracto;
      return _bien('Definición', corto.isEmpty ? 'La página existe pero no trajo extracto.' : corto);
    } catch (_) {
      return _mal('Definición', 'El Wikcionario no respondió.');
    }
  }
}

class _Alimento extends Herramienta {
  _Alimento(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'alimento';
  @override
  String get descripcion => 'Consulta Open Food Facts por código de barras. Muestra ingredientes si vienen.';
  @override
  List<Parametro> get parametros => const [Parametro('codigo', 'string', 'Código de barras', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final codigo = (args.texto('codigo') ?? '').replaceAll(RegExp(r'\D'), '');
    if (codigo.length < 8) return _mal('Alimento', 'El código es demasiado corto.');
    try {
      final respuesta = await s.dio.get<dynamic>('https://world.openfoodfacts.org/api/v2/product/$codigo.json');
      final producto = respuesta.data is Map ? (respuesta.data as Map)['product'] : null;
      if (producto is! Map) return _mal('Alimento', 'Open Food Facts no tiene ese código. No invento ingredientes.');
      final nombre = producto['product_name'] ?? 'sin nombre';
      final ingredientes = producto['ingredients_text_es'] ?? producto['ingredients_text'] ?? 'sin lista de ingredientes';
      return _bien('Alimento', '$nombre\n$ingredientes');
    } catch (_) {
      return _mal('Alimento', 'Open Food Facts no respondió.');
    }
  }
}

class _Telegram extends Herramienta {
  _Telegram(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'telegram';
  @override
  String get descripcion => 'Envía un mensaje con el bot cuyo token usted guardó. Pide confirmación. No publica en redes abiertas.';
  @override
  List<Parametro> get parametros => const [
        Parametro('chat', 'string', 'Identificador del chat', requerido: true),
        Parametro('texto', 'string', 'Mensaje', requerido: true),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final token = await ClavesServicio.leer('telegram');
    if (token.isEmpty) return _mal('Telegram', 'Falta el token del bot en Ajustes.');
    final chat = args.texto('chat');
    final texto = args.texto('texto');
    if (chat == null || texto == null) return _mal('Telegram', 'Hacen falta chat y texto.');
    final ok = await ctx.confirmar('Telegram', 'Enviaré al chat $chat:\n$texto');
    if (!ok) return _mal('Telegram', 'Cancelado.');
    try {
      final respuesta = await s.dio.post<dynamic>('https://api.telegram.org/bot$token/sendMessage', data: {'chat_id': chat, 'text': texto});
      final bien = respuesta.data is Map && (respuesta.data as Map)['ok'] == true;
      if (!bien) return _mal('Telegram', 'Telegram no aceptó el envío. ${respuesta.data}');
      return _bien('Telegram', 'Telegram aceptó el mensaje.');
    } catch (_) {
      return _mal('Telegram', 'No hubo respuesta de Telegram.');
    }
  }
}

class _Webhook extends Herramienta {
  _Webhook(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'webhook';
  @override
  String get descripcion => 'Hace un POST JSON a la URL que usted guardó, con confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Cuerpo de texto', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final guardada = await ClavesServicio.leer('webhook');
    final uri = enlaceHttp(guardada);
    if (uri == null) return _mal('Webhook', 'Falta una URL http o https en Ajustes.');
    final texto = args.texto('texto') ?? '';
    final ok = await ctx.confirmar('Webhook', 'Enviaré un POST a ${uri.host} con este texto:\n$texto');
    if (!ok) return _mal('Webhook', 'Cancelado.');
    try {
      final respuesta = await s.dio.post<dynamic>(uri.toString(), data: {'texto': texto, 'origen': 'aura'});
      return _bien('Webhook', 'El servidor respondió ${respuesta.statusCode}.');
    } catch (_) {
      return _mal('Webhook', 'El servidor no respondió. No finjo que llegó.');
    }
  }
}

class _Casa extends Herramienta {
  _Casa(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'casa';
  @override
  String get descripcion => 'Llama a Home Assistant si usted guardó URL y token. Encender algo pide confirmación. No hay infrarrojo.';
  @override
  List<Parametro> get parametros => const [
        Parametro('dominio', 'string', 'Por ejemplo light'),
        Parametro('servicio', 'string', 'Por ejemplo turn_on'),
        Parametro('entity', 'string', 'entity_id'),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final base = enlaceHttp(await ClavesServicio.leer('hass_url'));
    final token = await ClavesServicio.leer('hass_token');
    if (base == null || token.isEmpty) return _mal('Casa', 'Faltan la URL y el token de Home Assistant en Ajustes. El infrarrojo no está: este teléfono no trae un emisor que Aura pueda usar.');
    final dominio = args.texto('dominio');
    final servicio = args.texto('servicio');
    final entity = args.texto('entity');
    if (dominio == null || servicio == null) {
      try {
        final respuesta = await s.dio.get<dynamic>('${base.origin}/api/states', options: Options(headers: {'Authorization': 'Bearer $token'}));
        final data = respuesta.data;
        if (data is! List) return _mal('Casa', 'Home Assistant no devolvió estados.');
        final nombres = data.take(12).map((e) => e is Map ? e['entity_id'] : null).whereType<String>().join('\n');
        return _bien('Casa', nombres.isEmpty ? 'No hay entidades.' : nombres);
      } catch (_) {
        return _mal('Casa', 'No llegué a Home Assistant.');
      }
    }
    final ok = await ctx.confirmar('Casa', 'Llamaré a $dominio.$servicio ${entity ?? ''}.');
    if (!ok) return _mal('Casa', 'Cancelado.');
    try {
      final respuesta = await s.dio.post<dynamic>(
        '${base.origin}/api/services/$dominio/$servicio',
        data: {'entity_id': ?entity},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return _bien('Casa', 'Home Assistant respondió ${respuesta.statusCode}.');
    } catch (_) {
      return _mal('Casa', 'El servicio no respondió.');
    }
  }
}

class _Github extends Herramienta {
  _Github(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'github';
  @override
  String get descripcion => 'Lee el usuario de GitHub con el token guardado. Escribir un archivo pide confirmación.';
  @override
  List<Parametro> get parametros => const [
        Parametro('repo', 'string', 'dueno/repo'),
        Parametro('ruta', 'string', 'Ruta del archivo'),
        Parametro('contenido', 'string', 'Si viene, se escribe con confirmación'),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final token = await ClavesServicio.leer('github');
    if (token.isEmpty) return _mal('GitHub', 'Falta el token en Ajustes.');
    final opciones = Options(headers: {'Authorization': 'Bearer $token', 'Accept': 'application/vnd.github+json'});
    final repo = args.texto('repo');
    final ruta = args.texto('ruta');
    final contenido = args.texto('contenido');
    try {
      if (repo == null) {
        final yo = await s.dio.get<dynamic>('https://api.github.com/user', options: opciones);
        final login = yo.data is Map ? (yo.data as Map)['login'] : null;
        return _bien('GitHub', login == null ? 'GitHub no dijo el usuario.' : 'Sesión de $login. No escribí nada.');
      }
      if (ruta == null) return _mal('GitHub', 'Falta la ruta.');
      if (contenido != null) {
        final ok = await ctx.confirmar('GitHub', 'Escribiré $ruta en $repo.');
        if (!ok) return _mal('GitHub', 'Cancelado.');
        String? sha;
        try {
          final previo = await s.dio.get<dynamic>('https://api.github.com/repos/$repo/contents/$ruta', options: opciones);
          sha = previo.data is Map ? (previo.data as Map)['sha']?.toString() : null;
        } catch (_) {}
        await s.dio.put<dynamic>(
          'https://api.github.com/repos/$repo/contents/$ruta',
          data: {
            'message': 'Aura: actualización confirmada',
            'content': base64Encode(utf8.encode(contenido)),
            'sha': ?sha,
          },
          options: opciones,
        );
        return _bien('GitHub', 'GitHub aceptó la escritura de $ruta.');
      }
      final archivo = await s.dio.get<dynamic>('https://api.github.com/repos/$repo/contents/$ruta', options: opciones);
      final encoded = archivo.data is Map ? (archivo.data as Map)['content']?.toString() : null;
      if (encoded == null) return _mal('GitHub', 'No llegó el contenido.');
      final claro = utf8.decode(base64Decode(encoded.replaceAll('\n', '')));
      final corto = claro.length > 800 ? claro.substring(0, 800) : claro;
      return _bien('GitHub', corto);
    } catch (_) {
      return _mal('GitHub', 'GitHub rechazó la llamada. Revise el token y el repositorio.');
    }
  }
}

class _Youtube extends Herramienta {
  _Youtube(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'youtube';
  @override
  String get descripcion => 'Lee estadísticas de un canal si hay clave de API y el id del canal en Ajustes.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final clave = await ClavesServicio.leer('youtube');
    final canal = ctx.ajustes.canalYoutube.trim();
    if (clave.isEmpty || canal.isEmpty) return _mal('YouTube', 'Faltan la clave de API y el id del canal en Ajustes.');
    try {
      final respuesta = await s.dio.get<dynamic>(
        'https://www.googleapis.com/youtube/v3/channels',
        queryParameters: {'part': 'statistics,snippet', 'id': canal, 'key': clave},
      );
      final items = respuesta.data is Map ? (respuesta.data as Map)['items'] : null;
      if (items is! List || items.isEmpty) return _mal('YouTube', 'La API no devolvió ese canal.');
      final item = items.first as Map;
      final stats = item['statistics'] as Map? ?? {};
      final nombre = (item['snippet'] as Map?)?['title'] ?? canal;
      return _bien('YouTube', '$nombre\nSuscriptores: ${stats['subscriberCount'] ?? 'no informado'}\nVistas: ${stats['viewCount'] ?? 'no informado'}\nVideos: ${stats['videoCount'] ?? 'no informado'}');
    } catch (_) {
      return _mal('YouTube', 'La API de YouTube no respondió.');
    }
  }
}

class _Factura extends Herramienta {
  _Factura(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'factura_pdf';
  @override
  String get descripcion => 'Arma un PDF de presupuesto local. No es factura fiscal.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Trabajo', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = (args.texto('titulo') ?? '').toLowerCase();
    final trabajos = await s.db.listarTrabajos();
    final coinciden = trabajos.where((t) => t.titulo.toLowerCase().contains(titulo)).toList();
    if (coinciden.length != 1) return _mal('Factura', 'Dígame un trabajo guardado, uno solo.');
    final clientes = await s.db.listarClientes();
    final cliente = clientes.where((c) => c.id == coinciden.first.clienteId).map((c) => c.nombre).firstOrNull ?? 'cliente';
    final texto = textoPresupuesto(
      cliente: cliente,
      titulo: coinciden.first.titulo,
      monto: coinciden.first.monto,
      moneda: coinciden.first.moneda,
    );
    final ok = await ctx.confirmar('PDF', 'Crearé un PDF local. No es una factura fiscal y no se envía solo.');
    if (!ok) return _mal('Factura', 'Cancelado.');
    final bytes = construirPdf('Presupuesto', texto.split('\n'));
    final archivo = File('${Directory.systemTemp.path}/aura-presupuesto.pdf');
    await archivo.writeAsBytes(bytes);
    await SharePlus.instance.share(ShareParams(files: [XFile(archivo.path)]));
    return _bien('Factura', texto);
  }
}

class _Comision extends Herramienta {
  @override
  String get nombre => 'comision';
  @override
  String get descripcion => 'Calcula una comisión con el porcentaje que usted diga. No consulta Workana ni Payoneer.';
  @override
  List<Parametro> get parametros => const [
        Parametro('bruto', 'number', 'Monto', requerido: true),
        Parametro('porcentaje', 'number', 'Porcentaje de comisión', requerido: true),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final bruto = args.numero('bruto');
    final porcentaje = args.numero('porcentaje');
    if (bruto == null || porcentaje == null) return _mal('Comisión', 'Dígame el monto y el porcentaje.');
    final tarifa = calcularTarifa(bruto, porcentaje);
    if (tarifa == null) return _mal('Comisión', 'El porcentaje tiene que estar entre 0 y 80. No uso una tarifa de una plataforma.');
    return _bien('Comisión', 'Bruto ${tarifa.bruto}. Comisión ${tarifa.comision}. Neto ${tarifa.neto}. Es su porcentaje, no el de Workana.');
  }
}

class _Editorial extends Herramienta {
  _Editorial(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'editorial';
  @override
  String get descripcion => 'Guarda un guion con fecha en el teléfono. No lo publica.';
  @override
  List<Parametro> get parametros => const [
        Parametro('titulo', 'string', 'Título', requerido: true),
        Parametro('guion', 'string', 'Guion'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = args.texto('titulo');
    if (titulo == null) {
      final lista = await s.db.listarPiezas();
      if (lista.isEmpty) return _bien('Editorial', 'No hay piezas. No publiqué nada.');
      return _bien('Editorial', lista.map((p) => '${p.fecha.year}-${p.fecha.month}-${p.fecha.day} ${p.titulo}').join('\n'));
    }
    await s.db.guardarPieza(titulo, args.texto('guion') ?? '', DateTime.now());
    return _bien('Editorial', 'Guardé «$titulo». $avisoNoPublica');
  }
}

class _Miniatura extends Herramienta {
  @override
  String get nombre => 'miniatura';
  @override
  String get descripcion => 'No genera una imagen artística. Deja el título listo para un diseño que usted arme.';
  @override
  List<Parametro> get parametros => const [Parametro('titulo', 'string', 'Título', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final titulo = args.texto('titulo');
    if (titulo == null) return _mal('Miniatura', 'Dígame el título.');
    return _bien('Miniatura', 'No dibujé una miniatura. Título guardado para que usted lo diseñe:\n$titulo\n$avisoNoPublica');
  }
}

class _QuizNotas extends Herramienta {
  _QuizNotas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'quiz_notas';
  @override
  String get descripcion => 'Arma un hueco con una palabra de una nota suya. No inventa datos.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final notas = await s.db.ultimasNotas(limite: 20);
    for (final nota in notas) {
      final hueco = huecoDeNota(nota.contenido);
      if (hueco != null) return _bien('Quiz', 'De «${nota.titulo}»:\n$hueco');
    }
    return _mal('Quiz', 'Ninguna nota reciente tiene una frase bastante larga. No inventé una pregunta.');
  }
}

class _Idioma extends Herramienta {
  @override
  String get nombre => 'idioma';
  @override
  String get descripcion => 'Estima español o inglés por palabras frecuentes. Si no decide, lo dice.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Texto', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = args.texto('texto') ?? '';
    final idioma = detectarIdiomaSimple(texto);
    if (idioma == null) return _bien('Idioma', 'No pude decidir. No uso un modelo de identificación en esta versión.');
    return _bien('Idioma', idioma == 'es' ? 'Parece español, por las palabras frecuentes.' : 'Parece inglés, por las palabras frecuentes.');
  }
}

class _Corregir extends Herramienta {
  _Corregir(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'corregir';
  @override
  String get descripcion => 'Pide a Gemini una corrección si hay clave. Si no hay clave, no corrige.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Texto', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final texto = args.texto('texto');
    if (texto == null) return _mal('Corrección', 'No hay texto.');
    if (!ctx.ajustes.tieneGemini) return _mal('Corrección', 'Sin clave de Gemini no corrijo el estilo. No finjo una revisión.');
    final salida = await _gemini(s, ctx.ajustes, 'Corrige ortografía y estilo en el idioma del texto. Devuelve solo el texto corregido y, si cambiaste algo, una línea «Cambios:». Texto:\n$texto');
    if (salida == null || salida.isEmpty) return _mal('Corrección', 'Gemini no devolvió una corrección.');
    return _bien('Corrección', salida);
  }
}

class _MapaMental extends Herramienta {
  @override
  String get nombre => 'mapa_mental';
  @override
  String get descripcion => 'Ordena líneas sangradas en un esquema. No dibuja un gráfico inventado.';
  @override
  List<Parametro> get parametros => const [Parametro('texto', 'string', 'Líneas', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nodos = mapaDesdeLineas(args.texto('texto') ?? '');
    if (nodos.isEmpty) return _mal('Mapa', 'No hay líneas.');
    String pintar(List<NodoMapa> lista, int nivel) {
      final buffer = StringBuffer();
      for (final nodo in lista) {
        buffer.writeln('${'  ' * nivel}${nodo.texto}');
        buffer.write(pintar(nodo.hijos, nivel + 1));
      }
      return buffer.toString();
    }
    return _bien('Mapa', pintar(nodos, 0));
  }
}

class _ConvertirFormato extends Herramienta {
  @override
  String get nombre => 'convertir_formato';
  @override
  String get descripcion => 'Pasa texto a JSON bonito, CSV a JSON o Base64 y al revés.';
  @override
  List<Parametro> get parametros => const [
        Parametro('modo', 'string', 'json, csv o base64', requerido: true),
        Parametro('texto', 'string', 'Entrada', requerido: true),
        Parametro('inverso', 'boolean', 'true para decodificar base64'),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final modo = (args.texto('modo') ?? '').toLowerCase();
    final texto = args.texto('texto') ?? '';
    if (modo == 'json') {
      final bonito = bonitoJson(texto);
      if (bonito == null) return _mal('Formato', 'Eso no es JSON válido.');
      return _bien('Formato', bonito);
    }
    if (modo == 'csv') {
      final json = jsonDesdeCsv(texto);
      if (json == null) return _mal('Formato', 'Hace falta una fila de encabezado y otra de datos.');
      return _bien('Formato', json);
    }
    if (modo == 'base64') {
      if (args.booleano('inverso') == true) {
        final claro = textoDeBase64(texto);
        if (claro == null) return _mal('Formato', 'No es Base64 de un texto.');
        return _bien('Formato', claro);
      }
      return _bien('Formato', base64DeTexto(texto));
    }
    return _mal('Formato', 'Use json, csv o base64.');
  }
}

class _Bulo extends Herramienta {
  _Bulo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'bulo';
  @override
  String get descripcion => 'Busca la frase en Wikipedia y muestra la fuente. No declara si es verdad.';
  @override
  List<Parametro> get parametros => const [Parametro('frase', 'string', 'Afirmación', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final frase = args.texto('frase');
    if (frase == null) return _mal('Fuentes', 'Dígame la frase.');
    try {
      final respuesta = await s.dio.get<dynamic>(
        'https://es.wikipedia.org/w/api.php',
        queryParameters: {
          'action': 'query',
          'list': 'search',
          'srsearch': frase,
          'format': 'json',
          'srlimit': 3,
        },
      );
      final busca = ((respuesta.data as Map)['query'] as Map)['search'];
      if (busca is! List || busca.isEmpty) return _bien('Fuentes', 'Wikipedia en español no devolvió páginas. No digo si la frase es cierta.');
      final lineas = busca.map((e) => e is Map ? '${e['title']}: https://es.wikipedia.org/wiki/${Uri.encodeComponent('${e['title']}'.replaceAll(' ', '_'))}' : '').join('\n');
      return _bien('Fuentes', 'No verifico la frase. Estas páginas coinciden por palabras:\n$lineas');
    } catch (_) {
      return _mal('Fuentes', 'Wikipedia no respondió.');
    }
  }
}

class _Vecinos extends Herramienta {
  _Vecinos(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'vecinos_red';
  @override
  String get descripcion => 'Lee la tabla ARP del sistema, si Android la deja ver.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final lista = await s.nativo.puenteLista('vecinosArp');
      if (lista.isEmpty) return _bien('Red', 'Android no dejó ver vecinos ARP, o la tabla está vacía. No invento dispositivos.');
      return _bien('Red', lista.map((v) => '${v['ip']} ${v['mac']}').join('\n'));
    } on NativoException catch (e) {
      return _mal('Red', e.mensaje);
    }
  }
}

class _Atajo extends Herramienta {
  _Atajo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'atajo';
  @override
  String get descripcion => 'Guarda un enlace o paquete y lo abre después, con confirmación si sale de Aura.';
  @override
  List<Parametro> get parametros => const [
        Parametro('nombre', 'string', 'Nombre', requerido: true),
        Parametro('destino', 'string', 'URL o paquete'),
      ];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final nombre = args.texto('nombre');
    if (nombre == null) return _mal('Atajo', 'Dígame el nombre.');
    final destino = args.texto('destino');
    if (destino != null) {
      await s.db.guardarAtajo(nombre, destino);
      return _bien('Atajo', 'Guardé «$nombre».');
    }
    final lista = await s.db.listarAtajos();
    final coinciden = lista.where((a) => a.nombre.toLowerCase().contains(nombre.toLowerCase())).toList();
    if (coinciden.length != 1) return _mal('Atajo', 'No hay un solo atajo con ese nombre.');
    final uri = Uri.tryParse(coinciden.first.destino);
    if (uri == null || !uri.hasScheme) return _bien('Atajo', 'Destino guardado: ${coinciden.first.destino}');
    final ok = await ctx.confirmar('Abrir atajo', 'Abriré ${uri.host}.');
    if (!ok) return _mal('Atajo', 'Cancelado.');
    return _bien('Atajo', coinciden.first.destino, acciones: [AccionTarjeta.url('Abrir', uri.toString())]);
  }
}

class _ModeloTarea extends Herramienta {
  _ModeloTarea(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'modelo_tarea';
  @override
  String get descripcion => 'Dice qué modelo de Gemini se usa para visión. OpenRouter sigue siendo solo el respaldo.';
  @override
  List<Parametro> get parametros => const [Parametro('modelo', 'string', 'Id de modelo para visión')];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final modelo = args.texto('modelo');
    if (modelo == null) {
      return _bien('Modelo', 'Visión: ${ctx.ajustes.modeloVision}. Chat: ${ctx.ajustes.modeloGemini}. OpenRouter no se elige por tarea: solo entra si Gemini falla con 429, 408 o 5xx.');
    }
    return _bien('Modelo', 'Para usar «$modelo» en visión, escríbalo en Ajustes, campo modelo de visión. No lo cambié desde aquí para no guardar un id a medias.', acciones: [
      AccionTarjeta.pantalla('Abrir ajustes', 'ajustes'),
    ]);
  }
}

class _Workana extends Herramienta {
  @override
  String get nombre => 'workana';
  @override
  String get descripcion => 'Explica el aviso de notificaciones de Workana. No hay API oficial.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    return _bien('Workana', 'No hay una API de Workana en Aura. Si concede el acceso a notificaciones, un aviso cuyo paquete o título diga Workana genera una notificación de Aura con ese título. No entro a la cuenta.');
  }
}

class _Imposible extends Herramienta {
  _Imposible(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'limite_android';
  @override
  String get descripcion => 'Explica un límite real: Gemini Live, Whisper, micrófono ajeno, geovalla en segundo plano o Health Connect.';
  @override
  List<Parametro> get parametros => const [Parametro('tema', 'string', 'live, whisper, microfono, geovalla o salud')];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tema = (args.texto('tema') ?? '').toLowerCase();
    final texto = switch (tema) {
      'live' => 'No hay conversación de audio simultánea con Gemini. El micrófono lo usan Vosk o el reconocimiento del teléfono, no un canal duplex. No finjo esa llamada.',
      'whisper' => 'No incluí Whisper. El modelo pesa demasiado para este APK. La transcripción offline sigue siendo Vosk.',
      'microfono' => 'Android no deja saber qué otra app usa el micrófono o la cámara.',
      'geovalla' => 'No vigilo lugares con la app cerrada. Haría falta ubicación en segundo plano y no la pido.',
      'salud' => 'No leo Health Connect. Los pasos, si el sensor existe, son el contador desde el arranque.',
      _ => 'Dígame live, whisper, micrófono, geovalla o salud.',
    };
    if (tema == 'microfono') {
      final dato = await s.nativo.puente('usoAjeno');
      return _bien('Límite', '${dato['motivo']}');
    }
    return _bien('Límite', texto);
  }
}

class _Limpieza extends Herramienta {
  _Limpieza(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'limpieza';
  @override
  String get descripcion => 'Lista archivos grandes de la carpeta privada de Aura. Borrar uno pide confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('ruta', 'string', 'Si viene, se borra tras confirmar')];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ruta = args.texto('ruta');
    try {
      if (ruta != null) {
        final ok = await ctx.confirmar('Borrar archivo', 'Borraré un archivo de la carpeta privada de Aura:\n$ruta');
        if (!ok) return _mal('Limpieza', 'Cancelado.');
        final dato = await s.nativo.puente('borrarArchivoPrivado', {'ruta': ruta});
        return _bien('Limpieza', dato['hecho'] == true ? 'Lo borré.' : 'No se pudo borrar.');
      }
      final lista = await s.nativo.puenteLista('archivosGrandes');
      if (lista.isEmpty) return _bien('Limpieza', 'No hay archivos de más de 1 MB en la carpeta privada. No miro Descargas ni fotos de otras apps.');
      return _bien('Limpieza', lista.map((a) => '${a['nombre']}: ${a['bytes']} bytes\n${a['ruta']}').join('\n'));
    } on NativoException catch (e) {
      return _mal('Limpieza', e.mensaje);
    }
  }
}

class _Plan extends Herramienta {
  _Plan(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'plan_correccion';
  @override
  String get descripcion => 'Mide batería y almacenamiento y ofrece abrir el ajuste. El botón vuelve a medir.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final bateria = await s.nativo.bateria();
    final almacen = await s.nativo.puente('detalleAlmacen');
    final nivel = bateria['nivel'];
    final texto = 'Batería: $nivel %.\nCiclos: ${textoCiclos(bateria['ciclos'])}\n${avisoCarga80(nivel: nivel is num ? nivel.toInt() : 0, cargando: bateria['cargando'] == true) ?? ''}\nAlmacenamiento libre: ${almacen['bytesLibres']} de ${almacen['bytesTotales']} bytes.\n${almacen['aviso']}';
    return _bien('Plan', texto, acciones: [
      AccionTarjeta.abrirAjuste('Ajustes de batería', 'bateria'),
      AccionTarjeta.herramienta('Volver a medir', 'plan_correccion', {}),
    ]);
  }
}

class _UsoHistorico extends Herramienta {
  _UsoHistorico(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'uso_historico';
  @override
  String get descripcion => 'Guarda el uso de hoy y muestra los días en que Aura estuvo abierta. No inventa días sin medición.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final hoy = await s.nativo.usoHoy();
      final dia = DateTime.now();
      final clave = '${dia.year}-${dia.month.toString().padLeft(2, '0')}-${dia.day.toString().padLeft(2, '0')}';
      for (final fila in hoy) {
        final minutos = fila['minutos'];
        final paquete = fila['paquete']?.toString();
        if (paquete != null && minutos is num) {
          await s.db.guardarUso(clave, paquete, minutos.toInt());
        }
      }
      final desde = DateTime.now().subtract(const Duration(days: 7));
      final claveDesde = '${desde.year}-${desde.month.toString().padLeft(2, '0')}-${desde.day.toString().padLeft(2, '0')}';
      final historial = await s.db.usosDesde(claveDesde);
      if (historial.isEmpty) return _bien('Uso', 'Hoy no hubo datos de uso. Hace falta el permiso de acceso de uso.');
      final porDia = <String, int>{};
      for (final fila in historial) {
        porDia[fila.dia] = (porDia[fila.dia] ?? 0) + fila.minutos;
      }
      return _bien('Uso', porDia.entries.map((e) => '${e.key}: ${e.value} min en primer plano, sumados.').join('\n'));
    } on NativoException catch (e) {
      return _mal('Uso', e.mensaje);
    }
  }
}

class _PermisosApps extends Herramienta {
  _PermisosApps(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'permisos_apps';
  @override
  String get descripcion => 'Lista apps con icono que piden cámara, micrófono, ubicación o SMS. No ve todas las apps del sistema.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final lista = await s.nativo.puenteLista('permisosPeligrosos');
    if (lista.isEmpty) return _bien('Permisos', 'No vi apps visibles con esos permisos, o Android no dejó leerlos.');
    final texto = lista.take(20).map((a) => '${a['paquete']}: ${(a['permisos'] as List?)?.join(', ') ?? ''}').join('\n');
    return _bien('Permisos', 'Solo apps con icono de inicio. No es el listado completo del sistema.\n$texto');
  }
}

class _AlmacenDias extends Herramienta {
  _AlmacenDias(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'almacen_dias';
  @override
  String get descripcion => 'Estima días hasta llenar el almacenamiento solo si hay dos mediciones reales.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final dato = await s.nativo.puente('detalleAlmacen');
    final libres = dato['bytesLibres'];
    if (libres is! num) return _mal('Almacenamiento', 'Android no dijo cuánto queda libre.');
    await s.db.anotarAlmacen(libres.toInt());
    final mediciones = await s.db.ultimasMediciones();
    if (mediciones.length < 2) return _bien('Almacenamiento', 'Guardé esta medición. Hace falta otra más adelante para estimar días. No invento la fecha.');
    final reciente = mediciones[0];
    final anterior = mediciones[1];
    final dias = diasHastaLlenar(
      libresAntes: anterior.bytesLibres,
      antes: anterior.fecha,
      libresAhora: reciente.bytesLibres,
      ahora: reciente.fecha,
    );
    if (dias == null) return _bien('Almacenamiento', 'Entre las dos mediciones el espacio libre no bajó. No anuncio una fecha.');
    return _bien('Almacenamiento', 'Si el ritmo de estas dos mediciones siguiera, quedarían unos ${dias.toStringAsFixed(1)} días. Es una cuenta, no una predicción del sistema.');
  }
}

class _Ram extends Herramienta {
  _Ram(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'sugerir_ram';
  @override
  String get descripcion => 'Sugiere según la memoria que Android informa. No cierra apps.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final dato = await s.nativo.memoria();
    int? mb(Object? bytes) => bytes is num ? (bytes / (1024 * 1024)).round() : null;
    return _bien('Memoria', sugerenciaRam(libresMb: mb(dato['disponible']), totalMb: mb(dato['total']), baja: dato['bajaMemoria'] == true));
  }
}

class _Zip extends Herramienta {
  _Zip(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'zip_privado';
  @override
  String get descripcion => 'Comprime la carpeta privada de Aura y abre la hoja de compartir.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('ZIP', 'Comprimiré la carpeta privada de Aura, que puede incluir el modelo de voz. $avisoNoPublica');
    if (!ok) return _mal('ZIP', 'Cancelado.');
    final dato = await s.nativo.puente('comprimirPrivado');
    final ruta = dato['ruta']?.toString();
    if (ruta == null) return _mal('ZIP', 'No obtuve el archivo.');
    await SharePlus.instance.share(ShareParams(files: [XFile(ruta)]));
    return _bien('ZIP', 'El ZIP pesa ${dato['bytes']} bytes. No incluye Descargas del sistema.');
  }
}

class _Portapapeles extends Herramienta {
  _Portapapeles(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'portapapeles';
  @override
  String get descripcion => 'Muestra textos que Aura guardó al volver a primer plano. No lee el portapapeles en segundo plano.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final lista = await s.db.listarRecortes();
    if (lista.isEmpty) return _bien('Portapapeles', 'No hay recortes. Solo guardo texto cuando Aura vuelve a primer plano y el sistema deja leerlo.');
    return _bien('Portapapeles', lista.map((r) => r.texto).join('\n---\n'));
  }
}

class _CalidadTraduccion extends Herramienta {
  @override
  String get nombre => 'calidad_traduccion';
  @override
  String get descripcion => 'Compara un original y una traducción: si son iguales o la relación de largo. No puntúa estilo.';
  @override
  List<Parametro> get parametros => const [
        Parametro('original', 'string', 'Original', requerido: true),
        Parametro('traduccion', 'string', 'Traducción', requerido: true),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final original = args.texto('original');
    final traduccion = args.texto('traduccion');
    if (original == null || traduccion == null) return _mal('Traducción', 'Hacen falta los dos textos.');
    final calidad = compararTraduccion(original, traduccion);
    if (calidad.identicas) return _bien('Traducción', 'Los dos textos son iguales. No parece haber traducción.');
    return _bien('Traducción', 'La traducción mide ${calidad.relacion.toStringAsFixed(2)} veces el original. No es una nota de calidad humana.');
  }
}

class _PagoMovil extends Herramienta {
  _PagoMovil(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'pago_movil';
  @override
  String get descripcion => 'Si un aviso visible trae un monto, propone anotarlo. No lee el banco en segundo plano.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final lista = await s.nativo.notificacionesActivas();
    for (final n in lista) {
      final texto = '${n['titulo'] ?? ''} ${n['texto'] ?? ''}';
      final monto = montoEnTexto(texto);
      if (monto == null) continue;
      final ok = await ctx.confirmar('Movimiento', 'Vi $monto en un aviso de ${n['app']}. ¿Lo anoto como gasto en bolívares?');
      if (!ok) return _mal('Movimiento', 'No anoté nada.');
      await s.db.registrarGasto(GastosCompanion.insert(
        monto: monto,
        moneda: 'VES',
        descripcion: 'Aviso de ${n['app']}',
        categoria: 'otro',
        fecha: DateTime.now(),
      ));
      return _bien('Movimiento', 'Anoté $monto VES. Confirme en el banco: el aviso puede estar incompleto.');
    }
    return _bien('Movimiento', 'Ningún aviso visible trae un monto con centavos. No anoté un movimiento.');
  }
}

class _ImagenGemini extends Herramienta {
  _ImagenGemini(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'imagen';
  @override
  String get descripcion => 'Pide una imagen a Gemini. Si el modelo no devuelve bytes, no inventa un dibujo.';
  @override
  List<Parametro> get parametros => const [Parametro('prompt', 'string', 'Descripción', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final prompt = args.texto('prompt');
    if (prompt == null) return _mal('Imagen', 'Dígame qué quiere.');
    if (!ctx.ajustes.tieneGemini) return _mal('Imagen', 'Sin clave de Gemini no genero imágenes.');
    final texto = await _gemini(s, ctx.ajustes, prompt, modelo: ctx.ajustes.modeloVision);
    if (texto == null || texto.isEmpty) {
      return _mal('Imagen', 'El modelo no devolvió una imagen ni un texto. No dibujé nada.');
    }
    return _bien('Imagen', 'El modelo respondió con texto, no con un archivo de imagen:\n$texto');
  }
}

class _ResumirEnlace extends Herramienta {
  _ResumirEnlace(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'resumir_enlace';
  @override
  String get descripcion => 'Descarga el texto de una página o el título de un video de YouTube. Resume con Gemini solo si hay clave.';
  @override
  List<Parametro> get parametros => const [Parametro('url', 'string', 'https://…', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final uri = enlaceHttp(args.texto('url') ?? '');
    if (uri == null) return _mal('Enlace', 'Hace falta una URL http o https.');
    if (uri.host.contains('youtube.com') || uri.host.contains('youtu.be')) {
      try {
        final oembed = await s.dio.get<dynamic>('https://www.youtube.com/oembed', queryParameters: {'url': uri.toString(), 'format': 'json'});
        final titulo = oembed.data is Map ? (oembed.data as Map)['title'] : null;
        if (titulo == null) return _mal('YouTube', 'No obtuve el título. No resumí un video que no leí.');
        return _bien('YouTube', 'Título: $titulo.\nNo tengo la transcripción. No resumo un video que no leí.');
      } catch (_) {
        return _mal('YouTube', 'YouTube no dio el título.');
      }
    }
    try {
      final respuesta = await s.dio.get<String>(uri.toString(), options: Options(responseType: ResponseType.plain));
      final plano = (respuesta.data ?? '').replaceAll(RegExp(r'<script[\s\S]*?</script>', caseSensitive: false), ' ').replaceAll(RegExp(r'<[^>]+>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
      if (plano.length < 40) return _mal('Página', 'La página no dejó texto útil.');
      final recorte = plano.length > 4000 ? plano.substring(0, 4000) : plano;
      if (!ctx.ajustes.tieneGemini) return _bien('Página', 'Sin clave no resumo. Texto recortado:\n$recorte');
      final resumen = await _gemini(s, ctx.ajustes, 'Resume en español, en pocas frases, solo con este texto. Si falta información, dilo.\n$recorte');
      if (resumen == null || resumen.isEmpty) return _bien('Página', recorte);
      return _bien('Página', resumen);
    } catch (_) {
      return _mal('Página', 'No pude descargar la página.');
    }
  }
}

class _Codigo extends Herramienta {
  _Codigo(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'explicar_codigo';
  @override
  String get descripcion => 'Pide a Gemini que explique un fragmento. Sin clave, no explica.';
  @override
  List<Parametro> get parametros => const [Parametro('codigo', 'string', 'Fragmento', requerido: true)];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final codigo = args.texto('codigo');
    if (codigo == null) return _mal('Código', 'Pegue el fragmento.');
    if (!ctx.ajustes.tieneGemini) return _mal('Código', 'Sin clave de Gemini no explico código.');
    final texto = await _gemini(s, ctx.ajustes, 'Explica este código en español, de forma breve. No inventes funciones que no estén.\n$codigo');
    if (texto == null || texto.isEmpty) return _mal('Código', 'Gemini no respondió.');
    return _bien('Código', texto);
  }
}

class _Ideas extends Herramienta {
  _Ideas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'ideas_canal';
  @override
  String get descripcion => 'Pide ideas de video a Gemini si hay clave. Si no, no inventa tendencias.';
  @override
  List<Parametro> get parametros => const [Parametro('tema', 'string', 'Tema')];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tema = args.texto('tema') ?? 'inteligencia artificial y ciberseguridad';
    if (!ctx.ajustes.tieneGemini) return _mal('Ideas', 'Sin clave de Gemini no invento un radar de tendencias.');
    final texto = await _gemini(s, ctx.ajustes, 'Propón 5 títulos de video sobre $tema. Di que son ideas, no datos de audiencia. Español, breve.');
    if (texto == null || texto.isEmpty) return _mal('Ideas', 'Gemini no respondió.');
    return _bien('Ideas', texto);
  }
}

class _Plantilla extends Herramienta {
  @override
  String get nombre => 'plantilla_post';
  @override
  String get descripcion => 'Arma un borrador de guion o descripción. No lo publica.';
  @override
  List<Parametro> get parametros => const [
        Parametro('tipo', 'string', 'guion, descripcion o hashtags'),
        Parametro('tema', 'string', 'Tema', requerido: true),
      ];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final tema = args.texto('tema');
    if (tema == null) return _mal('Borrador', 'Dígame el tema.');
    final tipo = (args.texto('tipo') ?? 'guion').toLowerCase();
    final cuerpo = tipo.contains('hash')
        ? 'Hashtags para revisar, no para publicar solos:\n#$tema'
        : tipo.contains('desc')
            ? 'Descripción:\n$tema\n\nEscriba usted el cierre.'
            : 'Guion breve:\n1. Abrir con $tema.\n2. Un ejemplo concreto.\n3. Cerrar con una pregunta.';
    return _bien('Borrador', '$cuerpo\n$avisoNoPublica', acciones: [
      AccionTarjeta.herramienta('Compartir', 'compartir', {'texto': cuerpo}),
    ]);
  }
}

class _HashVirus extends Herramienta {
  _HashVirus(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'hash_virustotal';
  @override
  String get descripcion => 'Consulta VirusTotal con un hash SHA-256. No sube el archivo. Hace falta su clave y confirmación.';
  @override
  List<Parametro> get parametros => const [Parametro('hash', 'string', 'SHA-256', requerido: true)];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final clave = await ClavesServicio.leer('virustotal');
    if (clave.isEmpty) return _mal('VirusTotal', 'Falta la clave en Ajustes. No subo el archivo.');
    final hash = (args.texto('hash') ?? '').toLowerCase();
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(hash)) return _mal('VirusTotal', 'Hace falta un SHA-256 de 64 caracteres. No calculé un hash de un archivo que no elegí.');
    final ok = await ctx.confirmar('VirusTotal', 'Consultaré el hash. El archivo no sale del teléfono.');
    if (!ok) return _mal('VirusTotal', 'Cancelado.');
    try {
      final respuesta = await s.dio.get<dynamic>(
        'https://www.virustotal.com/api/v3/files/$hash',
        options: Options(headers: {'x-apikey': clave}, validateStatus: (c) => c != null && c < 500),
      );
      if (respuesta.statusCode == 404) return _bien('VirusTotal', 'Ese hash no está en VirusTotal. No es un veredicto de limpio.');
      final stats = (((respuesta.data as Map)['data'] as Map)['attributes'] as Map)['last_analysis_stats'];
      if (stats is! Map) return _mal('VirusTotal', 'La respuesta no trajo estadísticas. No invento un veredicto.');
      return _bien('VirusTotal', 'Maliciosos: ${stats['malicious'] ?? 0}. Sospechosos: ${stats['suspicious'] ?? 0}. Inofensivos: ${stats['harmless'] ?? 0}. Sin clasificar: ${stats['undetected'] ?? 0}.');
    } catch (_) {
      return _mal('VirusTotal', 'VirusTotal no respondió.');
    }
  }
}

class _Redimensionar extends Herramienta {
  @override
  String get nombre => 'redimensionar';
  @override
  String get descripcion => 'Reduce una foto que usted elige y abre la hoja de compartir. No quita el fondo.';
  @override
  List<Parametro> get parametros => const [];
  @override
  bool get sensible => true;
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final ok = await ctx.confirmar('Imagen', 'Elegirá una foto. La reduciré a 1280 px de ancho como máximo y abriré la hoja de compartir. No le quito el fondo.');
    if (!ok) return _mal('Imagen', 'Cancelado.');
    final archivo = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (archivo == null) return _mal('Imagen', 'No eligió foto.');
    final bytes = await File(archivo.path).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1280);
    final frame = await codec.getNextFrame();
    final ancho = frame.image.width;
    final datos = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    if (datos == null) return _mal('Imagen', 'No pude recodificar la foto.');
    final salida = File('${Directory.systemTemp.path}/aura-reducida.png');
    await salida.writeAsBytes(datos.buffer.asUint8List());
    await SharePlus.instance.share(ShareParams(files: [XFile(salida.path)]));
    return _bien('Imagen', 'La foto quedó en $ancho px de ancho. No quité el fondo. $avisoNoPublica');
  }
}

class _RedesCercanas extends Herramienta {
  _RedesCercanas(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'redes_wifi';
  @override
  String get descripcion => 'Cuenta redes del último escaneo si Android las entrega. No muestra los nombres.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    final dato = await s.nativo.puente('redesWifi');
    if (dato['cantidad'] == null) return _bien('Wi-Fi', '${dato['motivo'] ?? 'Android no entregó redes.'}');
    return _bien('Wi-Fi', 'Redes en el último escaneo: ${dato['cantidad']}. Sin cifrado aparente: ${dato['abiertas']}.\n${dato['aviso']}');
  }
}

class _Rastreadores extends Herramienta {
  _Rastreadores(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'rastreadores';
  @override
  String get descripcion => 'Mira nombres Bluetooth emparejados que suenan a localizador. Es una pista, no una detección.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      await s.nativo.pedirPermiso('bluetooth');
      final lista = await s.nativo.puenteLista('bluetoothEmparejados');
      final sospechosos = lista.where((d) {
        final nombre = '${d['nombre']}'.toLowerCase();
        return nombre.contains('tile') || nombre.contains('airtag') || nombre.contains('smarttag') || nombre.contains('tracker');
      }).toList();
      if (sospechosos.isEmpty) {
        return _bien('Rastreadores', 'Entre los emparejados no vi nombres típicos de localizador. No es un detector de rastreadores desconocidos.');
      }
      return _bien('Rastreadores', 'Pista, no una certeza:\n${sospechosos.map((d) => d['nombre']).join('\n')}');
    } on NativoException catch (e) {
      return _mal('Rastreadores', e.mensaje);
    }
  }
}

class _Distraccion extends Herramienta {
  _Distraccion(this.s);
  final ServiciosAura s;
  @override
  String get nombre => 'distraccion';
  @override
  String get descripcion => 'Señala apps con muchos minutos en primer plano hoy. No las bloquea.';
  @override
  List<Parametro> get parametros => const [];
  @override
  Future<ResultadoHerramienta> ejecutar(Map<String, dynamic> args, ContextoHerramienta ctx) async {
    try {
      final hoy = await s.nativo.usoHoy();
      final altas = hoy.where((f) => f['minutos'] is num && (f['minutos'] as num) >= 30).toList();
      if (altas.isEmpty) return _bien('Uso', 'Ninguna app visible lleva 30 minutos o más en primer plano hoy. No bloqueé ninguna.');
      final texto = altas.map((f) => '${f['paquete']}: ${f['minutos']} min').join('\n');
      return _bien('Uso', 'Estas apps llevan al menos 30 minutos hoy. No las bloqueé.\n$texto');
    } on NativoException catch (e) {
      return _mal('Uso', e.mensaje);
    }
  }
}
