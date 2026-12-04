import 'package:flutter/services.dart';

import '../core/db/base_datos.dart';
import '../core/seguridad/cifrado_memoria.dart';
import '../features/ai_engine/motor_ia.dart';
import '../features/cards/leer_respuesta.dart';
import '../features/cards/tarjeta.dart';
import '../features/settings/ajustes.dart';
import '../features/v15/logica_v15.dart';
import 'herramienta.dart';
import 'intencion_local.dart';

/// Lo que la pantalla muestra y lo que Aura dice.
class TurnoAura {
  const TurnoAura({
    required this.tarjetas,
    required this.voz,
    required this.origen,
    required this.salioDelTelefono,
    this.aviso,
  });

  final List<Tarjeta> tarjetas;
  final String voz;

  /// local, gemini, openrouter u ollama.
  final String origen;
  final bool salioDelTelefono;
  final String? aviso;
}

/// Decide si la frase se resuelve en el teléfono o con un motor, ejecuta la
/// herramienta y devuelve tarjetas reales. Nunca inventa el resultado.
class Orquestador {
  Orquestador({
    required this.motor,
    required this.herramientas,
    required this.base,
    required this.cifrado,
    required this.cargarPrompt,
  });

  final MotorIa motor;
  final List<Herramienta> herramientas;
  final BaseDatos base;
  final CifradoMemoria cifrado;
  final Future<String> Function() cargarPrompt;

  Herramienta? _porNombre(String nombre) {
    for (final h in herramientas) {
      if (h.nombre == nombre) return h;
    }
    return null;
  }

  List<Map<String, dynamic>> _esquemas() => [
        for (final h in herramientas)
          {
            'name': h.nombre,
            'description': h.descripcion,
            'parameters': h.esquemaParametros(),
          },
      ];

  Future<TurnoAura> atender(
    String texto,
    ContextoHerramienta ctx, {
    void Function(String parcial)? alLlegarTexto,
    DateTime? ahora,
  }) async {
    final limpio = texto.trim();
    if (limpio.isEmpty) {
      return const TurnoAura(
        tarjetas: [],
        voz: '',
        origen: 'local',
        salioDelTelefono: false,
      );
    }
    final local = detectarIntencion(limpio, ahora: ahora);
    if (local != null) {
      final resultado = await _ejecutar(local.herramienta, local.argumentos, ctx);
      await _recordar(ctx, limpio, resultado.voz);
      return TurnoAura(
        tarjetas: [resultado.tarjeta],
        voz: resultado.voz,
        origen: 'local',
        salioDelTelefono: false,
      );
    }
    return _conMotor(limpio, ctx, alLlegarTexto);
  }

  /// Ejecuta una herramienta por nombre (botones de una tarjeta).
  Future<TurnoAura> ejecutarNombrada(
    String nombre,
    Map<String, dynamic> argumentos,
    ContextoHerramienta ctx,
  ) async {
    final resultado = await _ejecutar(nombre, argumentos, ctx);
    return TurnoAura(
      tarjetas: [resultado.tarjeta],
      voz: resultado.voz,
      origen: 'local',
      salioDelTelefono: false,
    );
  }

  Future<ResultadoHerramienta> _ejecutar(
    String nombre,
    Map<String, dynamic> argumentos,
    ContextoHerramienta ctx,
  ) async {
    final herramienta = _porNombre(nombre);
    if (herramienta == null) {
      return ResultadoHerramienta.fallo(
        Tarjeta.error('No disponible', 'No tengo la función «$nombre».'),
        'Esa función no está en esta versión.',
      );
    }
    try {
      return await herramienta.ejecutar(argumentos, ctx);
    } catch (e) {
      return ResultadoHerramienta.fallo(
        Tarjeta.error('Error', 'No pude completar «$nombre»: $e'),
        'No pude completarlo.',
      );
    }
  }

