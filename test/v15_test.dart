import 'dart:math';

import 'package:aura_asistente/features/v15/logica_v15.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la contraseña cumple el largo y la frase no sale del banco local', () {
    final clave = generarContrasena(16, Random(1));
    expect(clave.length, 16);
    expect(fraseSegura(4, Random(2)).split('-'), hasLength(4));
  });

  test('la tarifa no acepta un porcentaje absurdo y no convierte moneda', () {
    final tarifa = calcularTarifa(100, 20);
    expect(tarifa!.neto, 80);
    expect(tarifa.comision, 20);
    expect(calcularTarifa(10, 90), isNull);
  });

  test('el phishing señala indicios y no dicta sentencia', () {
    final senales = senalesPhishing('Urgente: verifique su cuenta en http://bit.ly/x');
    expect(senales, isNotEmpty);
    expect(senales.join(' '), isNot(contains('es una estafa')));
  });

  test('el hueco sale de la nota y el subtítulo exige tiempos reales', () {
    expect(huecoDeNota('La capital de Francia es París'), contains('_____'));
    expect(srtDesdeMarcas(const [(texto: 'Hola', inicioMs: 0, finMs: 1200)]), contains('00:00:00,000 --> 00:00:01,200'));
    expect(srtDesdeMarcas(const []), isNull);
    expect(srtDesdeMarcas(const [(texto: 'Hola', inicioMs: 5, finMs: 1)]), isNull);
  });

  test('totp y sha1 coinciden con los vectores públicos', () async {
    final codigo = await totp('GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ', DateTime.fromMillisecondsSinceEpoch(59 * 1000, isUtc: true));
    expect(codigo, '287082');
    expect(await sha1Hex('password'), '5baa61e4c9b93f3f0682250b6cf8331b7ee68fd8');
  });

  test('json, csv, base64, ip privada y días de almacenamiento', () {
    expect(bonitoJson('{"a":1}'), contains('a'));
    expect(bonitoJson('{'), isNull);
    expect(jsonDesdeCsv('nombre,monto\nAna,10'), contains('Ana'));
    expect(textoDeBase64(base64DeTexto('hola')), 'hola');
    expect(esIpPrivada('192.168.1.8'), isTrue);
    expect(esIpPrivada('8.8.8.8'), isFalse);
    final dias = diasHastaLlenar(
      libresAntes: 1000,
      antes: DateTime(2026, 1, 1),
      libresAhora: 760,
      ahora: DateTime(2026, 1, 2),
    );
    expect(dias, isNotNull);
    expect(dias!, closeTo(760 / 240, 0.01));
  });

  test('ciclos, carga al 80, caída, idioma y mapa no se inventan', () {
    expect(textoCiclos(null), contains('No los estimo'));
    expect(avisoCarga80(nivel: 81, cargando: true), contains('80'));
    expect(avisoCarga80(nivel: 40, cargando: true), isNull);
    expect(esCaida(31), isTrue);
    expect(esCaida(9.8), isFalse);
    expect(detectarIdiomaSimple('el gato de la casa'), 'es');
    expect(detectarIdiomaSimple('the cat and the dog'), 'en');
    expect(detectarIdiomaSimple('xyz'), isNull);
    final mapa = mapaDesdeLineas('Canal\n  Guion\n  Miniatura');
    expect(mapa.single.texto, 'Canal');
    expect(mapa.single.hijos, hasLength(2));
    expect(montoEnTexto('Total 12,50 bs'), 12.5);
    expect(construirPdf('Factura', ['No es fiscal']).sublist(0, 8), '%PDF-1.4'.codeUnits);
    expect(tareasEnTranscripcion('Hay que enviar el archivo. El clima está bien.'), hasLength(1));
    expect(cargaQrWifi(ssid: 'Casa', clave: 'secreto'), contains('WIFI:T:WPA'));
    expect(modeloDeTarea(const {'vision': 'gemini-flash-latest'}, 'vision', 'otro'), 'gemini-flash-latest');
    expect(textoPersonalidad('coach'), contains('usted'));
  });
}