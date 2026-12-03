class DeviceDiagnostic {
  final double batteryLevel; // 0.0 a 1.0
  final bool isCharging;
  final double ramAvailableGB;
  final double ramTotalGB;
  final double storageAvailableGB;
  final double storageTotalGB;
  final String androidVersion;
  final String securityPatch;
  final String networkStatus; // 'Conectado (Wi-Fi)', 'Conectado (Móvil)', 'Sin conexión'

  const DeviceDiagnostic({
    required this.batteryLevel,
    required this.isCharging,
    required this.ramAvailableGB,
    required this.ramTotalGB,
    required this.storageAvailableGB,
    required this.storageTotalGB,
    required this.androidVersion,
    required this.securityPatch,
    required this.networkStatus,
  });

  int calculateScore() {
    double score = 100.0;
    if (batteryLevel < 0.20 && !isCharging) score -= 20;
    else if (batteryLevel < 0.35 && !isCharging) score -= 10;
    
    if (ramTotalGB > 0) {
      final ramFreeRatio = ramAvailableGB / ramTotalGB;
      if (ramFreeRatio < 0.15) score -= 25;
      else if (ramFreeRatio < 0.30) score -= 12;
    }

    if (storageTotalGB > 0) {
      final storageFreeRatio = storageAvailableGB / storageTotalGB;
      if (storageFreeRatio < 0.10) score -= 25;
      else if (storageFreeRatio < 0.20) score -= 10;
    }

    if (networkStatus == 'Sin conexión') score -= 15;

    return score.clamp(0, 100).toInt();
  }

  String getExplanation() {
    final score = calculateScore();
    final List<String> reasons = [];

    if (batteryLevel < 0.20 && !isCharging) {
      reasons.add('Batería críticamente baja (${(batteryLevel * 100).toInt()}%).');
    }
    if (ramTotalGB > 0 && (ramAvailableGB / ramTotalGB) < 0.15) {
      reasons.add('Memoria RAM disponible escasa (${ramAvailableGB.toStringAsFixed(1)} GB libres).');
    }
    if (storageTotalGB > 0 && (storageAvailableGB / storageTotalGB) < 0.10) {
      reasons.add('Almacenamiento interno casi lleno.');
    }
    if (networkStatus == 'Sin conexión') {
      reasons.add('Sin conectividad a internet.');
    }

    if (reasons.isEmpty) {
      return 'El sistema opera en condiciones óptimas. Todos los parámetros principales están dentro del rango seguro.';
    }

    return 'Puntaje de $score/100 debido a: ${reasons.join(