  Future<TurnoAura> _conMotor(
    String texto,
    ContextoHerramienta ctx,
    void Function(String parcial)? alLlegarTexto,
  ) async {
    final ajustes = ctx.ajustes;
    final sistema = StringBuffer(await cargarPrompt())
      ..writeln()
      ..writeln('La persona se llama ${ajustes.nombreUsuario}. Trátela de usted y sea breve.')
      ..writeln(textoPersonalidad(ajustes.personalidad));
    final relacionadas = await base.buscarNotas(texto);
    if (relacionadas.isNotEmpty) {
      sistema.writeln('Notas del teléfono que coinciden por palabras. Úselas solo si vienen al caso. No invente el resto:');
      for (final nota in relacionadas.take(3)) {
        final cuerpo = nota.contenido.length > 180 ? nota.contenido.substring(0, 180) : nota.contenido;
        sistema.writeln('- ${nota.titulo}: $cuerpo');
      }
    }
    sistema
      ..writeln('Si necesita un dato real, llame una herramienta. No invente cifras.')
      ..writeln('Si responde sin herramienta, devuelva solo JSON: '
          '{"habla":"frase breve","tarjeta":{"tipo":"texto","titulo":"...","datos":{"texto":"..."}}}. '
          'Tipos libres: texto, lista, pasos, datos, barras.');

    final historial = await _historial(ajustes);
    final mensajes = [...historial, MensajeIa.usuario(texto)];
    final tarjetas = <Tarjeta>[];
    String voz = '';
    String origen = ajustes.modoOffline ? 'ollama' : 'gemini';
    String? aviso;

    try {
      // Una sola ronda: si el modelo pide una herramienta, su tarjeta es la
      // respuesta. No se le pide que reescriba las cifras.
      final respuesta = await motor.responder(
        offline: ajustes.modoOffline,
        sistema: sistema.toString(),
        mensajes: mensajes,
        herramientas: _esquemas(),
        tieneGemini: ajustes.tieneGemini,
        tieneOpenRouter: ajustes.tieneOpenRouter,
        claveGemini: ajustes.claveGemini,
        claveOpenRouter: ajustes.claveOpenRouter,
        modeloGemini: ajustes.modeloGemini,
        modeloOpenRouter: ajustes.modeloOpenRouter,
        urlOllama: ajustes.urlOllama,
        modeloOllama: ajustes.modeloOllama,
        alLlegarTexto: alLlegarTexto,
      );
      origen = respuesta.motor;
      aviso = respuesta.aviso ?? aviso;
      final turno = respuesta.turno;
      if (!turno.pideHerramienta) {
        final visual = interpretarRespuestaModelo(turno.texto ?? '', origen: _etiqueta(origen, aviso));
        tarjetas.add(visual.tarjeta);
        voz = visual.habla;
      } else {
        for (final llamada in turno.llamadas) {
          final resultado = await _ejecutar(llamada.nombre, llamada.argumentos, ctx);
          tarjetas.add(resultado.tarjeta.conOrigen(_etiqueta(origen, aviso)));
          voz = resultado.voz;
        }
      }
    } on ErrorMotor catch (e) {
      final guia = ajustes.modoOffline
          ? Tarjeta(
              tipo: TiposTarjeta.texto,
              titulo: 'Ollama',
              datos: {'texto': e.mensaje},
              acciones: const [],
            )
          : Tarjeta.texto('Sin motor', e.mensaje);
      return TurnoAura(
        tarjetas: [guia],
        voz: e.mensaje,
        origen: ajustes.modoOffline ? 'ollama' : origen,
        salioDelTelefono: !ajustes.modoOffline,
        aviso: aviso,
      );
    }

    if (tarjetas.isEmpty) {
      tarjetas.add(Tarjeta.texto('Aura', 'No obtuve una respuesta.'));
      voz = 'No obtuve una respuesta.';
    }
    await _recordar(ctx, texto, voz);
    return TurnoAura(
      tarjetas: tarjetas,
      voz: voz,
      origen: origen,
      salioDelTelefono: origen != 'ollama',
      aviso: aviso,
    );
  }

  String _etiqueta(String origen, String? aviso) {
    if (origen == 'openrouter') return aviso ?? 'OpenRouter';
    if (origen == 'ollama') return 'Ollama';
    if (origen == 'gemini') return 'Gemini';
    return origen;
  }

  Future<List<MensajeIa>> _historial(AjustesAura ajustes) async {
    if (!ajustes.memoriaActiva) return const [];
    try {
      final filas = await base.ultimosMensajes(8);
      final lista = <MensajeIa>[];
      for (final fila in filas) {
        final claro = await cifrado.descifrar(fila.contenidoCifrado);
        lista.add(fila.rol == 'usuario' ? MensajeIa.usuario(claro) : MensajeIa.modelo(claro));
      }
      return lista;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _recordar(ContextoHerramienta ctx, String usuario, String respuesta) async {
    if (!ctx.ajustes.memoriaActiva || respuesta.trim().isEmpty) return;
    try {
      await base.guardarMensaje('usuario', await cifrado.cifrar(usuario));
      await base.guardarMensaje('asistente', await cifrado.cifrar(respuesta));
    } catch (_) {
      // Si el cifrado falla, no se guarda en claro.
    }
  }
}

/// Carga el prompt del asset, o el texto que el usuario editó en Ajustes.
Future<String> promptDesdeAjustes(AjustesAura ajustes) async {
  final propio = ajustes.promptPersonalizado?.trim();
  if (propio != null && propio.isNotEmpty) return propio;
  return rootBundle.loadString('assets/prompts/system_prompt.txt');
}
