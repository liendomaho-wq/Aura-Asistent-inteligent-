/// Modelo de tarjeta generativa: un tipo + datos que la UI convierte en widget.
/// Lo producen las herramientas locales o el modelo de IA (en JSON).
library;

/// Tipos de tarjeta que la UI sabe dibujar. Cualquier otro se muestra como texto.
class TiposTarjeta {
  TiposTarjeta._();
  static const texto = 'texto';
  static const hora = 'hora';
  static const bateria = 'bateria';
  static const salud = 'salud';
  static const clima = 'clima';
  static const notas = 'notas';
  static const recordatorio = 'recordatorio';
  static const calendario = 'calendario';
  static const control = 'control';
  static const comunicacion = 'comunicacion';
  static const traduccion = 'traduccion';
  static const ocr = 'ocr';
  static const qr = 'qr';
  static const calculo = 'calculo';
  static const conversion = 'conversion';
  static const notificaciones = 'notificaciones';
  static const busqueda = 'busqueda';
  static const dolar = 'dolar';
  static const gastos = 'gastos';
  static const red = 'red';
  static const permiso = 'permiso';
  static const error = 'error';
  // Tipos que el modelo puede generar libremente.
  static const lista = 'lista';
  static const pasos = 'pasos';
  static const datosClave = 'datos';
  static const barras = 'barras';

  static const generativos = {texto, lista, pasos, datosClave, barras};
}

/// Botón dentro de una tarjeta. `tipo` define qué hace la UI al pulsarlo:
/// abrir_ajuste {ajuste}, abrir_url {url}, copiar {texto},
/// herramienta {nombre, args}, pantalla {ruta}.
class AccionTarjeta {
  const AccionTarjeta(this.etiqueta, this.tipo, [this.datos = const {}]);

  final String etiqueta;
  final String tipo;
  final Map<String, dynamic> datos;

  factory AccionTarjeta.abrirAjuste(String etiqueta, String ajuste) =>
      AccionTarjeta(etiqueta, 'abrir_ajuste', {'ajuste': ajuste});
  factory AccionTarjeta.url(String etiqueta, String url) =>
      AccionTarjeta(etiqueta, 'abrir_url', {'url': url});
  factory AccionTarjeta.copiar(String texto) =>
      AccionTarjeta('Copiar', 'copiar', {'texto': texto});
  factory AccionTarjeta.herramienta(
          String etiqueta, String nombre, Map<String, dynamic> args) =>
      AccionTarjeta(etiqueta, 'herramienta', {'nombre': nombre, 'args': args});
  factory AccionTarjeta.pantalla(String etiqueta, String ruta) =>
      AccionTarjeta(etiqueta, 'pantalla', {'ruta': ruta});

  Map<String, dynamic> toJson() => {'etiqueta': etiqueta, 'tipo': tipo, 'datos': datos};
}

class Tarjeta {
  Tarjeta({
    required this.tipo,
    required this.titulo,
    this.datos = const {},
    this.acciones = const [],
    this.origen,
    DateTime? creada,
  }) : creada = creada ?? DateTime.now();

  final String tipo;
  final String titulo;
  final Map<String, dynamic> datos;
  final List<AccionTarjeta> acciones;

  /// Quién la produjo: "Local", "Gemini", "OpenRouter (respaldo)", "Ollama"...
  final String? origen;
  final DateTime creada;

  factory Tarjeta.texto(String titulo, String texto, {String? origen}) => Tarjeta(
        tipo: TiposTarjeta.texto,
        titulo: titulo,
        datos: {'texto': texto},
        origen: origen,
      );

  /// Tarjeta honesta cuando falta un permiso: explica y abre el ajuste exacto.
  factory Tarjeta.permiso({
    required String titulo,
    required String explicacion,
    required String ajuste,
    String etiquetaBoton = 'Abrir ajuste',
    bool restringido = false,
  }) =>
      Tarjeta(
        tipo: TiposTarjeta.permiso,
        titulo: titulo,
        datos: {'texto': explicacion, 'restringido': restringido},
        acciones: [
          AccionTarjeta.abrirAjuste(etiquetaBoton, ajuste),
          if (restringido)
            AccionTarjeta.pantalla('Guía de ajustes restringidos', 'permisos'),
        ],
      );

  factory Tarjeta.error(String titulo, String detalle,
          {List<AccionTarjeta> acciones = const []}) =>
      Tarjeta(
        tipo: TiposTarjeta.error,
        titulo: titulo,
        datos: {'texto': detalle},
        acciones: acciones,
      );

  Tarjeta conOrigen(String nuevoOrigen) => Tarjeta(
        tipo: tipo,
        titulo: titulo,
        datos: datos,
        acciones: acciones,
        origen: nuevoOrigen,
        creada: creada,
      );

  Map<String, dynamic> toJson() => {
        'tipo': tipo,
        'titulo': titulo,
        'datos': datos,
        'acciones': acciones.map((a) => a.toJson()).toList(),
      };
}
