import 'package:material_ui/material_ui.dart';

/// Paleta oficial de Aura.
class AuraColors {
  AuraColors._();

  static const fondoInicio = Color(0xFF05070F);
  static const fondoFin = Color(0xFF0B1226);
  static const cian = Color(0xFF00E5FF);
  static const violeta = Color(0xFF8A5CFF);
  static const dorado = Color(0xFFFFC857);
  static const superficie = Color(0xFF111A33);
  static const superficieClara = Color(0xFF18234A);
  static const texto = Color(0xFFE8ECF8);
  static const textoSuave = Color(0xFF9AA6C7);
  static const peligro = Color(0xFFFF6B81);
  static const exito = Color(0xFF4ADE9B);

  static const degradadoFondo = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [fondoInicio, fondoFin],
  );
}

ThemeData construirTemaAura() {
  final esquema = ColorScheme.fromSeed(
    seedColor: AuraColors.cian,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AuraColors.cian,
    secondary: AuraColors.violeta,
    tertiary: AuraColors.dorado,
    surface: AuraColors.superficie,
    error: AuraColors.peligro,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AuraColors.texto,
    ),
    cardTheme: CardThemeData(
      color: AuraColors.superficie.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AuraColors.superficie.withValues(alpha: 0.7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      hintStyle: const TextStyle(color: AuraColors.textoSuave),
    ),
    textTheme: Typography.whiteMountainView.apply(
      bodyColor: AuraColors.texto,
      displayColor: AuraColors.texto,
    ),
  );
}

/// Fondo con el degradado oficial, reutilizado por todas las pantallas.
class FondoAura extends StatelessWidget {
  const FondoAura({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AuraColors.degradadoFondo),
      child: child,
    );
  }
}
