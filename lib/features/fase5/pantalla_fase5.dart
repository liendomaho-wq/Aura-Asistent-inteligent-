import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../security/guardia.dart';
import '../settings/ajustes.dart';
import 'logica_fase5.dart';

class PantallaTrabajo extends ConsumerStatefulWidget {
  const PantallaTrabajo({super.key});
  @override
  ConsumerState<PantallaTrabajo> createState() => _PantallaTrabajoState();
}

class _PantallaTrabajoState extends ConsumerState<PantallaTrabajo> {
  List<({int id, String nombre, String? contacto})> _clientes = const [];
  List<({int id, String titulo, String cliente, String estado, String precio})> _trabajos = const [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final db = ref.read(baseDatosProvider);
    final clientes = await db.listarClientes();
    final trabajos = await db.listarTrabajos();
    if (!mounted) return;
    setState(() {
      _clientes = [for (final c in clientes) (id: c.id, nombre: c.nombre, contacto: c.contacto)];
      _trabajos = [
        for (final t in trabajos)
          (
            id: t.id,
            titulo: t.titulo,
            cliente: clientes.where((c) => c.id == t.clienteId).map((c) => c.nombre).firstOrNull ?? 'sin cliente',
            estado: t.estado,
            precio: t.monto == null ? 'sin monto' : '${t.monto} ${t.moneda}',
          ),
      ];
    });
  }

  Future<void> _nuevoCliente() async {
    final nombre = TextEditingController();
    final contacto = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Cliente'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombre, decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(controller: contacto, decoration: const InputDecoration(labelText: 'Teléfono o correo')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(contexto, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok != true || nombre.text.trim().length < 2) return;
    await ref.read(baseDatosProvider).crearCliente(nombre.text.trim(), contacto: contacto.text.trim().isEmpty ? null : contacto.text.trim());
    await _cargar();
  }

  Future<void> _borrarTrabajo(int id, String titulo) async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Borrar trabajo',
      detalle: 'Se borrará «$titulo» y sus marcas de tiempo. Aura no publica nada.',
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
    if (!ok) return;
    await ref.read(baseDatosProvider).borrarTrabajo(id);
    await _cargar();
  }

  Future<void> _exportar() async {
    final db = ref.read(baseDatosProvider);
    final trabajos = await db.listarTrabajos();
    final clientes = await db.listarClientes();
    if (trabajos.isEmpty || !mounted) return;
    final ok = await confirmarAccion(
      context,
      titulo: 'Exportar trabajos',
      detalle: avisoNoPublica,
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
    if (!ok || !mounted) return;
    final csv = csvTabla(
      ['cliente', 'titulo', 'estado', 'monto', 'moneda'],
      [
        for (final t in trabajos)
          [
            clientes.where((c) => c.id == t.clienteId).map((c) => c.nombre).firstOrNull ?? '',
            t.titulo,
            t.estado,
            '${t.monto ?? ''}',
            t.moneda,
          ],
      ],
    );
    await SharePlus.instance.share(ShareParams(text: csv, title: 'Aura trabajos'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuraColors.fondoFin,
      appBar: AppBar(
        title: const Text('Trabajo'),
        actions: [
          IconButton(onPressed: _exportar, icon: const Icon(Icons.ios_share)),
          IconButton(onPressed: _nuevoCliente, icon: const Icon(Icons.person_add_alt)),
        ],
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Clientes, montos y horas quedan en este teléfono. Marcar cobrado no mueve dinero ni emite factura. Aura no publica en redes.'),
          ),
          if (_clientes.isEmpty) const ListTile(title: Text('No hay clientes.')),
          for (final cliente in _clientes)
            ListTile(title: Text(cliente.nombre), subtitle: Text(cliente.contacto ?? 'Sin contacto')),
          const Divider(),
          if (_trabajos.isEmpty) const ListTile(title: Text('No hay trabajos.')),
          for (final trabajo in _trabajos)
            ListTile(
              title: Text(trabajo.titulo),
              subtitle: Text('${trabajo.cliente}\n${trabajo.estado} · ${trabajo.precio}'),
              isThreeLine: true,
              trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _borrarTrabajo(trabajo.id, trabajo.titulo)),
            ),
        ],
      ),
    );
  }
}

