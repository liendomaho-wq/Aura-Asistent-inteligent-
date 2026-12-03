import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/proveedores.dart';
import '../ai_engine/motor_ia.dart';
import '../../tools/herramienta.dart';
import '../../tools/herramientas.dart';
import '../../tools/orquestador.dart';
import '../cards/tarjeta.dart';
import '../settings/ajustes.dart';
import 'nucleo_particulas.dart';
import 'servicio_voz.dart';

final avisosProvider = Provider<FlutterLocalNotificationsPlugin>((ref) {
  return FlutterLocalNotificationsPlugin();
});

final serviciosProvider = Provider<ServiciosAura>((ref) {
  return ServiciosAura(
    nativo: ref.watch(nativoProvider),
    db: ref.watch(baseDatosProvider),
    dio: ref.watch(dioProvider),
    avisos: ref.watch(avisosProvider),
  );
});

final orquestadorProvider = Provider<Orquestador>((ref) {
  final servicios = ref.watch(serviciosProvider);
  return Orquestador(
    motor: MotorIa.real(ref.watch(dioProvider)),
    herramientas: crearHerramientas(servicios),
    base: ref.watch(baseDatosProvider),
    cifrado: ref.watch(cifradoProvider),
    cargarPrompt: () => promptDesdeAjustes(ref.read(ajustesProvider)),
  );
});

final vozProvider = Provider<ServicioVoz>((ref) {
  final voz = ServicioVoz(ref.watch(dioProvider), ref.watch(nativoProvider));
  ref.onDispose(voz.cerrar);
  return voz;
});

class EstadoConversacion {
  const EstadoConversacion({
    this.nucleo = EstadoNucleo.reposo,
    this.nivel = 0,
    this.tarjetas = const [],
    this.aviso = '',
    this.ocupado = false,
    this.parcial = '',
    this.escuchando = false,
  });

  final EstadoNucleo nucleo;
  final double nivel;
  final List<Tarjeta> tarjetas;
  final String aviso;
  final bool ocupado;
  final String parcial;
  final bool escuchando;

  EstadoConversacion copiar({
    EstadoNucleo? nucleo,
    double? nivel,
    List<Tarjeta>? tarjetas,
    String? aviso,
    bool? ocupado,
    String? parcial,
    bool? escuchando,
  }) {
    return EstadoConversacion(
      nucleo: nucleo ?? this.nucleo,
      nivel: nivel ?? this.nivel,
      tarjetas: tarjetas ?? this.tarjetas,
      aviso: aviso ?? this.aviso,
      ocupado: ocupado ?? this.ocupado,
      parcial: parcial ?? this.parcial,
      escuchando: escuchando ?? this.escuchando,
    );
  }
}

class EstadoAura extends Notifier<EstadoConversacion> {
  @override
  EstadoConversacion build() => const EstadoConversacion();

  Future<void> enviar(
    String texto, {
    required Confirmador confirmar,
    required Navegador navegar,
  }) async {
    final limpio = texto.trim();
    if (limpio.isEmpty || state.ocupado) return;
    final ajustes = ref.read(ajustesProvider);
    state = state.copiar(
      nucleo: EstadoNucleo.piensa,
      ocupado: true,
      parcial: '',
      aviso: ajustes.modoOffline
          ? 'Ollama en este teléfono. Los modelos pequeños tardan.'
          : 'Consultando…',
    );
    final turno = await ref.read(orquestadorProvider).atender(
      limpio,
      ContextoHerramienta(ajustes: ajustes, confirmar: confirmar, navegar: navegar),
      alLlegarTexto: (parcial) {
        state = state.copiar(parcial: parcial, nucleo: EstadoNucleo.piensa);
      },
    );
    state = state.copiar(
      tarjetas: [...turno.tarjetas, ...state.tarjetas].take(8).toList(),
      nucleo: EstadoNucleo.habla,
      ocupado: false,
      aviso: _aviso(turno),
      parcial: '',
    );
    await ref.read(vozProvider).hablar(turno.voz, ajustes);
    final extra = ref.read(vozProvider).avisoVoz;
    if (state.nucleo == EstadoNucleo.habla) {
      state = state.copiar(
        nucleo: EstadoNucleo.reposo,
        aviso: extra == null ? state.aviso : '${state.aviso} $extra',
      );
    }
  }

  Future<void> pulsarAccion(
    AccionTarjeta accion, {
    required Confirmador confirmar,
    required Navegador navegar,
  }) async {
    if (accion.tipo == 'herramienta') {
      final nombre = accion.datos['nombre']?.toString();
      final crudos = accion.datos['args'];
      if (nombre == null) return;
      final ajustes = ref.read(ajustesProvider);
      final turno = await ref.read(orquestadorProvider).ejecutarNombrada(
            nombre,
            crudos is Map ? Map<String, dynamic>.from(crudos) : const {},
            ContextoHerramienta(ajustes: ajustes, confirmar: confirmar, navegar: navegar),
          );
      state = state.copiar(
        tarjetas: [...turno.tarjetas, ...state.tarjetas].take(8).toList(),
        nucleo: EstadoNucleo.habla,
        aviso: _aviso(turno),
      );
      await ref.read(vozProvider).hablar(turno.voz, ajustes);
      state = state.copiar(nucleo: EstadoNucleo.reposo);
    }
  }

  Future<void> alternarMicrofono({
    required Confirmador confirmar,
    required Navegador navegar,
  }) async {
    final voz = ref.read(vozProvider);
    if (state.escuchando) {
      await voz.dejarDeEscuchar();
      final texto = state.parcial;
      state = state.copiar(escuchando: false, nivel: 0, nucleo: EstadoNucleo.reposo);
      if (texto.trim().isNotEmpty) {
        await enviar(texto, confirmar: confirmar, navegar: navegar);
      }
      return;
    }
    final ajustes = ref.read(ajustesProvider);
    final listo = await voz.preparar(ajustes);
    if (!listo) {
      state = state.copiar(aviso: 'El reconocimiento de voz no está disponible. Escriba su pedido.');
      return;
    }
    state = state.copiar(escuchando: true, nucleo: EstadoNucleo.escucha, parcial: '', aviso: 'La escucho.');
    await voz.escuchar(
      alNivel: (nivel) {
        if (state.escuchando) state = state.copiar(nivel: nivel);
      },
      alTexto: (texto, esFinal) {
        state = state.copiar(parcial: texto, nucleo: EstadoNucleo.escucha);
        if (esFinal) {
          state = state.copiar(escuchando: false, nivel: 0);
          enviar(texto, confirmar: confirmar, navegar: navegar);
        }
      },
      alError: (error) {
        state = state.copiar(
          escuchando: false,
          nucleo: EstadoNucleo.reposo,
          aviso: 'No pude oír: $error',
        );
      },
    );
  }

  String _aviso(TurnoAura turno) {
    if (!turno.salioDelTelefono) {
      return turno.origen == 'ollama'
          ? 'Respondido por Ollama en este teléfono. ${turno.aviso ?? ''}'
          : 'Resuelto en el teléfono. Nada salió de aquí.';
    }
    final destino = turno.origen == 'openrouter' ? 'OpenRouter' : 'Gemini';
    return 'El texto y el contexto reciente se enviaron a $destino. La copia del teléfono está cifrada. ${turno.aviso ?? ''}';
  }
}

final estadoProvider = NotifierProvider<EstadoAura, EstadoConversacion>(EstadoAura.new);
