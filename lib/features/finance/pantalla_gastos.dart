import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/base_datos.dart';
import '../../core/proveedores.dart';
import '../../core/theme.dart';
import 'tasa_dolar.dart';

class PantallaGastos extends ConsumerStatefulWidget {
  const PantallaGastos({super.key});

  @override
  ConsumerState<PantallaGastos> createState() => _PantallaGastosState();
}

class _PantallaGastosState extends ConsumerState<PantallaGastos> {
  final _monto = TextEditingController();
  final _descripcion = TextEditingController();
  String _moneda = 'USD';
  String _categoria = 'otro';
  List<Gasto> _gastos = const [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _monto.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final desde = DateTime.now().subtract(const Duration(days: 30));
    final lista = await ref.read(baseDatosProvider).gastosDesde(desde);
    if (mounted) setState(() => _gastos = lista);
  }

  @override
  Widget build(BuildContext context) {
    final formato = DateFormat('d MMM', 'es');
    final porCategoria = <String, double>{};
    for (final gasto in _gastos) {
      final usd = gasto.montoUsd ?? (gasto.moneda == 'USD' ? gasto.monto : 0);
      porCategoria[gasto.categoria] = (porCategoria[gasto.categoria] ?? 0) + usd;
    }
    final entradas = porCategoria.entries.toList();
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Gastos')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const Text(
            'Los bolívares se guardan como los escribió. El equivalente en dólares solo aparece si la tasa se consultó al registrar el gasto.',
            style: TextStyle(color: AuraColors.textoSuave, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: TextField(controller: _monto, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monto'))),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _moneda,
                items: const [
                  DropdownMenuItem(value: 'USD', child: Text('USD')),
                  DropdownMenuItem(value: 'VES', child: Text('Bs')),
                ],
                onChanged: (v) => setState(() => _moneda = v ?? 'USD'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(controller: _descripcion, decoration: const InputDecoration(labelText: 'Descripción')),
          const SizedBox(height: 8),
          DropdownButton<String>(
            isExpanded: true,
            value: _categoria,
            items: [
              for (final c in categoriasGasto) DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) => setState(() => _categoria = v ?? 'otro'),
          ),
          FilledButton(onPressed: _guardar, child: const Text('Registrar')),
          const SizedBox(height: 16),
          if (entradas.isNotEmpty)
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
                        BarChartRodData(toY: entradas[i].value, width: 16, color: AuraColors.dorado, borderRadius: BorderRadius.circular(6)),
                      ]),
                  ],
                ),
              ),
            ),
          for (final e in entradas)
            Text('${e.key}: ${e.value.toStringAsFixed(2)} USD', style: const TextStyle(color: AuraColors.textoSuave)),
          const SizedBox(height: 8),
          if (_gastos.isEmpty)
            const Text('Sin gastos en los últimos 30 días.')
          else
            for (final gasto in _gastos)
              ListTile(
                title: Text('${gasto.monto.toStringAsFixed(2)} ${gasto.moneda} · ${gasto.descripcion}'),
                subtitle: Text('${gasto.categoria} · ${formato.format(gasto.fecha)}${gasto.montoUsd == null ? '' : ' · ${gasto.montoUsd!.toStringAsFixed(2)} USD'}'),
              ),
        ],
      ),
    );
  }

  Future<void> _guardar() async {
    final monto = double.tryParse(_monto.text.trim().replaceAll(',', '.'));
    if (monto == null || monto <= 0) return;
    await ref.read(baseDatosProvider).registrarGasto(GastosCompanion.insert(
          monto: monto,
          moneda: _moneda,
          descripcion: _descripcion.text.trim().isEmpty ? 'Gasto' : _descripcion.text.trim(),
          categoria: _categoria,
          fecha: DateTime.now(),
          montoUsd: _moneda == 'USD' ? Value(monto) : const Value.absent(),
        ));
    _monto.clear();
    _descripcion.clear();
    await _cargar();
  }
}
