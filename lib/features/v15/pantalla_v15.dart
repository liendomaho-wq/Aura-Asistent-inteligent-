import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme.dart';
import '../../tools/herramientas_v15.dart';

class PantallaCodigoQr extends StatelessWidget {
  const PantallaCodigoQr({super.key});

  @override
  Widget build(BuildContext context) {
    final datos = CargaQr.ultima;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Código QR')),
      body: Center(
        child: datos.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No hay contenido. Pida un código y vuelva a abrir esta pantalla.'),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(12),
                    child: QrImageView(data: datos, size: 220, backgroundColor: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'El código es el texto de abajo. No lo publiqué.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AuraColors.textoSuave),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class PantallaRespirar extends StatefulWidget {
  const PantallaRespirar({super.key});

  @override
  State<PantallaRespirar> createState() => _PantallaRespirarState();
}

class _PantallaRespirarState extends State<PantallaRespirar> {
  static const _fases = ['Inspire', 'Sostenga', 'Suelte'];
  static const _segundos = [4, 4, 6];
  int _fase = 0;
  int _resta = 4;
  Timer? _reloj;

  @override
  void initState() {
    super.initState();
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _resta -= 1;
        if (_resta <= 0) {
          _fase = (_fase + 1) % _fases.length;
          _resta = _segundos[_fase];
        }
      });
    });
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Respiración')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_fases[_fase], style: const TextStyle(fontSize: 32, color: AuraColors.cian)),
            const SizedBox(height: 8),
            Text('$_resta', style: const TextStyle(fontSize: 64, color: AuraColors.dorado)),
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Cuatro, cuatro y seis. El ritmo es el de esta pantalla. No es un ejercicio médico.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AuraColors.textoSuave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
