import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme.dart';

/// OCR con la cámara o la galería, o lectura de un código QR.
/// Devuelve el texto al cerrarse si se abrió desde una herramienta.
class PantallaVision extends StatefulWidget {
  const PantallaVision({super.key, required this.modo});

  /// `ocr` o `qr`.
  final String modo;

  @override
  State<PantallaVision> createState() => _PantallaVisionState();
}

class _PantallaVisionState extends State<PantallaVision> {
  String _texto = '';
  String? _aviso;
  bool _ocupado = false;
  bool _cerrado = false;

  @override
  Widget build(BuildContext context) {
    final esQr = widget.modo == 'qr';
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(esQr ? 'Código QR' : 'Leer texto')),
      body: esQr ? _qr() : _ocr(),
    );
  }

  Widget _ocr() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('El reconocimiento ocurre en el teléfono. La foto no se envía a un servidor.'),
        const SizedBox(height: 12),
        if (_aviso != null) Text(_aviso!, style: const TextStyle(color: AuraColors.peligro)),
        Row(
          children: [
            Expanded(child: FilledButton(onPressed: _ocupado ? null : () => _tomar(ImageSource.camera), child: const Text('Cámara'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(onPressed: _ocupado ? null : () => _tomar(ImageSource.gallery), child: const Text('Galería'))),
          ],
        ),
        const SizedBox(height: 16),
        if (_ocupado) const LinearProgressIndicator(),
        if (_texto.isNotEmpty) ...[
          SelectableText(_texto),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => Navigator.pop(context, _texto), child: const Text('Usar este texto')),
        ],
      ],
    );
  }

  Widget _qr() {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Apunte al código. Si la cámara no tiene permiso, se lo pido ahora.'),
        ),
        if (_aviso != null) Text(_aviso!, style: const TextStyle(color: AuraColors.peligro)),
        Expanded(
          child: MobileScanner(
            onDetect: (captura) {
              if (_cerrado) return;
              final valor = captura.barcodes.isEmpty ? null : captura.barcodes.first.rawValue;
              if (valor == null || valor.isEmpty) return;
              _cerrado = true;
              Navigator.pop(context, valor);
            },
          ),
        ),
      ],
    );
  }

  Future<void> _tomar(ImageSource origen) async {
    if (origen == ImageSource.camera) {
      final estado = await Permission.camera.request();
      if (!estado.isGranted) {
        setState(() => _aviso = 'Sin permiso de cámara no puedo leer el texto.');
        return;
      }
    }
    setState(() {
      _ocupado = true;
      _aviso = null;
    });
    try {
      final archivo = await ImagePicker().pickImage(source: origen, imageQuality: 85);
      if (archivo == null) {
        setState(() => _ocupado = false);
        return;
      }
      final lector = TextRecognizer(script: TextRecognitionScript.latin);
      try {
        final resultado = await lector.processImage(InputImage.fromFilePath(archivo.path));
        final texto = resultado.text.trim();
        setState(() {
          _texto = texto;
          _aviso = texto.isEmpty ? 'No encontré texto en la imagen.' : null;
          _ocupado = false;
        });
      } finally {
        await lector.close();
      }
    } catch (e) {
      setState(() {
        _ocupado = false;
        _aviso = 'No pude leer la imagen: $e';
      });
    }
  }
}
