import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// Estado visual del núcleo. Lo conduce la voz, no un temporizador falso.
enum EstadoNucleo { reposo, escucha, piensa, habla }

/// Núcleo de partículas. Las posiciones se calculan a partir del tiempo del
/// ticker, sin asignar objetos por fotograma más allá del lienzo.
class NucleoParticulas extends StatefulWidget {
  const NucleoParticulas({
    super.key,
    required this.estado,
    this.nivel = 0,
    this.particulas = 42,
  });

  final EstadoNucleo estado;

  /// Nivel del micrófono, de 0 a 1. Solo altera el estado de escucha.
  final double nivel;
  final int particulas;

  @override
  State<NucleoParticulas> createState() => _NucleoParticulasState();
}

class _NucleoParticulasState extends State<NucleoParticulas> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _tiempo = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      setState(() => _tiempo = elapsed);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _PintorNucleo(
          segundos: _tiempo.inMicroseconds / 1e6,
          estado: widget.estado,
          nivel: widget.nivel.clamp(0, 1),
          cantidad: widget.particulas,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _PintorNucleo extends CustomPainter {
  _PintorNucleo({
    required this.segundos,
    required this.estado,
    required this.nivel,
    required this.cantidad,
  });

  final double segundos;
  final EstadoNucleo estado;
  final double nivel;
  final int cantidad;

  static const _colores = [AuraColors.cian, AuraColors.violeta, AuraColors.dorado];

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final radioBase = math.min(size.width, size.height) * 0.30;
    final velocidad = switch (estado) {
      EstadoNucleo.reposo => 0.35,
      EstadoNucleo.escucha => 0.9 + nivel,
      EstadoNucleo.piensa => 1.5,
      EstadoNucleo.habla => 0.7,
    };
    final respiracion = switch (estado) {
      EstadoNucleo.reposo => 0.045 * math.sin(segundos * 1.6),
      EstadoNucleo.escucha => 0.02 + nivel * 0.12,
      EstadoNucleo.piensa => 0.03 * math.sin(segundos * 4),
      EstadoNucleo.habla => 0.10 * math.sin(segundos * 6),
    };

    final puntos = <Offset>[];
    final colores = <Color>[];
    for (var i = 0; i < cantidad; i++) {
      final anillo = i % 3;
      final fraccion = i / cantidad;
      final angulo = fraccion * math.pi * 2 * (anillo == 1 ? -1 : 1) + segundos * velocidad * (0.6 + anillo * 0.25);
      final jitter = estado == EstadoNucleo.escucha ? math.sin(segundos * 18 + i) * nivel * radioBase * 0.18 : 0.0;
      final radio = radioBase * (0.55 + anillo * 0.22) * (1 + respiracion) + jitter;
      puntos.add(centro + Offset(math.cos(angulo), math.sin(angulo)) * radio);
      colores.add(_colores[(i + (estado == EstadoNucleo.piensa ? 1 : 0)) % _colores.length]);
    }

    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < puntos.length; i++) {
      for (var j = i + 1; j < puntos.length; j += 3) {
        final distancia = (puntos[i] - puntos[j]).distance;
        if (distancia < radioBase * 0.72) {
          final alpha = (1 - distancia / (radioBase * 0.72)) * 0.35;
          linea.color = colores[i].withValues(alpha: alpha);
          canvas.drawLine(puntos[i], puntos[j], linea);
        }
      }
    }

    final punto = Paint();
    for (var i = 0; i < puntos.length; i++) {
      punto.color = colores[i].withValues(alpha: 0.9);
      final tamano = 2.2 + (i % 3) * 0.7 + (estado == EstadoNucleo.habla ? 1.2 : 0);
      canvas.drawCircle(puntos[i], tamano, punto);
    }

    final halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = (estado == EstadoNucleo.piensa ? AuraColors.violeta : AuraColors.cian)
          .withValues(alpha: 0.45);
    canvas.drawCircle(centro, radioBase * (1.15 + respiracion), halo);
  }

  @override
  bool shouldRepaint(covariant _PintorNucleo old) => true;
}
