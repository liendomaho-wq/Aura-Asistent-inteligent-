import 'intencion_local.dart';

/// Órdenes concretas de la 1.5. Si no reconoce la frase, devuelve null.
IntencionLocal? detectarIntencionV15(String normal) {
  if (normal.contains('correos no leidos') || normal.contains('gmail no leido')) {
    return const IntencionLocal('correos_no_leidos');
  }
  if (normal.contains('leer sms') || normal.contains('lee los sms')) {
    return const IntencionLocal('leer_sms');
  }
  if (RegExp(r'\bcolgar\b').hasMatch(normal)) return const IntencionLocal('colgar');
  if (normal.contains('bluetooth') || normal.contains('emparejados')) {
    return const IntencionLocal('bluetooth');
  }
  if (normal.contains('brujula') || normal.contains('altitud') || RegExp(r'\bpresion\b').hasMatch(normal)) {
    return const IntencionLocal('brujula');
  }
  if (normal.contains('cuantos pasos') || normal.contains('mis pasos')) return const IntencionLocal('pasos');
  if (normal.contains('decibel') || normal.contains('sonometro')) return const IntencionLocal('decibeles');
  if (normal.contains('caida') || normal.contains('me cai')) return const IntencionLocal('caida');
  if (normal.contains('donde estoy') || normal.contains('mi direccion')) return const IntencionLocal('direccion');
  if (normal.contains('farmacia cerca') || normal.contains('cerca de mi')) {
    return const IntencionLocal('lugares_cercanos', {'tipo': 'farmacia'});
  }
  if (normal.contains('que es esto') || normal.contains('describe la foto')) {
    return const IntencionLocal('que_es_esto');
  }
  if (normal.contains('cuenta de la foto') || normal.contains('matematica de la foto')) {
    return const IntencionLocal('mate_foto');
  }
  if (normal.contains('leer recibo') || normal.contains('foto del recibo')) return const IntencionLocal('recibo');
  if (normal.contains('traducir foto') || normal.contains('traduce la foto')) {
    return const IntencionLocal('traducir_foto');
  }
  if (normal.contains('codigo qr') || normal.contains('genera un qr')) {
    return const IntencionLocal('generar_qr', {'tipo': 'texto', 'texto': 'Aura'});
  }
  if (normal.contains('respir')) return const IntencionLocal('respirar');
  if (normal.contains('portapapeles')) return const IntencionLocal('portapapeles');
  if (normal.contains('workana')) return const IntencionLocal('workana');
  if (normal.contains('gemini live') || normal.contains('conversacion en vivo')) {
    return const IntencionLocal('limite_android', {'tema': 'live'});
  }
  if (normal.contains('whisper')) return const IntencionLocal('limite_android', {'tema': 'whisper'});
  if (normal.contains('health connect')) return const IntencionLocal('limite_android', {'tema': 'salud'});
  if (normal.contains('permisos de las apps') || normal.contains('que apps tienen camara')) {
    return const IntencionLocal('permisos_apps');
  }
  if (normal.contains('uso de la semana') || normal.contains('historial de uso')) {
    return const IntencionLocal('uso_historico');
  }
  if (normal.contains('dias de almacenamiento') || normal.contains('cuando se llena')) {
    return const IntencionLocal('almacen_dias');
  }
  if (normal.contains('archivos grandes') || normal.contains('limpieza')) {
    return const IntencionLocal('limpieza');
  }
  if (normal.contains('comprime') || RegExp(r'\bzip\b').hasMatch(normal)) return const IntencionLocal('zip_privado');
  if (RegExp(r'\bsos\b').hasMatch(normal)) return const IntencionLocal('sos');
  if (normal.contains('contrasena') || normal.contains('password')) {
    return IntencionLocal('contrasena', {'tipo': normal.contains('frase') ? 'frase' : 'clave'});
  }
  if (normal.contains('boveda')) return const IntencionLocal('boveda');
  if (normal.contains('noticias') || normal.contains('rss')) return const IntencionLocal('rss');
  if (normal.contains('cve') || normal.contains('vulnerabil')) return const IntencionLocal('cve');
  if (normal.contains('pantalla encendida') || normal.contains('no se apague')) {
    return const IntencionLocal('pantalla_encendida', {'activa': true});
  }
  if (normal.contains('modo conduccion') || normal.contains('estoy conduciendo')) {
    return IntencionLocal('modo_conduccion', {'activo': !normal.contains('apaga')});
  }
  if (normal.contains('pago movil')) return const IntencionLocal('pago_movil');
  if (normal.contains('clasifica') && normal.contains('aviso')) return const IntencionLocal('clasificar_avisos');
  if (normal.contains('plan de') && normal.contains('bateria')) return const IntencionLocal('plan_correccion');
  if (normal.contains('memoria ram') || normal.contains('sugerencia de memoria')) {
    return const IntencionLocal('sugerir_ram');
  }
  return null;
}
