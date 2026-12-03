import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/base_datos.dart';
import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../security/guardia.dart';
import '../settings/ajustes.dart';
import '../voice/estado_aura.dart';

class PantallaRecordatorios extends ConsumerStatefulWidget {
  const PantallaRecordatorios({super.key});

  @override
  ConsumerState<PantallaRecordatorios> createState() => _PantallaRecordatoriosState();
}

class _PantallaRecordatoriosState extends ConsumerState<PantallaRecordatorios> {
  List<Recordatorio> _lista = const [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final lista = await ref.read(baseDatosProvider).recordatoriosPendientes();
    if (mounted) setState(() => _lista = lista);
  }

  @override
  Widget build(BuildContext context) {
    final formato = DateFormat('EEE d MMM, HH:mm', 'es');
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Recordatorios')),
      body: _lista.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay recordatorios pendientes. Diga, por ejemplo, «recuérdame a las 8 llamar a mamá». Si el teléfono no permite alarmas exactas, se programan de forma aproximada y se lo digo.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final aviso in _lista)
                  Card(
                    color: AuraColors.superficie,
                    child: ListTile(
                      title: Text(aviso.texto),
                      subtitle: Text(
                        '${formato.format(aviso.fecha)} · ${aviso.exacto ? 'hora exacta' : 'hora aproximada'}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, color: AuraColors.peligro),
                        onPressed: () => _cancelar(aviso),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _cancelar(Recordatorio aviso) async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Cancelar recordatorio',
      detalle: '¿Cancelo «${aviso.texto}»?',
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
    if (!ok) return;
    await ref.read(baseDatosProvider).cancelarRecordatorio(aviso.id);
    await ref.read(avisosProvider).cancel(id: aviso.id);
    await _cargar();
  }
}
