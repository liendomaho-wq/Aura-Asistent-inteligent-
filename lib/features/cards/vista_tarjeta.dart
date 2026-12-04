import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import 'tarjeta.dart';

/// Dibuja una tarjeta según su tipo. El contenido viene de datos reales.
class VistaTarjeta extends StatelessWidget {
  const VistaTarjeta({super.key, required this.tarjeta, required this.alPulsar});

  final Tarjeta tarjeta;
  final void Function(AccionTarjeta accion) alPulsar;

  @override
  Widget build(BuildContext context) {
    final cuerpo = switch (tarjeta.tipo) {
      TiposTarjeta.hora => _Hora(datos: tarjeta.datos),
      TiposTarjeta.bateria => _Bateria(datos: tarjeta.datos),
      TiposTarjeta.salud => _Salud(datos: tarjeta.datos),
      TiposTarjeta.clima => _Clima(datos: tarjeta.datos),
      TiposTarjeta.notas => _Notas(datos: tarjeta.datos),
      TiposTarjeta.calendario => _Lista(datos: tarjeta.datos, clave: 'eventos', vacio: 'Sin eventos.'),
      TiposTarjeta.notificaciones => _Lista(datos: tarjeta.datos, clave: 'notificaciones', vacio: 'Sin notificaciones.'),
      TiposTarjeta.gastos => _Gastos(datos: tarjeta.datos),
      TiposTarjeta.dolar => _Dolar(datos: tarjeta.datos),
      TiposTarjeta.red => _Red(datos: tarjeta.datos),
      TiposTarjeta.calculo || TiposTarjeta.conversion => _Cifra(datos: tarjeta.datos),
      TiposTarjeta.barras => _Barras(datos: tarjeta.datos),
      TiposTarjeta.lista || TiposTarjeta.pasos => _Elementos(datos: tarjeta.datos, numerada: tarjeta.tipo == TiposTarjeta.pasos),
      _ => _Texto(datos: tarjeta.datos, esError: tarjeta.tipo == TiposTarjeta.error),
    };

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: AuraColors.superficie.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AuraColors.cian.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(tarjeta.titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AuraColors.dorado))),
              if (tarjeta.origen != null)
                Text(tarjeta.origen!, style: const TextStyle(fontSize: 11, color: AuraColors.textoSuave)),
            ],
          ),
          const SizedBox(height: 10),
          cuerpo,
          if (tarjeta.acciones.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final accion in tarjeta.acciones)
                  OutlinedButton(
                    onPressed: () => alPulsar(accion),
                    child: Text(accion.etiqueta),
                  ),
              ],
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 280.ms).slideY(begin: 0.08, curve: Curves.easeOut);
  }
}

class _Texto extends StatelessWidget {
  const _Texto({required this.datos, required this.esError});
  final Map<String, dynamic> datos;
  final bool esError;

  @override
  Widget build(BuildContext context) {
    final texto = datos['texto']?.toString() ?? datos['cuerpo']?.toString() ?? '';
    return Text(texto, style: TextStyle(height: 1.35, color: esError ? AuraColors.peligro : AuraColors.texto));
  }
}

class _Hora extends StatelessWidget {
  const _Hora({required this.datos});
  final Map<String, dynamic> datos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${datos['hora'] ?? ''}', style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w300, color: AuraColors.cian, letterSpacing: 1)),
        Text('${datos['fecha'] ?? ''}', style: const TextStyle(color: AuraColors.textoSuave)),
      ],
    );
  }
}

class _Bateria extends StatelessWidget {
  const _Bateria({required this.datos});
  final Map<String, dynamic> datos;

