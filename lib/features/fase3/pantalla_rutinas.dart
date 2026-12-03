import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../security/guardia.dart';
import '../settings/ajustes.dart';
import 'logica_fase3.dart';

class PantallaRutinas extends ConsumerStatefulWidget {
  const PantallaRutinas({super.key});

  @override
  ConsumerState<PantallaRutinas> createState() => _PantallaRutinasState();
}

class _PantallaRutinasState extends ConsumerState<PantallaRutinas> {
  List<({int id, String nombre, String detalle, int? umbral})> _lista = const [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final filas = await ref.read(baseDatosProvider).listarRutinas();
    if (!mounted) return;
    setState(() {
      _lista = [
        for (final fila in filas)
          (
            id: fila.id,
            nombre: fila.nombre,
            detalle: _detalle(fila.pasos),
            umbral: fila.umbralBateria,
          ),
      ];
    });
  }

  String _detalle(String json) {
    try {
      return pasosDesdeJson(json).map(describirPaso).join('\n');
    } on RutinaInvalida catch (e) {
      return e.mensaje;
    }
  }

  Future<void> _guardar(String nombre, List<Map<String, String>> pasos, int? umbral) async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Guardar $nombre',
      detalle: '${pasos.map((p) => describirPaso(interpretarPasos([p]).single)).join('\n')}\n\nNo se ejecuta sola.',
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
    if (!ok) return;
    await ref.read(baseDatosProvider).crearRutina(nombre, pasosAJson(interpretarPasos(pasos)), umbral);
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Rutinas')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Las rutinas se guardan en el teléfono. Al abrir Aura, si la batería está bajo el umbral, se lo aviso. No se ejecutan solas y no publican en redes.',
            style: TextStyle(color: AuraColors.textoSuave, height: 1.4),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _guardar('Noche', presetNoche, 20),
            child: const Text('Guardar preset Noche (avisa bajo 20 %)'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _guardar('Ahorro', presetAhorro, null),
            child: const Text('Guardar preset Ahorro'),
          ),
          const SizedBox(height: 16),
          if (_lista.isEmpty) const Text('Todavía no hay rutinas.'),
          for (final rutina in _lista)
            Card(
              color: AuraColors.superficie,
              child: ListTile(
                title: Text(rutina.nombre),
                subtitle: Text('${rutina.detalle}${rutina.umbral == null ? '' : '\nAviso si la batería baja de ${rutina.umbral} %.'}'),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await confirmarAccion(
                      context,
                      titulo: 'Borrar ${rutina.nombre}',
                      detalle: 'Se elimina del teléfono.',
                      conHuella: ref.read(ajustesProvider).exigirHuella,
                    );
                    if (!ok) return;
                    await ref.read(baseDatosProvider).borrarRutina(rutina.id);
                    await _cargar();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
