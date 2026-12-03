import 'package:aura_asistente/features/fase3/logica_fase3.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('una rutina no puede publicar ni enviar', () {
    expect(
      () => interpretarPasos([
        {'accion': 'publicar', 'texto': 'hola'},
      ]),
      throwsA(isA<RutinaInvalida>()),
    );
    expect(
      () => interpretarPasos([
        {'accion': 'sms', 'texto': 'hola'},
      ]),
      throwsA(isA<RutinaInvalida>()),
    );
    final noche = interpretarPasos(presetNoche);
    expect(noche.map((p) => p.accion), ['volumen', 'no_molestar']);
    expect(pasoSensible(noche.last), isTrue);
    expect(quierePublicarEnRedes('publica esto en Instagram'), isTrue);
    expect(quierePublicarEnRedes('qué hora es'), isFalse);
  });

  test('el aviso de batería no se dispara solo ni con umbral inválido', () {
    expect(disparaPorBateria(nivel: 15, umbral: 20), isTrue);
    expect(disparaPorBateria(nivel: 40, umbral: 20), isFalse);
    expect(disparaPorBateria(nivel: 10, umbral: null), isFalse);
    expect(disparaPorBateria(nivel: null, umbral: 20), isFalse);
    expect(disparaPorBateria(nivel: 5, umbral: 0), isFalse);
  });

  test('la escala de texto se limita y el térmico no se inventa', () {
    expect(limitarEscalaTexto(2), 1.30);
    expect(limitarEscalaTexto(0.2), 0.85);
    expect(describirTermico(null), contains('no informa'));
    expect(describirTermico('severo'), contains('grave'));
    final guardada = pasosDesdeJson(pasosAJson(interpretarPasos(presetAhorro)));
    expect(guardada.first.datos['encender'], 'false');
    expect(describirPaso(guardada.last), contains('ahorro_bateria'));
  });
}
