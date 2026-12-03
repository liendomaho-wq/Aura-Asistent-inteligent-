import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/base_datos.dart';
import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../security/guardia.dart';
import '../settings/ajustes.dart';

class PantallaNotas extends ConsumerStatefulWidget {
  const PantallaNotas({super.key});

  @override
  ConsumerState<PantallaNotas> createState() => _PantallaNotasState();
}

class _PantallaNotasState extends ConsumerState<PantallaNotas> {
  final _busca = TextEditingController();
  final _titulo = TextEditingController();
  final _contenido = TextEditingController();
  List<Nota> _notas = const [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _busca.dispose();
    _titulo.dispose();
    _contenido.dispose();
    super.dispose();
  }

  Future<void> _cargar([String consulta = '']) async {
    final db = ref.read(baseDatosProvider);
    final lista = consulta.trim().isEmpty
        ? await db.ultimasNotas(limite: 40)
        : await db.buscarNotas(consulta, limite: 40);
    if (mounted) setState(() => _notas = lista);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Notas')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            controller: _busca,
            decoration: const InputDecoration(labelText: 'Buscar'),
            onSubmitted: _cargar,
          ),
          const SizedBox(height: 12),
          TextField(controller: _titulo, decoration: const InputDecoration(labelText: 'Título')),
          const SizedBox(height: 8),
          TextField(controller: _contenido, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Contenido')),
          const SizedBox(height: 8),
          FilledButton(onPressed: _crear, child: const Text('Guardar nota')),
          const SizedBox(height: 12),
          if (_notas.isEmpty)
            const Text('No hay notas.', style: TextStyle(color: AuraColors.textoSuave))
          else
            for (final nota in _notas)
              Card(
                color: AuraColors.superficie,
                child: ListTile(
                  title: Text(nota.titulo),
                  subtitle: Text(nota.contenido, maxLines: 3, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: AuraColors.peligro),
                    onPressed: () => _borrar(nota),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _crear() async {
    final titulo = _titulo.text.trim();
    final contenido = _contenido.text.trim();
    if (titulo.isEmpty && contenido.isEmpty) return;
    await ref.read(baseDatosProvider).crearNota(
          titulo.isEmpty ? 'Nota' : titulo,
          contenido,
        );
    _titulo.clear();
    _contenido.clear();
    await _cargar(_busca.text);
  }

  Future<void> _borrar(Nota nota) async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Borrar nota',
      detalle: '¿Borro «${nota.titulo}»? No se puede deshacer.',
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
    if (!ok) return;
    await ref.read(baseDatosProvider).borrarNota(nota.id);
    await _cargar(_busca.text);
  }
}
