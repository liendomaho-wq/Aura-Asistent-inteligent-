import 'package:aura_asistente/core/seguridad/cifrado_memoria.dart';
import 'package:aura_asistente/core/theme.dart';
import 'package:aura_asistente/features/ai_engine/motor_ia.dart';
import 'package:aura_asistente/features/cards/leer_respuesta.dart';
import 'package:aura_asistente/features/cards/tarjeta.dart';
import 'package:aura_asistente/features/cards/vista_tarjeta.dart';
import 'package:aura_asistente/features/device_health/puntaje_salud.dart';
import 'package:aura_asistente/features/finance/interpretar_gasto.dart';
import 'package:aura_asistente/features/finance/tasa_dolar.dart';
import 'package:aura_asistente/features/reminders/conflictos.dart';
import 'package:aura_asistente/features/reminders/interpretar_aviso.dart';
import 'package:aura_asistente/features/voice/nucleo_particulas.dart';
import 'package:aura_asistente/features/voice/servicio_voz.dart';
import 'package:aura_asistente/tools/calculos.dart';
import 'package:aura_asistente/tools/intencion_local.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final ahora = DateTime(2026, 12, 3, 15, 10);

  test('las órdenes simples no salen del teléfono', () {
    expect(detectarIntencion('qué hora es', ahora: ahora)?.herramienta, 'hora');
    expect(detectarIntencion('cómo está la batería', ahora: ahora)?.herramienta, 'bateria');
    expect(detectarIntencion('prende la linterna', ahora: ahora)?.herramienta, 'linterna');
    expect(detectarIntencion('abre WhatsApp', ahora: ahora)?.herramienta, 'abrir_app');
    expect(detectarIntencion('cuánto es 12 * 4', ahora: ahora)?.herramienta, 'calcular');
    expect(detectarIntencion('busca la capital de Francia', ahora: ahora)?.herramienta, 'buscar');
    expect(detectarIntencion('', ahora: ahora), isNull);
  });

  test('calcula y convierte sin inventar unidades', () {
    expect(calcularExpresion('12 * 4')?.valor, 48);
    expect(calcularExpresion('10% de 80')?.valor, 8);
    expect(calcularExpresion('hola'), isNull);
    final km = convertirUnidades(2, 'km', 'm');
    expect(km?.resultado, 2000);
    expect(convertirUnidades(1, 'celsius', 'fahrenheit')?.resultado, closeTo(33.8, 0.01));
    expect(convertirUnidades(1, 'manzanas', 'peras'), isNull);
  });

  test('el puntaje excluye lo que no se pudo medir', () {
    final vacio = evaluarSalud(EntradaSalud(ahora: ahora));
    expect(vacio.puntaje, isNull);
    expect(vacio.factores.every((f) => !f.disponible), isTrue);

    final lleno = evaluarSalud(EntradaSalud(
      ahora: ahora,
      bateria: 80,
      porcentajeLibre: 0.5,
      porcentajeRam: 0.4,
      fechaParche: DateTime(2026, 11, 1),
    ));
    expect(lleno.puntaje, isNotNull);
    expect(lleno.puntaje!, inInclusiveRange(0, 100));
  });

  test('la tasa se lee de las dos fuentes públicas y se rechaza si falta', () {
    final oficial = interpretarDolarApi({'promedio': 934.2954, 'fechaActualizacion': '2026-12-03'});
    expect(oficial?.bolivaresPorDolar, closeTo(934.2954, 0.0001));
    expect(oficial!.aviso, contains('BCV'));
    expect(interpretarDolarApi({'promedio': 0}), isNull);
    final copia = interpretarBcvToday({'USD': 934.2954, 'effective_date': '2026-12-03'});
    expect(copia?.bolivaresPorDolar, 934.2954);
    expect(interpretarBcvToday({}), isNull);
  });

  test('un gasto sin unidad se anota en dólares y los bolívares se reconocen', () {
    final dolares = interpretarGasto('gasté 12 en comida');
    expect(dolares?.moneda, 'USD');
    expect(dolares?.monto, 12);
    expect(dolares?.categoria, 'comida');
    final bolivares = interpretarGasto('500 bs de taxi');
    expect(bolivares?.moneda, 'VES');
    expect(bolivares?.categoria, 'transporte');
    expect(interpretarGasto('hola'), isNull);
  });

  test('solo entran modelos :free con precio cero', () {
    final ids = modelosGratuitos([
      {'id': 'a:free', 'pricing': {'prompt': '0', 'completion': '0'}},
      {'id': 'b:free', 'pricing': {'prompt': '0', 'completion': '0.0001'}},
      {'id': 'c', 'pricing': {'prompt': '0', 'completion': '0'}},
      {'id': 'd:free'},
    ]);
    expect(ids, ['a:free']);
    expect(debeRespaldar(429), isTrue);
    expect(debeRespaldar(503), isTrue);
    expect(debeRespaldar(404), isFalse);
  });

  test('el respaldo espera 1s y 2s y no reintenta un 404', () async {
    final esperas = <Duration>[];
    final usados = <String>[];
    final resultado = await conReintentos<String>(
      modelos: ['a:free', 'b:free', 'c:free', 'd:free'],
      esperar: (espera) async => esperas.add(espera),
      intento: (modelo) async {
        usados.add(modelo);
        if (modelo != 'c:free') {
          throw const ErrorMotor('saturado', codigo: 429, usarRespaldo: true);
        }
        return 'ok';
      },
    );
    expect(resultado, 'ok');
    expect(usados, ['a:free', 'b:free', 'c:free']);
    expect(esperas, [const Duration(seconds: 1), const Duration(seconds: 2)]);

    expect(
      () => conReintentos<String>(
        modelos: ['a:free', 'b:free'],
        intento: (_) async => throw const ErrorMotor('modelo', codigo: 404, usarRespaldo: false),
      ),
      throwsA(isA<ErrorMotor>().having((e) => e.codigo, 'codigo', 404)),
    );
  });

  test('un 429 de Gemini continúa con OpenRouter', () async {
    final motor = MotorIa(
      gemini: _Cliente((_) async => throw const ErrorMotor('cuota', codigo: 429, usarRespaldo: true)),
      openRouter: _Cliente((_) async => const TurnoModelo(texto: 'Respuesta de respaldo')),
      ollama: ClienteOllama(Dio()),
    );
    final respuesta = await motor.responder(
      offline: false,
      sistema: 'sistema',
      mensajes: const [MensajeIa.usuario('hola')],
      herramientas: const [],
      tieneGemini: true,
      tieneOpenRouter: true,
      claveGemini: 'g',
      claveOpenRouter: 'o',
      modeloGemini: 'gemini-flash-latest',
      modeloOpenRouter: '',
      urlOllama: 'http://127.0.0.1:11434',
      modeloOllama: 'qwen2.5:1.5b',
    );
    expect(respuesta.motor, 'openrouter');
    expect(respuesta.turno.texto, 'Respuesta de respaldo');
    expect(respuesta.aviso, contains('429'));
  });

  test('los eventos que se tocan por el borde no chocan', () {
    expect(seSolapan(0, 10, 10, 20), isFalse);
    expect(seSolapan(0, 10, 9, 12), isTrue);
    expect(
      eventosEnConflicto([
        {'inicio': 0, 'fin': 10, 'titulo': 'A'},
        {'inicio': 20, 'fin': 30, 'titulo': 'B'},
      ], 9, 15),
      [containsPair('titulo', 'A')],
    );
  });

  test('un recordatorio a una hora ya pasada pasa al día siguiente', () {
    final aviso = interpretarAviso('recuérdame a las 8 comprar pan', ahora);
    expect(aviso, isNotNull);
    expect(aviso!.esTemporizador, isFalse);
    expect(aviso.cuando.hour, 8);
    expect(aviso.cuando.day, 4);
    final tempo = interpretarAviso('temporizador de 5 minutos', ahora);
    expect(tempo?.esTemporizador, isTrue);
    expect(tempo?.segundos, 300);
  });

  test('el JSON del modelo se vuelve tarjeta y el texto suelto también', () {
    final json = interpretarRespuestaModelo(
      '{"habla":"Listo","tarjeta":{"tipo":"lista","titulo":"Pasos","datos":{"elementos":["uno"]}}}',
    );
    expect(json.habla, 'Listo');
    expect(json.tarjeta.tipo, 'lista');
    final suelto = interpretarRespuestaModelo('Buenas tardes, Yovany.');
    expect(suelto.tarjeta.tipo, TiposTarjeta.texto);
    expect(suelto.habla, contains('Yovany'));
  });

  test('la memoria cifrada se recupera y un paquete roto no se descifra', () async {
    final cifrado = CifradoMemoria(_Almacen());
    final paquete = await cifrado.cifrar('Por supuesto, Yovany.');
    expect(paquete.contains('Por supuesto'), isFalse);
    expect(await cifrado.descifrar(paquete), 'Por supuesto, Yovany.');
    expect(() => cifrado.descifrar('no-es-un-paquete'), throwsFormatException);
  });

  test('el nivel del micrófono cabe entre 0 y 1', () {
    expect(normalizarNivel(-2), 0);
    expect(normalizarNivel(10), 1);
    expect(normalizarNivel(double.nan), 0);
  });

  testWidgets('el núcleo y una tarjeta de hora se dibujan', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: construirTemaAura(),
      home: const FondoAura(
        child: Column(
          children: [
            SizedBox(height: 180, width: 180, child: NucleoParticulas(estado: EstadoNucleo.reposo, particulas: 12)),
            _TarjetaFija(),
          ],
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('08:30'), findsOneWidget);
    expect(find.byType(NucleoParticulas), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 400));
  });
}

class _Almacen implements AlmacenClave {
  String? valor;

  @override
  Future<String?> leer() async => valor;

  @override
  Future<void> escribir(String valor) async => this.valor = valor;
}

class _Cliente implements ClienteGenerativo {
  _Cliente(this._accion);
  final Future<TurnoModelo> Function(String? modelo) _accion;

  @override
  Future<TurnoModelo> completar({
    required String sistema,
    required List<MensajeIa> mensajes,
    required List<Map<String, dynamic>> herramientas,
    required String clave,
    String? modelo,
  }) {
    return _accion(modelo);
  }
}

class _TarjetaFija extends StatelessWidget {
  const _TarjetaFija();

  @override
  Widget build(BuildContext context) {
    return VistaTarjeta(
      tarjeta: Tarjeta(
        tipo: TiposTarjeta.hora,
        titulo: 'Hora',
        datos: const {'hora': '08:30', 'fecha': 'jueves 3 de diciembre'},
      ),
      alPulsar: (_) {},
    );
  }
}
