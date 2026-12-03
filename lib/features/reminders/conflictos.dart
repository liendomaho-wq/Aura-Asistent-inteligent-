/// Detección de solapes entre eventos. Intervalo semiabierto [inicio, fin).
bool seSolapan(int inicioA, int finA, int inicioB, int finB) {
  if (finA <= inicioA || finB <= inicioB) return false;
  return inicioA < finB && inicioB < finA;
}

/// Devuelve los eventos cuyo intervalo choca con el propuesto.
List<Map<String, dynamic>> eventosEnConflicto(
  List<Map<String, dynamic>> eventos,
  int inicio,
  int fin,
) {
  return eventos.where((evento) {
    final a = evento['inicio'];
    final b = evento['fin'];
    if (a is! num || b is! num) return false;
    return seSolapan(inicio, fin, a.toInt(), b.toInt());
  }).toList();
}
