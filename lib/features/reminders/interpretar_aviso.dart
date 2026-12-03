import '../../core/texto.dart';

/// Aviso que Aura puede programar a partir de una frase en español.
class AvisoInterpretado {
  const AvisoInterpretado.temporizador({
    required this.segundos,
    required this.texto,
    required this.cuando,
  })  : esTemporizador = true,
        esAlarmaDeReloj = false;

  const AvisoInterpretado.fecha({
    required this.cuando,
    required this.texto,
    this.esAlarmaDeReloj = false,
  })  : esTemporizador = false,
        segundos = null;

  final bool esTemporizador;
  final bool esAlarmaDeReloj;
  final int? segundos;
  final DateTime cuando;
  final String texto;
}

final _temporizador = RegExp(
  r'(?:temporizador|timer|cuenta regresiva|cuenta atrás|cuenta atras)\s+(?:de\s+)?(\d+|[a-z]+)\s*(segundos?|minutos?|horas?|s|m|h)',
);

final _hora = RegExp(
  r'a las\s+(\d{1,2}|[a-z]+)(?:\s*:\s*(\d{1,2})|\s+y\s+(\d{1,2}|[a-z]+))?(?:\s+de la\s+(manana|tarde|noche))?',
);

/// Interpreta "temporizador 5 minutos", "recuérdame a las 8 comprar pan"
/// o "alarma a las 6:30". Null si la frase no trae un momento claro.
AvisoInterpretado? interpretarAviso(String frase, DateTime ahora) {
  final normal = normalizar(frase);

  final tempo = _temporizador.firstMatch(normal);
  if (tempo != null) {
    final cantidad = numeroDesde(tempo.group(1)!);
    if (cantidad == null || cantidad <= 0) return null;
    final unidad = tempo.group(2)!;
    final segundos = unidad.startsWith('h')
        ? (cantidad * 3600).round()
        : unidad.startsWith('m')
            ? (cantidad * 60).round()
            : cantidad.round();
    if (segundos <= 0 || segundos > 86400) return null;
    final resto = frase.replaceAll(
      RegExp(_temporizador.pattern, caseSensitive: false),
      ' ',
    ).trim();
    return AvisoInterpretado.temporizador(
      segundos: segundos,
      texto: resto.isEmpty ? 'Temporizador' : resto,
      cuando: ahora.add(Duration(seconds: segundos)),
    );
  }

  final hora = _hora.firstMatch(normal);
  if (hora == null) return null;
  if (!RegExp(r'recuerd|alarma|avisa|cita').hasMatch(normal)) return null;

  var h = numeroDesde(hora.group(1)!)?.round();
  final minutoToken = hora.group(2) ?? hora.group(3);
  var minuto = minutoToken == null ? 0 : numeroDesde(minutoToken)?.round();
  if (h == null || minuto == null || h > 24 || minuto > 59) return null;
  if (h == 24) h = 0;
  final periodo = hora.group(4);
  if (periodo == 'tarde' && h < 12) h += 12;
  if (periodo == 'noche' && h < 12) h += 12;
  if (periodo == 'manana' && h == 12) h = 0;
  if (h > 23) return null;

  var cuando = DateTime(ahora.year, ahora.month, ahora.day, h, minuto);
  final pideManana = normal.contains('manana') || normal.contains('mañana');
  if (pideManana || !cuando.isAfter(ahora)) {
    cuando = cuando.add(const Duration(days: 1));
  }

  final sinHora = frase
      .replaceAll(RegExp(r'a las\s+\S+(?:\s+\S+){0,4}', caseSensitive: false), ' ')
      .replaceAll(
        RegExp(
          r'\b(recuerdame|recuérdame|recordatorio|alarma|avisame|avísame|manana|mañana|hoy|por favor)\b',
          caseSensitive: false,
        ),
        ' ',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  return AvisoInterpretado.fecha(
    cuando: cuando,
    texto: sinHora.isEmpty ? 'Recordatorio' : sinHora,
    esAlarmaDeReloj: RegExp(r'\balarma\b').hasMatch(normal),
  );
}
