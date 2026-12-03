import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../security/guardia.dart';
import '../settings/ajustes.dart';

class PantallaLugares extends ConsumerStatefulWidget {
  const PantallaLugares({super.key});

  @override
  ConsumerState<PantallaLugares> createState() => _PantallaLugaresState();
}

class _PantallaLugaresState extends ConsumerState<PantallaLugares> {
  List<({int id, String nombre, double lat, double lon, double? precision})> _lista = const [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final filas = await ref.read(baseDatosProvider).listarLugares();
    if (!mounted) return;
    setState(() {
      _lista = [
        for (final fila in filas)
          (id: fila.id, nombre: fila.nombre, lat: fila.latitud, lon: fila.longitud, precision: fila.precisionMetros),
      ];
    });
  }

  Future<void> _borrar(int id, String nombre) async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Borrar lugar',
      detalle: 'Se borrará «$nombre» de este teléfono.',
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
    if (!ok) return;
    await ref.read(baseDatosProvider).borrarLugar(id);
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuraColors.fondoFin,
      appBar: AppBar(title: const Text('Lugares')),
      body: _lista.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay lugares guardados. Desde el chat diga «guarda este lugar como casa». La posición es aproximada y no se sube.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Coordenadas locales. Aura no las publica ni las sigue en segundo plano.'),
                ),
                for (final lugar in _lista)
                  ListTile(
                    title: Text(lugar.nombre),
                    subtitle: Text(
                      '${lugar.lat.toStringAsFixed(5)}, ${lugar.lon.toStringAsFixed(5)}'
                      '${lugar.precision == null ? '' : '\nPrecisión al guardar: ${lugar.precision!.round()} metros'}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _borrar(lugar.id, lugar.nombre),
                    ),
                    onTap: () => launchUrl(
                      Uri.parse('geo:${lugar.lat},${lugar.lon}?q=${lugar.lat},${lugar.lon}'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
              ],
            ),
    );
  }
}
