/// Puntaje de salud del teléfono a partir de mediciones reales.
/// Cada factor que no se pudo medir se excluye y se explica; nunca se inventa.
library;

class FactorSalud {
  const FactorSalud({
    required this.nombre,
    required this.puntos,
    required this.peso,
    required this.explicacion,
    this.disponible = true,
  });

  final String nombre;

  /// 0 a 100. Ignorado si [disponible] es false.
  final int puntos;
  final double peso;
  final String explicacion;
  final bool disponible;
}

class ResultadoSalud {
  const ResultadoSalud({required this.puntaje, required this.factores});

  /// Null si no hubo ningún factor medible.
  final int? puntaje;
  final List<FactorSalud> factores;
}

class EntradaSalud {
  const EntradaSalud({
    required this.ahora,
    this.bateria,
    this.porcentajeLibre,
    this.porcentajeRam,
    this.fechaParche,
    this.versionAndroid,
  });

  final DateTime ahora;

  /// Nivel de batería 0-100, o null si Android no lo entregó.
  final int? bateria;

  /// Espacio libre entre 0 y 1.
  final double? porcentajeLibre;

  /// RAM disponible entre 0 y 1.
  final double? porcentajeRam;
  final DateTime? fechaParche;
  final String? versionAndroid;
}

int _limitar(num valor) => valor.round().clamp(0, 100);

int _puntosBateria(int nivel) {
  if (nivel >= 40) return nivel;
  // Por debajo de 40 el riesgo pesa más que el porcentaje crudo.
  return _limitar(nivel * 0.7);
}

int _puntosPorcentaje(double fraccion) => _limitar(fraccion * 100);

int _puntosParche(DateTime parche, DateTime ahora) {
  final dias = ahora.difference(parche).inDays;
  if (dias <= 90) return 100;
  if (dias <= 180) return 70;
  if (dias <= 365) return 40;
  return 15;
}

String _textoParche(DateTime parche, DateTime ahora) {
  final dias = ahora.difference(parche).inDays;
  if (dias < 0) return 'La fecha del parche es posterior a hoy; no la uso para el puntaje.';
  if (dias <= 90) return 'Parche de seguridad de hace $dias días.';
  if (dias <= 365) return 'El parche de seguridad tiene $dias días. Conviene actualizar.';
  return 'El parche de seguridad tiene $dias días. El equipo está desactualizado.';
}

/// Calcula el puntaje ponderado. Los factores sin dato no entran en la media.
ResultadoSalud evaluarSalud(EntradaSalud entrada) {
  final factores = <FactorSalud>[
    if (entrada.bateria == null)
      const FactorSalud(
        nombre: 'Batería',
        puntos: 0,
        peso: 0.30,
        explicacion: 'Android no entregó el nivel de batería.',
        disponible: false,
      )
    else
      FactorSalud(
        nombre: 'Batería',
        puntos: _puntosBateria(entrada.bateria!.clamp(0, 100)),
        peso: 0.30,
        explicacion: 'Nivel medido: ${entrada.bateria} %.',
      ),
    if (entrada.porcentajeLibre == null)
      const FactorSalud(
        nombre: 'Almacenamiento',
        puntos: 0,
        peso: 0.25,
        explicacion: 'No pude leer el espacio libre.',
        disponible: false,
      )
    else
      FactorSalud(
        nombre: 'Almacenamiento',
        puntos: _puntosPorcentaje(entrada.porcentajeLibre!.clamp(0, 1)),
        peso: 0.25,
        explicacion:
            'Libre: ${(entrada.porcentajeLibre! * 100).toStringAsFixed(0)} % del almacenamiento interno.',
      ),
    if (entrada.porcentajeRam == null)
      const FactorSalud(
        nombre: 'Memoria',
        puntos: 0,
        peso: 0.25,
        explicacion: 'No pude leer la RAM disponible.',
        disponible: false,
      )
    else
      FactorSalud(
        nombre: 'Memoria',
        puntos: _puntosPorcentaje(entrada.porcentajeRam!.clamp(0, 1)),
        peso: 0.25,
        explicacion:
            'RAM disponible ahora: ${(entrada.porcentajeRam! * 100).toStringAsFixed(0)} %.',
      ),
    if (entrada.fechaParche == null)
      const FactorSalud(
        nombre: 'Parche de seguridad',
        puntos: 0,
        peso: 0.20,
        explicacion: 'Android no informó la fecha del parche. No lo incluyo en el puntaje.',
        disponible: false,
      )
    else if (!entrada.fechaParche!.isAfter(entrada.ahora))
      FactorSalud(
        nombre: 'Parche de seguridad',
        puntos: _puntosParche(entrada.fechaParche!, entrada.ahora),
        peso: 0.20,
        explicacion: _textoParche(entrada.fechaParche!, entrada.ahora),
      )
    else
      FactorSalud(
        nombre: 'Parche de seguridad',
        puntos: 0,
        peso: 0.20,
        explicacion: _textoParche(entrada.fechaParche!, entrada.ahora),
        disponible: false,
      ),
  ];

  final utiles = factores.where((f) => f.disponible).toList();
  if (utiles.isEmpty) return ResultadoSalud(puntaje: null, factores: factores);
  final peso = utiles.fold<double>(0, (s, f) => s + f.peso);
  final suma = utiles.fold<double>(0, (s, f) => s + f.puntos * f.peso);
  return ResultadoSalud(puntaje: _limitar(suma / peso), factores: factores);
}
