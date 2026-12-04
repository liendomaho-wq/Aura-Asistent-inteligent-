import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Claves que el usuario escribe en la app. No viven en el repositorio.
class ClavesServicio {
  static const _almacen = FlutterSecureStorage();

  static const ids = [
    'virustotal',
    'safebrowsing',
    'youtube',
    'telegram',
    'github',
    'hass_url',
    'hass_token',
    'webhook',
  ];

  static Future<String> leer(String id) async {
    try {
      return (await _almacen.read(key: 'clave_$id'))?.trim() ?? '';
    } catch (_) {
      return '';
    }
  }

  static Future<void> guardar(String id, String valor) async {
    final limpio = valor.trim();
    if (limpio.isEmpty) {
      await _almacen.delete(key: 'clave_$id');
    } else {
      await _almacen.write(key: 'clave_$id', value: limpio);
    }
  }
}