  @override
  Widget build(BuildContext context) {
    final nivel = (datos['nivel'] as num?)?.toDouble() ?? 0;
    final temp = datos['temperatura'];
    return Row(
      children: [
        SizedBox(
          width: 84,
          height: 84,
          child: CustomPaint(
            painter: _Anillo(progreso: (nivel / 100).clamp(0, 1), color: nivel < 20 ? AuraColors.peligro : AuraColors.cian),
            child: Center(child: Text('${nivel.toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w600))),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            '${datos['cargando'] == true ? 'Cargando' : 'En batería'}'
            '${datos['fuente'] != null && datos['fuente'] != 'ninguna' ? ' · ${datos['fuente']}' : ''}\n'
            'Salud: ${datos['salud'] ?? 'no informada'}\n'
            '${datos['voltaje'] is num ? 'Voltaje ${datos['voltaje']} mV\n' : ''}'
            '${datos['ciclos'] is int ? 'Ciclos: ${datos['ciclos']}\n' : 'Ciclos: Android no los informó\n'}'
            '${temp is num ? 'Temperatura ${temp.toStringAsFixed(1)} °C' : 'Temperatura no disponible'}',
            style: const TextStyle(height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _Anillo extends CustomPainter {
  _Anillo({required this.progreso, required this.color});
  final double progreso;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = AuraColors.textoSuave.withValues(alpha: 0.25);
    final arco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect.deflate(6), 0, math.pi * 2, false, base);
    canvas.drawArc(rect.deflate(6), -math.pi / 2, math.pi * 2 * progreso, false, arco);
  }

  @override
  bool shouldRepaint(covariant _Anillo old) => old.progreso != progreso;
}

class _Salud extends StatelessWidget {
  const _Salud({required this.datos});
  final Map<String, dynamic> datos;

  @override
  Widget build(BuildContext context) {
    final factores = (datos['factores'] as List?) ?? const [];
    final puntaje = datos['puntaje'];
    final medibles = [
      for (final f in factores)
        if (f is Map && f['puntos'] is num) Map<String, dynamic>.from(f),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(puntaje == null ? 'Sin medición' : '$puntaje', style: const TextStyle(fontSize: 42, color: AuraColors.cian)),
        if (datos['version'] != null) Text('${datos['version']}', style: const TextStyle(color: AuraColors.textoSuave)),
        if (medibles.isNotEmpty)
          SizedBox(
            height: 120,
            child: BarChart(
              BarChartData(
                maxY: 100,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                barGroups: [
                  for (var i = 0; i < medibles.length; i++)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: (medibles[i]['puntos'] as num).toDouble(),
                        width: 16,
                        color: AuraColors.violeta,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ]),
                ],
              ),
            ),
          ),
        for (final f in factores)
          if (f is Map)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${f['nombre']}: ${f['explicacion']}', style: const TextStyle(fontSize: 13, color: AuraColors.textoSuave)),
            ),
        if (datos['avisoUso'] != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('${datos['avisoUso']}', style: const TextStyle(fontSize: 13, color: AuraColors.textoSuave)),
          ),
        if (datos['uso'] is List)
          for (final app in (datos['uso'] as List).take(5))
            if (app is Map)
              Text('${app['nombre']}: ${app['minutos']} min en primer plano', style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

class _Clima extends StatelessWidget {
  const _Clima({required this.datos});
  final Map<String, dynamic> datos;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${datos['temperatura'] ?? '—'} °C', style: const TextStyle(fontSize: 40, color: AuraColors.cian)),
        Text('${datos['condicion'] ?? ''}', style: const TextStyle(fontSize: 16)),
        Text('Humedad ${datos['humedad'] ?? '—'} % · viento ${datos['viento'] ?? '—'} km/h', style: const TextStyle(color: AuraColors.textoSuave)),
        Text('Fuente: ${datos['fuente']}', style: const TextStyle(fontSize: 12, color: AuraColors.textoSuave)),
      ],
    );
  }
}

class _Notas extends StatelessWidget {
  const _Notas({required this.datos});
  final Map<String, dynamic> datos;
  @override
  Widget build(BuildContext context) {
    final notas = (datos['notas'] as List?) ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (datos['aviso'] != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('${datos['aviso']}', style: const TextStyle(fontSize: 12, color: AuraColors.textoSuave)),
          ),
        for (final n in notas)
          if (n is Map)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('${n['titulo']}\n${n['contenido']}', style: const TextStyle(height: 1.3)),
            ),
      ],
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista({required this.datos, required this.clave, required this.vacio});
  final Map<String, dynamic> datos;
  final String clave;
  final String vacio;
  @override
  Widget build(BuildContext context) {
    final items = (datos[clave] as List?) ?? const [];
    if (items.isEmpty) return Text(vacio);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items.take(8))
          if (item is Map)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(_linea(item), style: const TextStyle(height: 1.3)),
            ),
      ],
    );
  }

  String _linea(Map item) {
    if (item['titulo'] != null && item['inicio'] != null) {
      final inicio = DateTime.fromMillisecondsSinceEpoch((item['inicio'] as num).toInt());
      final hh = inicio.hour.toString().padLeft(2, '0');
      final mm = inicio.minute.toString().padLeft(2, '0');
      return '$hh:$mm  ${item['titulo']}';
    }
    final app = item['app'] ?? item['aplicacion'] ?? '';
    final titulo = item['titulo'] ?? '';
    final texto = item['texto'] ?? '';
    return '$app · $titulo ${texto == '' ? '' : '— $texto'}'.trim();
  }
}

