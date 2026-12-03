import 'package:aura_asistente/features/fase4/logica_fase4.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la distancia entre el mismo punto es cero', () {
    expect(distanciaMetros(10.5, -66.9, 10.5, -66.9), closeTo(0, 0.01));
  });

  test('un grado de latitud mide unos 111 kilómetros', () {
    final metros = distanciaMetros(10, -66, 11, -66);
    expect(metros, closeTo(111195, 50));
    expect(describirDistancia(metros), '111.2 kilómetros');
  });

  test('el puntaje omite el cifrado que no se midió', () {
    final ahora = DateTime(2026, 12, 3);
    final resultado = evaluarSeguridad(EntradaSeguridad(
      ahora: ahora,
      bloqueo: true,
      cifrado: 'desconocido',
      adb: false,
      desarrollador: false,
      fechaParche: DateTime(2026, 11, 1),
    ));
    expect(resultado.puntaje, isNotNull);
    expect(resultado.factores.where((f) => f.nombre == 'Cifrado').single.disponible, isFalse);
    final soloBloqueo = evaluarSeguridad(EntradaSeguridad(ahora: ahora, bloqueo: true));
    expect(soloBloqueo.puntaje, 100);
    final sinDatos = evaluarSeguridad(EntradaSeguridad(ahora: ahora));
    expect(sinDatos.puntaje, isNull);
  });

  test('el wifi abierto y el aviso de antivirus se dicen en claro', () {
    expect(describirTipoWifi('abierta'), contains('sin contraseña'));
    expect(describirTipoWifi(null), contains('No pude leer'));
    expect(describirDns('hostname'), contains('No muestro el nombre'));
    expect(avisoNoEsAntivirus, contains('no es un antivirus'));
    expect(avisoNoEsAntivirus, contains('Play Protect'));
  });

  test('la fecha del parche solo se lee si tiene año, mes y día', () {
    expect(fechaDeParche('2026-11-01'), DateTime(2026, 11, 1));
    expect(fechaDeParche('2026-11'), isNull);
    expect(fechaDeParche(null), isNull);
  });
}
