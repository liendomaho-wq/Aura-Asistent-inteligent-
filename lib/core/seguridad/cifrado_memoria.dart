import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Almacén de la clave de cifrado. Se abstrae para poder probarlo sin Android.
abstract class AlmacenClave {
  Future<String?> leer();
  Future<void> escribir(String valor);
}

class AlmacenClaveSeguro implements AlmacenClave {
  AlmacenClaveSeguro(this._seguro);
  final FlutterSecureStorage _seguro;
  static const _clave = 'aura_clave_memoria';

  @override
  Future<String?> leer() => _seguro.read(key: _clave);

  @override
  Future<void> escribir(String valor) => _seguro.write(key: _clave, value: valor);
}

/// Cifra la memoria de conversación con AES-256-GCM.
/// La clave se genera una vez y se guarda en flutter_secure_storage
/// (respaldada por Android Keystore); nunca sale del teléfono.
class CifradoMemoria {
  CifradoMemoria(this._almacen);

  final AlmacenClave _almacen;
  final _aes = AesGcm.with256bits();
  SecretKey? _llave;

  Future<SecretKey> _obtenerLlave() async {
    if (_llave != null) return _llave!;
    var guardada = await _almacen.leer();
    if (guardada == null) {
      final aleatorio = Random.secure();
      final bytes = List<int>.generate(32, (_) => aleatorio.nextInt(256));
      guardada = base64Encode(bytes);
      await _almacen.escribir(guardada);
    }
    _llave = SecretKey(base64Decode(guardada));
    return _llave!;
  }

  /// Devuelve "nonce.cifrado.mac" en base64.
  Future<String> cifrar(String texto) async {
    final caja = await _aes.encrypt(utf8.encode(texto), secretKey: await _obtenerLlave());
    return [
      base64Encode(caja.nonce),
      base64Encode(caja.cipherText),
      base64Encode(caja.mac.bytes),
    ].join('.');
  }

  Future<String> descifrar(String paquete) async {
    final partes = paquete.split('.');
    if (partes.length != 3) throw const FormatException('Mensaje cifrado inválido');
    final caja = SecretBox(
      base64Decode(partes[1]),
      nonce: base64Decode(partes[0]),
      mac: Mac(base64Decode(partes[2])),
    );
    final claro = await _aes.decrypt(caja, secretKey: await _obtenerLlave());
    return utf8.decode(claro);
  }
}
