import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform/aura_nativo.dart';
import '../../core/proveedores.dart';
import '../../core/theme.dart';

/// Estado de cada permiso especial y el ajuste exacto que lo concede.
class PantallaPermisos extends ConsumerStatefulWidget {
  const PantallaPermisos({super.key});

  @override
  ConsumerState<PantallaPermisos> createState() => _PantallaPermisosState();
}

class _PantallaPermisosState extends ConsumerState<PantallaPermisos> {
  Map<String, bool> _estado = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _leer();
  }

  Future<void> _leer() async {
    try {
      final mapa = await ref.read(nativoProvider).estadoEspeciales();
      if (mounted) setState(() => _estado = mapa);
    } on NativoException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Permisos especiales')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const _GuiaRestringidos(),
          if (_error != null) Text(_error!, style: const TextStyle(color: AuraColors.peligro)),
          for (final item in _items)
            _FilaPermiso(
              item: item,
              concedido: _estado[item.clave],
              alAbrir: () async {
                await ref.read(nativoProvider).abrirAjuste(item.ajuste);
                await _leer();
              },
            ),
        ],
      ),
    );
  }
}

class _ItemPermiso {
  const _ItemPermiso(this.clave, this.ajuste, this.titulo, this.explicacion, this.restringido);
  final String clave;
  final String ajuste;
  final String titulo;
  final String explicacion;
  final bool restringido;
}

const _items = [
  _ItemPermiso('accesibilidad', 'accesibilidad', 'Accesibilidad', 'Permite acciones globales y, solo cuando usted lo confirma, leer el texto visible. No se guarda. Si lo activó en una versión anterior, desactívelo y actívelo de nuevo.', true),
  _ItemPermiso('acceso_notificaciones', 'acceso_notificaciones', 'Acceso a notificaciones', 'Permite leer las notificaciones activas para resumirlas. No se guardan en disco.', true),
  _ItemPermiso('superposicion', 'superposicion', 'Dibujar encima', 'Si lo concede y activa «Oye Aura», aparece un botón flotante. Sin el permiso, la escucha puede seguir con la notificación, pero el botón no se muestra.', false),
  _ItemPermiso('acceso_uso', 'acceso_uso', 'Acceso de uso', 'Permite ver qué apps estuvieron en primer plano hoy. Sin este permiso esa cifra no aparece.', false),
  _ItemPermiso('alarmas_exactas', 'alarmas_exactas', 'Alarmas exactas', 'Sin este permiso los recordatorios se programan de forma aproximada y se lo digo.', false),
  _ItemPermiso('no_molestar', 'no_molestar', 'No molestar', 'Permite cambiar el modo no molestar cuando usted lo pide.', false),
  _ItemPermiso('escribir_ajustes', 'escribir_ajustes', 'Modificar ajustes del sistema', 'Sin este permiso el brillo solo cambia dentro de Aura, no en todo el teléfono.', false),
  _ItemPermiso('administrador', 'administrador', 'Administrador del dispositivo', 'Solo se usa para bloquear la pantalla si la accesibilidad no está activa. No borra datos.', false),
];

class _FilaPermiso extends StatelessWidget {
  const _FilaPermiso({required this.item, required this.concedido, required this.alAbrir});
  final _ItemPermiso item;
  final bool? concedido;
  final VoidCallback alAbrir;

  @override
  Widget build(BuildContext context) {
    final texto = concedido == null ? 'Sin leer' : (concedido! ? 'Concedido' : 'No concedido');
    return Card(
      color: AuraColors.superficie,
      child: ListTile(
        title: Text(item.titulo),
        subtitle: Text('${item.explicacion}\n$texto'),
        isThreeLine: true,
        trailing: IconButton(onPressed: alAbrir, icon: const Icon(Icons.open_in_new, color: AuraColors.cian)),
      ),
    );
  }
}

class _GuiaRestringidos extends StatelessWidget {
  const _GuiaRestringidos();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AuraColors.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AuraColors.dorado.withValues(alpha: 0.4)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ajustes restringidos', style: TextStyle(color: AuraColors.dorado, fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          Text('En Android 13 y 14, una app instalada fuera de Play Store no puede activar Accesibilidad ni el acceso a notificaciones hasta que usted lo permita:'),
          SizedBox(height: 8),
          Text('1. Ajustes → Aplicaciones → Aura Asistente Inteligente'),
          Text('2. Toque los tres puntos de arriba a la derecha'),
          Text('3. Toque «Permitir ajustes restringidos»'),
          Text('4. Vuelva aquí y abra el permiso'),
        ],
      ),
    );
  }
}
