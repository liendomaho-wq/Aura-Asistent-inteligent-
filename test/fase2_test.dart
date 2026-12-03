import 'dart:convert';

import 'package:aura_asistente/features/communication/gmail_borrador.dart';
import 'package:aura_asistente/features/fase2/logica_fase2.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('oye aura se reconoce en texto y en JSON de Vosk', () {
    expect(esPalabraActivacion('Oye Aura'), isTrue);
    expect(esPalabraActivacion('{"partial":"hola aura"}'), isTrue);
    expect(esPalabraActivacion('{"text":"oye aura"}'), isTrue);
    expect(esPalabraActivacion('{"text":"pon la luz"}'), isFalse);
    expect(textoDeVosk('{"text":"hola"}'), 'hola');
  });

  test('el seguimiento se cierra con las frases acordadas', () {
    expect(esCierreSeguimiento('gracias Aura'), isTrue);
    expect(esCierreSeguimiento('eso es todo'), isTrue);
    expect(esCierreSeguimiento('qué hora es'), isFalse);
  });

  test('el filtro de llamadas usa solo números guardados', () {
    expect(
      silenciarLlamada(numero: '+58 412-555-0101', bloquearDesconocidos: false, bloqueados: ['04125550101']),
      isTrue,
    );
    expect(
      silenciarLlamada(numero: '04121110000', bloquearDesconocidos: false, bloqueados: ['04125550101']),
      isFalse,
    );
    expect(
      silenciarLlamada(numero: '', bloquearDesconocidos: true, bloqueados: const []),
      isTrue,
    );
    expect(
      silenciarLlamada(numero: null, bloquearDesconocidos: false, bloqueados: const ['0412']),
      isFalse,
    );
  });

  test('la similitud exige vectores de la misma longitud', () {
    expect(similitudCoseno([1, 0], [1, 0]), closeTo(1, 0.001));
    expect(similitudCoseno([1, 0], [0, 1]), closeTo(0, 0.001));
    expect(similitudCoseno([1], [1, 2]), 0);
    final orden = ordenarPorSimilitud(
      [
        (id: 1, titulo: 'lejos', contenido: 'a', vector: [0, 1]),
        (id: 2, titulo: 'cerca', contenido: 'b', vector: [1, 0]),
      ],
      [0.9, 0.1],
    );
    expect(orden.single.titulo, 'cerca');
  });

  test('el resumen de notificaciones agrupa el texto visible', () {
    final resumen = resumirNotificaciones([
      {'app': 'Mensajes', 'titulo': 'Ana', 'texto': '¿Llegas?'},
      {'app': 'Mensajes', 'titulo': 'Ana', 'texto': 'Te espero'},
    ]);
    expect(resumen.lineas.single, contains('Mensajes (2)'));
    expect(resumen.voz, contains('no el chat completo'));
  });

  test('el borrador es RFC 822 hacia el extremo de borradores', () {
    final crudo = borradorGmailRaw(para: 'a@b.com', asunto: 'Hola', cuerpo: 'Texto');
    expect(crudo.contains('='), isFalse);
    final plano = utf8.decode(base64Url.decode(base64Url.normalize(crudo)));
    expect(plano, contains('To: a@b.com'));
    expect(plano, contains('Subject: Hola'));
    expect(plano, contains('Texto'));
    expect(endpointBorradores, endsWith('/drafts'));
    expect(endpointBorradores.contains('send'), isFalse);
  });

  test('el pomodoro pasa de trabajo a descanso', () {
    const inicio = EstadoPomodoro(fase: FasePomodoro.trabajo, segundosRestantes: 1, completados: 0);
    final siguiente = inicio.tick();
    expect(siguiente.fase, FasePomodoro.descanso);
    expect(siguiente.completados, 1);
    expect(siguiente.segundosRestantes, 5 * 60);
  });

  test('el acta vacía no se inventa y la racha cuenta días seguidos', () {
    expect(actaLocal(titulo: 'Reunión', transcripcion: '  ', cuando: DateTime(2026, 12, 3)), contains('No hay transcripción'));
    final acta = actaLocal(titulo: 'Reunión', transcripcion: 'Quedó comprar pan.', cuando: DateTime(2026, 12, 3, 9, 5));
    expect(acta, contains('Quedó comprar pan.'));
    expect(acta, contains('no identificó hablantes'));
    expect(rachaHabito(['2026-12-03', '2026-12-02', '2026-11-30'], DateTime(2026, 12, 3)), 2);
  });
}
