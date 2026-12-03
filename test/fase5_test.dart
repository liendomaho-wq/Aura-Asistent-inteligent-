import 'package:aura_asistente/features/fase5/logica_fase5.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('las palabras se cuentan por espacios y la lectura es un cálculo', () {
    expect(contarPalabras('  hola   mundo '), 2);
    expect(contarPalabras(''), 0);
    expect(minutosLectura(0), 0);
    expect(minutosLectura(201), 2);
  });

  test('el pedido de trabajo no inventa cliente ni convierte la moneda', () {
    final pedido = interpretarPedidoTrabajo('logo para maria por 50 dolares');
    expect(pedido.titulo, 'logo');
    expect(pedido.cliente, 'maria');
    expect(pedido.monto, 50);
    expect(pedido.moneda, 'USD');
    final bolivares = interpretarPedidoTrabajo('aviso para la tienda por 100 bs');
    expect(bolivares.moneda, 'VES');
    expect(bolivares.monto, 100);
    expect(interpretarPedidoTrabajo('logo').cliente, isNull);
  });

  test('los cobros no mezclan monedas', () {
    final resumen = resumirCobros(const [
      LineaCobro(moneda: 'USD', monto: 10, cobrado: true),
      LineaCobro(moneda: 'USD', monto: 5, cobrado: false),
      LineaCobro(moneda: 'VES', monto: 20, cobrado: false),
      LineaCobro(moneda: 'EUR', monto: 7, cobrado: true),
    ]);
    expect(resumen.map((r) => r.moneda), ['USD', 'VES']);
    expect(resumen.first.cobrado, 10);
    expect(resumen.first.pendiente, 5);
    expect(resumen.last.pendiente, 20);
  });

  test('el repaso usa SM-2 con 5 si la sabía y 1 si no', () {
    final ahora = DateTime(2026, 12, 3, 15);
    final primera = aplicarRepaso(sabia: true, facilidad: 2.5, intervaloDias: 0, repeticiones: 0, ahora: ahora);
    expect(primera.intervaloDias, 1);
    expect(primera.repeticiones, 1);
    expect(primera.proxima, DateTime(2026, 12, 4));
    final segunda = aplicarRepaso(
      sabia: true,
      facilidad: primera.facilidad,
      intervaloDias: primera.intervaloDias,
      repeticiones: primera.repeticiones,
      ahora: ahora,
    );
    expect(segunda.intervaloDias, 6);
    final fallo = aplicarRepaso(sabia: false, facilidad: 2.5, intervaloDias: 6, repeticiones: 2, ahora: ahora);
    expect(fallo.repeticiones, 0);
    expect(fallo.intervaloDias, 1);
    expect(fallo.facilidad, lessThan(2.5));
  });

  test('el tiempo negativo no se guarda y el csv escapa comillas', () {
    expect(minutosEntre(DateTime(2026, 1, 1, 10), DateTime(2026, 1, 1, 9)), isNull);
    expect(minutosEntre(DateTime(2026, 1, 1, 10), DateTime(2026, 1, 1, 12, 30)), 150);
    expect(describirMinutos(150), '2 h 30 min');
    expect(csvCampo('di "hola", ya'), '"di ""hola"", ya"');
  });

  test('solo se aceptan enlaces http o https', () {
    expect(enlaceHttp('https://ejemplo.com/a')?.host, 'ejemplo.com');
    expect(enlaceHttp('javascript:alert(1)'), isNull);
    expect(enlaceHttp('file:///sdcard/nota.txt'), isNull);
    expect(enlaceHttp('geo:10,-66'), isNull);
  });

  test('el presupuesto dice que no es factura y que no se publica', () {
    final texto = textoPresupuesto(cliente: 'María', titulo: 'Logo', monto: 40, minutos: 90);
    expect(texto, contains('No es una factura fiscal'));
    expect(texto, contains(avisoNoPublica));
    expect(texto, contains('1 h 30 min'));
    expect(avisoNoPublica, contains('no publica'));
  });
}
