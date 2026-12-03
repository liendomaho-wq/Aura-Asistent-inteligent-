import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'db/base_datos.dart';
import 'platform/aura_nativo.dart';
import 'seguridad/cifrado_memoria.dart';

/// Proveedores compartidos de infraestructura.
final almacenSeguroProvider =
    Provider<FlutterSecureStorage>((ref) => const FlutterSecureStorage());

final nativoProvider = Provider<AuraNativo>((ref) => AuraNativo());

final baseDatosProvider = Provider<BaseDatos>((ref) {
  final db = BaseDatos();
  ref.onDispose(db.close);
  return db;
});

final cifradoProvider = Provider<CifradoMemoria>(
  (ref) => CifradoMemoria(AlmacenClaveSeguro(ref.read(almacenSeguroProvider))),
);

/// Cliente HTTP común con tiempos de espera razonables para redes móviles.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 40),
    sendTimeout: const Duration(seconds: 20),
    headers: {'User-Agent': 'AuraAsistente/1.0 (Android)'},
  ));
  ref.onDispose(dio.close);
  return dio;
});
