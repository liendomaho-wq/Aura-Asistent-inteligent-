import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../cards/tarjeta.dart';
import '../cards/vista_tarjeta.dart';
import '../finance/pantalla_gastos.dart';
import '../notes/pantalla_notas.dart';
import '../permissions/pantalla_permisos.dart';
import '../reminders/pantalla_recordatorios.dart';
import '../security/guardia.dart';
import '../settings/ajustes.dart';
import '../settings/pantalla_ajustes.dart';
import '../vision/pantalla_vision.dart';
import 'estado_aura.dart';
import 'nucleo_particulas.dart';

class PantallaAura extends ConsumerStatefulWidget {
  const PantallaAura({super.key});

  @override
  ConsumerState<PantallaAura> createState() => _PantallaAuraState();
}

class _PantallaAuraState extends ConsumerState<PantallaAura> {
  final _campo = TextEditingController();
  final _foco = FocusNode();

  @override
  void dispose() {
    _campo.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<bool> _confirmar(String titulo, String detalle) {
    if (!mounted) return Future.value(false);
    return confirmarAccion(
      context,
      titulo: titulo,
      detalle: detalle,
      conHuella: ref.read(ajustesProvider).exigirHuella,
    );
  }

  Future<String?> _navegar(String ruta) async {
    if (!mounted) return null;
    switch (ruta) {
      case 'ocr':
      case 'qr':
        return Navigator.push<String>(
          context,
          MaterialPageRoute(builder: (_) => PantallaVision(modo: ruta)),
        );
      case 'permisos':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaPermisos()));
        return null;
      case 'notas':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaNotas()));
        return null;
      case 'recordatorios':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaRecordatorios()));
        return null;
      case 'gastos':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaGastos()));
        return null;
      case 'ajustes':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaAjustes()));
        return null;
      default:
        return null;
    }
  }

  Future<void> _accion(AccionTarjeta accion) async {
    switch (accion.tipo) {
      case 'abrir_ajuste':
        await ref.read(nativoProvider).abrirAjuste('${accion.datos['ajuste']}');
      case 'abrir_url':
        final uri = Uri.tryParse('${accion.datos['url']}');
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      case 'copiar':
        await Clipboard.setData(ClipboardData(text: '${accion.datos['texto']}'));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copiado.')));
        }
      case 'pantalla':
        await _navegar('${accion.datos['ruta']}');
      case 'herramienta':
        await ref.read(estadoProvider.notifier).pulsarAccion(
              accion,
              confirmar: _confirmar,
              navegar: _navegar,
            );
    }
  }

  Future<void> _enviar() async {
    final texto = _campo.text;
    _campo.clear();
    _foco.unfocus();
    await ref.read(estadoProvider.notifier).enviar(texto, confirmar: _confirmar, navegar: _navegar);
  }

  @override
  Widget build(BuildContext context) {
    final ajustes = ref.watch(ajustesProvider);
    final estado = ref.watch(estadoProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: Drawer(
        backgroundColor: AuraColors.fondoFin,
        child: SafeArea(
          child: ListView(
            children: [
              const ListTile(
                title: Text('Aura Asistente Inteligente', style: TextStyle(color: AuraColors.dorado)),
                subtitle: Text('Versión 1.0'),
              ),
              ListTile(leading: const Icon(Icons.note_alt_outlined), title: const Text('Notas'), onTap: () => _abrir('notas')),
              ListTile(leading: const Icon(Icons.alarm_outlined), title: const Text('Recordatorios'), onTap: () => _abrir('recordatorios')),
              ListTile(leading: const Icon(Icons.payments_outlined), title: const Text('Gastos'), onTap: () => _abrir('gastos')),
              ListTile(leading: const Icon(Icons.document_scanner_outlined), title: const Text('Leer texto'), onTap: () => _abrir('ocr')),
              ListTile(leading: const Icon(Icons.qr_code_scanner), title: const Text('Código QR'), onTap: () => _abrir('qr')),
              ListTile(leading: const Icon(Icons.admin_panel_settings_outlined), title: const Text('Permisos especiales'), onTap: () => _abrir('permisos')),
              ListTile(leading: const Icon(Icons.tune), title: const Text('Ajustes'), onTap: () => _abrir('ajustes')),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
              child: Row(
                children: [
                  Builder(
                    builder: (contexto) => IconButton(
                      onPressed: () => Scaffold.of(contexto).openDrawer(),
                      icon: const Icon(Icons.menu, color: AuraColors.textoSuave),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      ajustes.nombreUsuario,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const Text('Offline', style: TextStyle(fontSize: 12, color: AuraColors.textoSuave)),
                  Switch(
                    value: ajustes.modoOffline,
                    onChanged: (v) => ref.read(ajustesProvider.notifier).actualizar(ajustes.copyWith(modoOffline: v)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 168,
              child: NucleoParticulas(estado: estado.nucleo, nivel: estado.nivel),
            ),
            if (estado.aviso.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(estado.aviso, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AuraColors.textoSuave)),
              ),
            if (estado.parcial.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Text(estado.parcial, textAlign: TextAlign.center),
              ),
            Expanded(
              child: estado.tarjetas.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Text(
                          'Diga o escriba lo que necesita. La hora, la batería, la linterna y los cálculos se resuelven en el teléfono. Lo demás usa el motor que tenga configurado, y se lo indico antes de enviar el texto.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AuraColors.textoSuave, height: 1.4),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      itemCount: estado.tarjetas.length,
                      itemBuilder: (context, i) => VistaTarjeta(tarjeta: estado.tarjetas[i], alPulsar: _accion),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: estado.ocupado
                        ? null
                        : () => ref.read(estadoProvider.notifier).alternarMicrofono(
                              confirmar: _confirmar,
                              navegar: _navegar,
                            ),
                    icon: Icon(
                      estado.escuchando ? Icons.mic : Icons.mic_none,
                      color: estado.escuchando ? AuraColors.cian : AuraColors.texto,
                      size: 30,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _campo,
                      focusNode: _foco,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _enviar(),
                      decoration: const InputDecoration(hintText: 'Escriba a Aura'),
                    ),
                  ),
                  IconButton(
                    onPressed: estado.ocupado ? null : _enviar,
                    icon: const Icon(Icons.send, color: AuraColors.dorado),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrir(String ruta) async {
    Navigator.pop(context);
    await _navegar(ruta);
  }
}