class PantallaBorradores extends ConsumerStatefulWidget {
  const PantallaBorradores({super.key});
  @override
  ConsumerState<PantallaBorradores> createState() => _PantallaBorradoresState();
}

class _PantallaBorradoresState extends ConsumerState<PantallaBorradores> {
  List<({int id, String titulo, String cuerpo})> _lista = const [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final filas = await ref.read(baseDatosProvider).listarBorradoresTexto();
    if (!mounted) return;
    setState(() => _lista = [for (final b in filas) (id: b.id, titulo: b.titulo, cuerpo: b.cuerpo)]);
  }

  Future<void> _nuevo() async {
    final titulo = TextEditingController();
    final cuerpo = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Borrador'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titulo, decoration: const InputDecoration(labelText: 'Título')),
            TextField(controller: cuerpo, decoration: const InputDecoration(labelText: 'Texto'), maxLines: 4),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(contexto, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok != true || titulo.text.trim().isEmpty) return;
    await ref.read(baseDatosProvider).crearBorradorTexto(titulo.text.trim(), cuerpo.text.trim());
    await _cargar();
  }

  Future<void> _borrar(int id, String titulo) async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Borrar borrador',
      detalle: 'Se borrará «$titulo».',
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
    if (!ok) return;
    await ref.read(baseDatosProvider).borrarBorradorTexto(id);
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuraColors.fondoFin,
      appBar: AppBar(title: const Text('Borradores'), actions: [IconButton(onPressed: _nuevo, icon: const Icon(Icons.add))]),
      body: _lista.isEmpty
          ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No hay textos. Aura no los publica en redes.', textAlign: TextAlign.center)))
          : ListView(
              children: [
                for (final b in _lista)
                  ListTile(
                    title: Text(b.titulo),
                    subtitle: Text('${contarPalabras(b.cuerpo)} palabras · unos ${minutosLectura(contarPalabras(b.cuerpo))} min a 200 por minuto'),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _borrar(b.id, b.titulo)),
                  ),
              ],
            ),
    );
  }
}

class PantallaEstudio extends ConsumerStatefulWidget {
  const PantallaEstudio({super.key});
  @override
  ConsumerState<PantallaEstudio> createState() => _PantallaEstudioState();
}

class _PantallaEstudioState extends ConsumerState<PantallaEstudio> {
  List<({int id, String frente, String cuando})> _lista = const [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final filas = await ref.read(baseDatosProvider).listarTarjetasEstudio();
    if (!mounted) return;
    setState(() {
      _lista = [
        for (final t in filas)
          (id: t.id, frente: t.frente, cuando: '${t.proxima.year}-${t.proxima.month.toString().padLeft(2, '0')}-${t.proxima.day.toString().padLeft(2, '0')}'),
      ];
    });
  }

  Future<void> _nueva() async {
    final frente = TextEditingController();
    final reverso = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Tarjeta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: frente, decoration: const InputDecoration(labelText: 'Pregunta')),
            TextField(controller: reverso, decoration: const InputDecoration(labelText: 'Respuesta')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(contexto, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok != true || frente.text.trim().isEmpty || reverso.text.trim().isEmpty) return;
    await ref.read(baseDatosProvider).crearTarjetaEstudio(frente.text.trim(), reverso.text.trim());
    await _cargar();
  }

  Future<void> _borrar(int id, String frente) async {
    final ok = await confirmarAccion(
      context,
      titulo: 'Borrar tarjeta',
      detalle: 'Se borrará «$frente».',
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
    if (!ok) return;
    await ref.read(baseDatosProvider).borrarTarjetaEstudio(id);
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuraColors.fondoFin,
      appBar: AppBar(title: const Text('Estudio'), actions: [IconButton(onPressed: _nueva, icon: const Icon(Icons.add))]),
      body: _lista.isEmpty
          ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No hay tarjetas. El repaso usa solo lo que usted escriba.', textAlign: TextAlign.center)))
          : ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Diga «repasar» en el chat. «La sabía» vale 5 y «no la sabía» vale 1. No hay cursos descargados.'),
                ),
                for (final t in _lista)
                  ListTile(
                    title: Text(t.frente),
                    subtitle: Text('Próxima: ${t.cuando}'),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _borrar(t.id, t.frente)),
                  ),
              ],
            ),
    );
  }
}
