import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/proveedores.dart';
import '../../core/theme.dart';
import '../cards/tarjeta.dart';
import '../cards/vista_tarjeta.dart';
import '../fase2/pantallas_fase2.dart';
import '../fase3/logica_fase3.dart';
import '../fase3/pantalla_rutinas.dart';
import '../fase4/pantalla_lugares.dart';
import '../fase5/pantalla_fase5.dart';
import '../v15/pantalla_v15.dart';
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
import '../../tools/herramientas_fase2.dart';

class PantallaAura extends ConsumerStatefulWidget {
  const PantallaAura({super.key});

  @override
  ConsumerState<PantallaAura> createState() => _PantallaAuraState();
}

class _PantallaAuraState extends ConsumerState<PantallaAura> with WidgetsBindingObserver {
  final _campo = TextEditingController();
  final _foco = FocusNode();
  bool _oyendo = false;
  bool _preparandoOye = false;
  DateTime? _ultimoAvisoBateria;
  String? _ultimoRecorte;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _alVolver());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _campo.dispose();
    _foco.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _alVolver();
  }

  Future<void> _alVolver() async {
    if (!mounted) return;
    final nativo = ref.read(nativoProvider);
    try {
      if (await nativo.pedirEscuchar()) {
        await ref.read(estadoProvider.notifier).escucharAhora(confirmar: _confirmar, navegar: _navegar);
      }
      await _avisarBateria();
      await _portapapeles();
      await _textoSeleccionado();
      final compartido = await nativo.compartidoPendiente();
      if (compartido == null || !mounted) return;
      final texto = compartido['texto'] ?? '';
      final ruta = compartido['ruta'] ?? '';
      final cuerpo = [
        if (texto.isNotEmpty) texto,
        if (ruta.isNotEmpty) 'Archivo guardado en la carpeta privada de Aura:\n$ruta',
      ].join('\n\n');
      await ref.read(estadoProvider.notifier).mostrar(
            Tarjeta(tipo: 'texto', titulo: 'Compartido con Aura', datos: {'texto': cuerpo.isEmpty ? 'No llegó contenido.' : cuerpo}),
            texto.isNotEmpty ? 'Recibí un texto compartido.' : 'Guardé el archivo compartido. No es todo el teléfono, es la copia de Aura.',
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No pude leer lo compartido: $e')));
      }
    }
  }

  Future<void> _alternarOye(bool activo) async {
    final activacion = ref.read(activacionProvider);
    final nativo = ref.read(nativoProvider);
    if (!activo) {
      await activacion.cerrar();
      await nativo.detenerEscucha();
      if (mounted) setState(() => _oyendo = false);
      return;
    }
    setState(() => _preparandoOye = true);
    final fallo = await activacion.preparar();
    if (fallo != null) {
      if (mounted) {
        setState(() => _preparandoOye = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(fallo)));
      }
      return;
    }
    final estado = await nativo.iniciarEscucha();
    await activacion.empezar(() {
      ref.read(estadoProvider.notifier).escucharAhora(confirmar: _confirmar, navegar: _navegar);
    });
    if (!mounted) return;
    setState(() {
      _preparandoOye = false;
      _oyendo = true;
    });
    final encima = estado['superposicion'] == true;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(encima
          ? 'Escucho «Oye Aura» mientras la notificación siga activa. El botón flotante está visible.'
          : 'Escucho «Oye Aura» mientras la notificación siga activa. Sin permiso de dibujar encima no hay botón flotante.'),
    ));
  }

  Future<void> _portapapeles() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final texto = data?.text?.trim() ?? '';
      if (texto.isEmpty || texto == _ultimoRecorte || texto.length > 2000) return;
      _ultimoRecorte = texto;
      await ref.read(baseDatosProvider).guardarRecorte(texto);
    } catch (_) {
      // Android a veces no deja leer el portapapeles. No invento un historial.
    }
  }

  Future<void> _textoSeleccionado() async {
    try {
      final dato = await ref.read(nativoProvider).puenteOpcional('textoSeleccionado');
      final texto = dato?['texto']?.toString() ?? '';
      if (texto.isEmpty || !mounted) return;
      await ref.read(estadoProvider.notifier).mostrar(
            Tarjeta(tipo: 'texto', titulo: 'Texto seleccionado', datos: {'texto': texto}),
            'Recibí el texto que seleccionó. No lo publiqué.',
          );
    } catch (_) {}
  }

  Future<void> _avisarBateria() async {
    try {
      final rutinas = await ref.read(baseDatosProvider).listarRutinas();
      final conUmbral = rutinas.where((r) => r.umbralBateria != null && r.activa).toList();
      if (conUmbral.isEmpty) return;
      final previo = _ultimoAvisoBateria;
      if (previo != null && DateTime.now().difference(previo) < const Duration(minutes: 30)) return;
      final nivel = (await ref.read(nativoProvider).bateria())['nivel'];
      if (nivel is! num) return;
      final tocadas = conUmbral.where((r) => disparaPorBateria(nivel: nivel.toInt(), umbral: r.umbralBateria)).toList();
      if (tocadas.isEmpty || !mounted) return;
      _ultimoAvisoBateria = DateTime.now();
      await ref.read(estadoProvider.notifier).mostrar(
            Tarjeta(
              tipo: 'rutina',
              titulo: 'Batería baja',
              datos: {'texto': 'La batería está al ${nivel.toInt()} %. Estas rutinas no se ejecutaron solas:\n${tocadas.map((r) => r.nombre).join('\n')}'},
              acciones: [
                for (final r in tocadas.take(3))
                  AccionTarjeta.herramienta('Ejecutar ${r.nombre}', 'ejecutar_rutina', {'nombre': r.nombre}),
              ],
            ),
            'La batería está al ${nivel.toInt()} por ciento. Hay rutinas que puedo ejecutar si usted lo confirma.',
          );
    } catch (_) {
      // Si la batería no se lee, no invento un aviso.
    }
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
      case 'pomodoro':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaPomodoro()));
        return null;
      case 'grabar':
        return Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const PantallaGrabacion()));
      case 'asistente':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaAsistente()));
        return null;
      case 'rutinas':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaRutinas()));
        return null;
      case 'lugares':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaLugares()));
        return null;
      case 'trabajo':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaTrabajo()));
        return null;
      case 'borradores':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaBorradores()));
        return null;
      case 'estudio':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaEstudio()));
        return null;
      case 'qr_generar':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaCodigoQr()));
        return null;
      case 'respirar':
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const PantallaRespirar()));
        return null;
      case 'pdf':
        return elegirPdf();
      default:
        if (ruta.startsWith('responder:')) {
          final clave = ruta.substring('responder:'.length);
          final texto = await _pedirTexto();
          if (texto == null || texto.trim().isEmpty) return null;
          await ref.read(estadoProvider.notifier).pulsarAccion(
                AccionTarjeta.herramienta('Responder', 'responder_notificacion', {'clave': clave, 'texto': texto.trim()}),
                confirmar: _confirmar,
                navegar: _navegar,
              );
        }
        return null;
    }
  }

  Future<String?> _pedirTexto() {
    final campo = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Respuesta'),
        content: TextField(controller: campo, decoration: const InputDecoration(hintText: 'Texto que se enviará')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(contexto, campo.text), child: const Text('Usar este texto')),
        ],
      ),
    );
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
                subtitle: Text('Versión 1.5'),
              ),
              ListTile(leading: const Icon(Icons.note_alt_outlined), title: const Text('Notas'), onTap: () => _abrir('notas')),
              ListTile(leading: const Icon(Icons.alarm_outlined), title: const Text('Recordatorios'), onTap: () => _abrir('recordatorios')),
              ListTile(leading: const Icon(Icons.timer_outlined), title: const Text('Pomodoro'), onTap: () => _abrir('pomodoro')),
              ListTile(leading: const Icon(Icons.mic_outlined), title: const Text('Grabar y transcribir'), onTap: () => _abrir('grabar')),
              ListTile(leading: const Icon(Icons.payments_outlined), title: const Text('Gastos'), onTap: () => _abrir('gastos')),
              ListTile(leading: const Icon(Icons.document_scanner_outlined), title: const Text('Leer texto'), onTap: () => _abrir('ocr')),
              ListTile(leading: const Icon(Icons.qr_code_scanner), title: const Text('Código QR'), onTap: () => _abrir('qr')),
              ListTile(leading: const Icon(Icons.account_tree_outlined), title: const Text('Rutinas'), onTap: () => _abrir('rutinas')),
              ListTile(leading: const Icon(Icons.place_outlined), title: const Text('Lugares'), onTap: () => _abrir('lugares')),
              ListTile(leading: const Icon(Icons.work_outline), title: const Text('Trabajo'), onTap: () => _abrir('trabajo')),
              ListTile(leading: const Icon(Icons.edit_note), title: const Text('Borradores'), onTap: () => _abrir('borradores')),
              ListTile(leading: const Icon(Icons.school_outlined), title: const Text('Estudio'), onTap: () => _abrir('estudio')),
              ListTile(leading: const Icon(Icons.record_voice_over_outlined), title: const Text('Asistente predeterminado'), onTap: () => _abrir('asistente')),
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
                  const Text('Oye Aura', style: TextStyle(fontSize: 12, color: AuraColors.textoSuave)),
                  Switch(
                    value: _oyendo,
                    onChanged: _preparandoOye ? null : _alternarOye,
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
    final resultado = await _navegar(ruta);
    if (ruta == 'grabar' && resultado != null && resultado.trim().isNotEmpty) {
      await ref.read(estadoProvider.notifier).mostrar(
            Tarjeta(tipo: 'acta', titulo: 'Transcripción', datos: {'texto': resultado}),
            resultado.length > 180 ? '${resultado.substring(0, 180)}…' : resultado,
          );
    }
  }
}