class _Gastos extends StatelessWidget {
  const _Gastos({required this.datos});
  final Map<String, dynamic> datos;
  @override
  Widget build(BuildContext context) {
    final categorias = datos['porCategoria'];
    if (categorias is Map && categorias.isNotEmpty) {
      final entradas = categorias.entries.toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                barGroups: [
                  for (var i = 0; i < entradas.length; i++)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: (entradas[i].value as num).toDouble(),
                        width: 18,
                        color: AuraColors.dorado,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ]),
                ],
              ),
            ),
          ),
          for (final e in entradas)
            Text('${e.key}: ${formatearNumeroSuelto(e.value)} USD', style: const TextStyle(color: AuraColors.textoSuave)),
        ],
      );
    }
    return Text('${datos['monto'] ?? ''} ${datos['moneda'] ?? ''} · ${datos['categoria'] ?? ''}');
  }
}

String formatearNumeroSuelto(Object? valor) {
  if (valor is! num) return '—';
  return valor.toStringAsFixed(2);
}

class _Dolar extends StatelessWidget {
  const _Dolar({required this.datos});
  final Map<String, dynamic> datos;
  @override
  Widget build(BuildContext context) {
    final tasa = datos['tasa'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tasa is num ? tasa.toStringAsFixed(4) : '—', style: const TextStyle(fontSize: 36, color: AuraColors.dorado)),
        const Text('bolívares por dólar', style: TextStyle(color: AuraColors.textoSuave)),
        const SizedBox(height: 6),
        Text('${datos['fuente'] ?? ''}', style: const TextStyle(fontSize: 12)),
        Text('${datos['fecha'] ?? ''}', style: const TextStyle(fontSize: 12, color: AuraColors.textoSuave)),
        const SizedBox(height: 6),
        Text('${datos['aviso'] ?? ''}', style: const TextStyle(fontSize: 12, color: AuraColors.textoSuave)),
      ],
    );
  }
}

class _Red extends StatelessWidget {
  const _Red({required this.datos});
  final Map<String, dynamic> datos;
  @override
  Widget build(BuildContext context) {
    final tipos = (datos['tipos'] as List?)?.join(', ') ?? 'sin datos';
    final mbps = datos['mbps'];
    return Text(
      'Conexión: $tipos\n'
      'IP local: ${datos['ip'] ?? 'no disponible'}\n'
      'Latencia HTTP: ${datos['latenciaMs'] ?? 'no medida'} ms\n'
      'Muestra de velocidad: ${mbps is num ? '${mbps.toStringAsFixed(1)} Mb/s (${datos['muestraBytes']} bytes)' : 'no medida'}\n'
      '${datos['aviso'] ?? ''}',
      style: const TextStyle(height: 1.4),
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({required this.datos});
  final Map<String, dynamic> datos;
  @override
  Widget build(BuildContext context) {
    final resultado = datos['resultado']?.toString() ?? '';
    final detalle = datos['expresion'] ?? '${datos['valor'] ?? ''} ${datos['desde'] ?? ''}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(resultado, style: const TextStyle(fontSize: 36, color: AuraColors.cian)),
        Text('$detalle', style: const TextStyle(color: AuraColors.textoSuave)),
      ],
    );
  }
}

class _Barras extends StatelessWidget {
  const _Barras({required this.datos});
  final Map<String, dynamic> datos;
  @override
  Widget build(BuildContext context) {
    final series = datos['series'];
    if (series is! List || series.isEmpty) return _Texto(datos: datos, esError: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (datos['texto'] != null) Text('${datos['texto']}'),
        SizedBox(
          height: 120,
          child: BarChart(
            BarChartData(
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(show: false),
              barGroups: [
                for (var i = 0; i < series.length; i++)
                  if (series[i] is Map && series[i]['valor'] is num)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(toY: (series[i]['valor'] as num).toDouble(), width: 14, color: AuraColors.cian, borderRadius: BorderRadius.circular(4)),
                    ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Elementos extends StatelessWidget {
  const _Elementos({required this.datos, required this.numerada});
  final Map<String, dynamic> datos;
  final bool numerada;
  @override
  Widget build(BuildContext context) {
    final items = (datos['elementos'] as List?) ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (datos['texto'] != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('${datos['texto']}')),
        for (var i = 0; i < items.length; i++)
          Text('${numerada ? '${i + 1}. ' : '• '}${items[i]}', style: const TextStyle(height: 1.4)),
      ],
    );
  }
}
