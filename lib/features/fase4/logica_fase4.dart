import 'dart:math';

class FactorSeguridad {
  const FactorSeguridad({
    required this.nombre,
    required this.puntos,
    required this.peso,
    required this.explicacion,
    this.disponible = true,
  });

  final String nombre;
  final int puntos;
  final double peso;
  final String explicacion;
  final bool disponible;
}

class ResultadoSeguridad {
  const ResultadoSeguridad({required this.puntaje, required this.factores});
  final int? puntaje;
  final List<FactorSeguridad> factores;
}

class EntradaSeguridad {
  const EntradaSeguridad({
    required this.ahora,
    this.bloqueo,
    this.cifrado,
    this.adb,
    this.desarrollador,
    this.fechaParche,
  });

  final DateTime ahora;
  final bool? bloqueo;
  final String? cifrado;
  final bool? adb;
  final bool? desarrollador;
  final DateTime? fechaParche;
}

int _limitar(num valor) => valor.round().clamp(0, 100);

int _puntosParche(DateTime parche, DateTime ahora) {
  final dias = ahora.difference(parche).inDays;
  if (dias < 0) return 0;
  if (dias <= 90) return 100;
  if (dias <= 180) return 70;
  if (dias <= 365) return 40;
  return 15;
}

/// Puntaje solo con lo que Android informó. No incluye Play Protect ni un antivirus.
ResultadoSeguridad evaluarSeguridad(EntradaSeguridad entrada) {
  final factores = <FactorSeguridad>[
    if (entrada.bloqueo == null)
      const FactorSeguridad(
        nombre: 'Bloqueo',
        puntos: 0,
        peso: 0.35,
        explicacion: 'No pude saber si hay PIN, patrón o contraseña.',
        disponible: false,
      )
    else
      FactorSeguridad(
        nombre: 'Bloqueo',
        puntos: entrada.bloqueo! ? 100 : 15,
        peso: 0.35,
        explicacion: entrada.bloqueo!
            ? 'El teléfono tiene un bloqueo de pantalla.'
            : 'No hay PIN, patrón ni contraseña.',
      ),
    if (entrada.cifrado == null || entrada.cifrado == 'desconocido' || entrada.cifrado == 'no_soportado')
      FactorSeguridad(
        nombre: 'Cifrado',
        puntos: 0,
        peso: 0.25,
        explicacion: entrada.cifrado == 'no_soportado'
            ? 'Este Android informa que el cifrado no está soportado. No entra en el puntaje.'
            : 'No pude leer el estado del cifrado.',
        disponible: false,
      )
    else
      FactorSeguridad(
        nombre: 'Cifrado',
        puntos: entrada.cifrado == 'activo' ? 100 : 15,
        peso: 0.25,
        explicacion: entrada.cifrado == 'activo' ? 'El almacenamiento está cifrado.' : 'El almacenamiento no está cifrado.',
      ),
    if (entrada.adb == null)
      const FactorSeguridad(
        nombre: 'Depuración USB',
        puntos: 0,
        peso: 0.20,
        explicacion: 'No pude leer si la depuración USB está activa.',
        disponible: false,
      )
    else
      FactorSeguridad(
        nombre: 'Depuración USB',
        puntos: entrada.adb! ? 25 : 100,
        peso: 0.20,
        explicacion: entrada.adb!
            ? 'La depuración USB está encendida. Cualquiera con el cable puede entrar más fácil.'
            : 'La depuración USB está apagada.',
      ),
    if (entrada.desarrollador == null)
      const FactorSeguridad(
        nombre: 'Opciones de desarrollador',
        puntos: 0,
        peso: 0.10,
        explicacion: 'No pude leer las opciones de desarrollador.',
        disponible: false,
      )
    else
      FactorSeguridad(
        nombre: 'Opciones de desarrollador',
        puntos: entrada.desarrollador! ? 60 : 100,
        peso: 0.10,
        explicacion: entrada.desarrollador!
            ? 'Las opciones de desarrollador están visibles.'
            : 'Las opciones de desarrollador no están activas.',
      ),
    if (entrada.fechaParche == null)
      const FactorSeguridad(
        nombre: 'Parche',
        puntos: 0,
        peso: 0.10,
        explicacion: 'Android no informó la fecha del parche.',
        disponible: false,
      )
    else
      FactorSeguridad(
        nombre: 'Parche',
        puntos: _puntosParche(entrada.fechaParche!, entrada.ahora),
        peso: 0.10,
        explicacion: 'Parche de seguridad: ${entrada.fechaParche!.year}-${entrada.fechaParche!.month.toString().padLeft(2, '0')}-${entrada.fechaParche!.day.toString().padLeft(2, '0')}.',
      ),
  ];
  final utiles = factores.where((f) => f.disponible).toList();
  if (utiles.isEmpty) return ResultadoSeguridad(puntaje: null, factores: factores);
  final peso = utiles.fold<double>(0, (s, f) => s + f.peso);
  final suma = utiles.fold<double>(0, (s, f) => s + f.puntos * f.peso);
  return ResultadoSeguridad(puntaje: _limitar(suma / peso), factores: factores);
}

/// Distancia en metros entre dos puntos. No usa la red.
double distanciaMetros(double lat1, double lon1, double lat2, double lon2) {
  const radio = 6371000.0;
  double rad(double grados) => grados * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLon = rad(lon2 - lon1);
  final a = pow(sin(dLat / 2), 2) + cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLon / 2), 2);
  return radio * 2 * atan2(sqrt(a), sqrt(1 - a));
}

String describirDistancia(double metros) {
  if (metros < 1000) return '${metros.round()} metros';
  return '${(metros / 1000).toStringAsFixed(1)} kilómetros';
}

DateTime? fechaDeParche(String? texto) {
  if (texto == null || texto.length < 10) return null;
  final partes = texto.split('-');
  if (partes.length < 3) return null;
  final anio = int.tryParse(partes[0]);
  final mes = int.tryParse(partes[1]);
  final dia = int.tryParse(partes[2]);
  if (anio == null || mes == null || dia == null) return null;
  return DateTime(anio, mes, dia);
}

String describirDns(String? modo) {
  switch (modo) {
    case 'off':
      return 'El DNS privado está apagado.';
    case 'opportunistic':
      return 'El DNS privado está en modo automático.';
    case 'hostname':
      return 'Hay un proveedor de DNS privado configurado. No muestro el nombre del servidor.';
    case null:
    case '':
      return 'Android no informó el DNS privado.';
    default:
      return 'Modo de DNS privado no reconocido: $modo.';
  }
}

String describirTipoWifi(String? tipo) {
  switch (tipo) {
    case 'abierta':
      return 'La red Wi-Fi actual está abierta, sin contraseña.';
    case 'wep':
      return 'La red usa WEP, un cifrado viejo.';
    case 'wpa_personal':
      return 'La red usa WPA personal.';
    case 'wpa3':
      return 'La red usa WPA3.';
    case 'empresa':
      return 'La red es de tipo empresa.';
    case 'owe':
      return 'La red usa OWE (abierta pero cifrada).';
    case 'otro':
      return 'Android informó un tipo de Wi-Fi que no traduzco.';
    case null:
      return 'No pude leer el tipo de seguridad del Wi-Fi. No muestro el nombre de la red.';
    default:
      return 'Tipo de Wi-Fi desconocido.';
  }
}

const avisoNoEsAntivirus = 'Esto no es un antivirus y no lee Play Protect.';
