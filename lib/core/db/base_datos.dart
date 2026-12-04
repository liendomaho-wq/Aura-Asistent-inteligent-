import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'base_datos.g.dart';

/// Notas del usuario (texto plano dentro del almacenamiento privado de la app,
/// para permitir la búsqueda).
class Notas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titulo => text()();
  TextColumn get contenido => text()();
  DateTimeColumn get creada => dateTime()();
  DateTimeColumn get actualizada => dateTime()();

  /// Vector de Gemini en JSON, si se pudo calcular. Null = solo búsqueda por palabras.
  TextColumn get embedding => text().nullable()();
}

/// Recordatorios programados con notificaciones locales.
class Recordatorios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get texto => text()();
  DateTimeColumn get fecha => dateTime()();
  BoolColumn get exacto => boolean().withDefault(const Constant(true))();
  BoolColumn get cancelado => boolean().withDefault(const Constant(false))();
}

/// Registro de gastos (monto original y equivalente en dólares si se conoce la tasa).
class Gastos extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get monto => real()();
  TextColumn get moneda => text()(); // USD o VES
  RealColumn get montoUsd => real().nullable()();
  RealColumn get tasa => real().nullable()();
  TextColumn get descripcion => text()();
  TextColumn get categoria => text()();
  DateTimeColumn get fecha => dateTime()();
}

/// Memoria de conversación. El contenido va cifrado con AES-GCM
/// (la clave vive en flutter_secure_storage / Android Keystore).
/// Tareas locales. No se sincronizan con ningún servicio.
class Tareas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titulo => text()();
  BoolColumn get hecha => boolean().withDefault(const Constant(false))();
  DateTimeColumn get creada => dateTime()();
  DateTimeColumn get vence => dateTime().nullable()();
}

/// Hábito que el usuario marca cada día.
class Habitos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  DateTimeColumn get creado => dateTime()();
}

/// Un día en que el hábito se cumplió. El día es YYYY-MM-DD en hora local.
class MarcasHabito extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habito => integer()();
  TextColumn get dia => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {habito, dia},
      ];
}

/// Transcripción y acta. El acta no añade hechos que no estén en la transcripción.
class Actas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titulo => text()();
  TextColumn get transcripcion => text()();
  TextColumn get acta => text()();
  TextColumn get rutaAudio => text().nullable()();
  DateTimeColumn get creada => dateTime()();
}

/// Rutina local. Los pasos son JSON. No publica en redes ni sale del teléfono.
class Rutinas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get pasos => text()();
  IntColumn get umbralBateria => integer().nullable()();
  BoolColumn get activa => boolean().withDefault(const Constant(true))();
  DateTimeColumn get creada => dateTime()();
}

/// Lugar guardado por el usuario. Las coordenadas no salen del teléfono.
@DataClassName('Lugar')
class Lugares extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  RealColumn get latitud => real()();
  RealColumn get longitud => real()();
  RealColumn get precisionMetros => real().nullable()();
  DateTimeColumn get creada => dateTime()();
}

class Mensajes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rol => text()(); // usuario | asistente
  TextColumn get contenidoCifrado => text()();
  DateTimeColumn get fecha => dateTime()();
}

/// Cliente de un trabajo propio. No se sincroniza con ninguna plataforma.
@DataClassName('Cliente')
class Clientes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get contacto => text().nullable()();
  TextColumn get nota => text().nullable()();
  DateTimeColumn get creada => dateTime()();
}

/// Encargo local. El monto es el que escribió el usuario. Aura no cobra.
@DataClassName('Trabajo')
class Trabajos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get clienteId => integer()();
  TextColumn get titulo => text()();
  TextColumn get estado => text().withDefault(const Constant('presupuesto'))();
  RealColumn get monto => real().nullable()();
  TextColumn get moneda => text().withDefault(const Constant('USD'))();
  DateTimeColumn get creada => dateTime()();
}

/// Marcas de inicio y fin. El tiempo es la diferencia, no un servicio en segundo plano.
@DataClassName('SesionTrabajo')
class SesionesTrabajo extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get trabajoId => integer()();
  DateTimeColumn get inicio => dateTime()();
  DateTimeColumn get fin => dateTime().nullable()();
}

/// Texto propio. No se publica en redes.
@DataClassName('BorradorTexto')
class BorradoresTexto extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titulo => text()();
  TextColumn get cuerpo => text()();
  DateTimeColumn get creada => dateTime()();
  DateTimeColumn get actualizada => dateTime()();
}

/// Tarjeta de estudio escrita por el usuario.
@DataClassName('TarjetaEstudio')
class TarjetasEstudio extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get frente => text()();
  TextColumn get reverso => text()();
  RealColumn get facilidad => real().withDefault(const Constant(2.5))();
  IntColumn get intervaloDias => integer().withDefault(const Constant(0))();
  IntColumn get repeticiones => integer().withDefault(const Constant(0))();
  DateTimeColumn get proxima => dateTime()();
  BoolColumn get enCurso => boolean().withDefault(const Constant(false))();
  DateTimeColumn get creada => dateTime()();
}

/// Enlace http o https que el usuario guardó para abrirlo él.
@DataClassName('EnlaceGuardado')
class Enlaces extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get url => text()();
  DateTimeColumn get creada => dateTime()();
}

/// Secreto del usuario, cifrado. No es una clave de API del repositorio.
@DataClassName('SecretoBoveda')
class Boveda extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get secretoCifrado => text()();
  DateTimeColumn get creada => dateTime()();
}

@DataClassName('SemillaTotp')
class SemillasTotp extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get secretoCifrado => text()();
  DateTimeColumn get creada => dateTime()();
}

@DataClassName('Animo')
class Animos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get valor => integer()();
  TextColumn get nota => text().nullable()();
  DateTimeColumn get fecha => dateTime()();
}

@DataClassName('PiezaEditorial')
class Editorial extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get titulo => text()();
  TextColumn get guion => text()();
  DateTimeColumn get fecha => dateTime()();
}

@DataClassName('ContactoEmergencia')
class Emergencias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get telefono => text()();
}

@DataClassName('RecortePortapapeles')
class Portapapeles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get texto => text()();
  DateTimeColumn get fecha => dateTime()();
}

@DataClassName('UsoGuardado')
class UsosDiarios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get dia => text()();
  TextColumn get paquete => text()();
  IntColumn get minutos => integer()();
}

@DataClassName('AtajoApp')
class Atajos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get destino => text()();
}

@DataClassName('MedicionAlmacen')
class MedicionesAlmacen extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bytesLibres => integer()();
  DateTimeColumn get fecha => dateTime()();
}

@DriftDatabase(tables: [
  Notas,
  Recordatorios,
  Gastos,
  Mensajes,
  Tareas,
  Habitos,
  MarcasHabito,
  Actas,
  Rutinas,
  Lugares,
  Clientes,
  Trabajos,
  SesionesTrabajo,
  BorradoresTexto,
  TarjetasEstudio,
  Enlaces,
  Boveda,
  SemillasTotp,
  Animos,
  Editorial,
  Emergencias,
  Portapapeles,
  UsosDiarios,
  Atajos,
  MedicionesAlmacen,
])
class BaseDatos extends _$BaseDatos {
  BaseDatos([QueryExecutor? ejecutor]) : super(ejecutor ?? _abrir());

  /// Base en memoria para pruebas.
  BaseDatos.memoria() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(notas, notas.embedding);
            await m.createTable(tareas);
            await m.createTable(habitos);
            await m.createTable(marcasHabito);
            await m.createTable(actas);
          }
          if (from < 3) {
            await m.createTable(rutinas);
          }
          if (from < 4) {
            await m.createTable(lugares);
          }
          if (from < 5) {
            await m.createTable(clientes);
            await m.createTable(trabajos);
            await m.createTable(sesionesTrabajo);
            await m.createTable(borradoresTexto);
            await m.createTable(tarjetasEstudio);
            await m.createTable(enlaces);
          }
          if (from < 6) {
            await m.createTable(boveda);
            await m.createTable(semillasTotp);
            await m.createTable(animos);
            await m.createTable(editorial);
            await m.createTable(emergencias);
            await m.createTable(portapapeles);
            await m.createTable(usosDiarios);
            await m.createTable(atajos);
            await m.createTable(medicionesAlmacen);
          }
        },
      );

  // ------------------------------------------------------------------ Notas
  Future<int> crearNota(String titulo, String contenido) {
    final ahora = DateTime.now();
    return into(notas).insert(NotasCompanion.insert(
      titulo: titulo,
      contenido: contenido,
      creada: ahora,
      actualizada: ahora,
    ));
  }

  Future<List<Nota>> buscarNotas(String consulta, {int limite = 20}) {
    final q = '%${consulta.trim()}%';
    return (select(notas)
          ..where((n) => n.titulo.like(q) | n.contenido.like(q))
          ..orderBy([(n) => OrderingTerm.desc(n.actualizada)])
          ..limit(limite))
        .get();
  }

  Future<List<Nota>> ultimasNotas({int limite = 10}) => (select(notas)
        ..orderBy([(n) => OrderingTerm.desc(n.actualizada)])
        ..limit(limite))
      .get();

  Future<int> borrarNota(int id) => (delete(notas)..where((n) => n.id.equals(id))).go();

  Future<void> guardarEmbedding(int id, String json) =>
      (update(notas)..where((n) => n.id.equals(id))).write(NotasCompanion(embedding: Value(json)));

  Future<List<Nota>> notasParaSemantica({int limite = 200}) => (select(notas)
        ..where((n) => n.embedding.isNotNull())
        ..orderBy([(n) => OrderingTerm.desc(n.actualizada)])
        ..limit(limite))
      .get();

  Future<List<Nota>> notasSinVector({int limite = 30}) => (select(notas)
        ..where((n) => n.embedding.isNull())
        ..limit(limite))
      .get();

  // ------------------------------------------------------------------- Tareas
  Future<int> crearTarea(String titulo, DateTime? vence) => into(tareas).insert(TareasCompanion.insert(
        titulo: titulo,
        creada: DateTime.now(),
        vence: Value(vence),
      ));

  Future<List<Tarea>> tareasAbiertas() => (select(tareas)
        ..where((t) => t.hecha.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.creada)]))
      .get();

  Future<void> completarTarea(int id, bool hecha) =>
      (update(tareas)..where((t) => t.id.equals(id))).write(TareasCompanion(hecha: Value(hecha)));

  Future<int> borrarTarea(int id) => (delete(tareas)..where((t) => t.id.equals(id))).go();

  // ------------------------------------------------------------------ Hábitos
  Future<int> crearHabito(String nombre) => into(habitos).insert(HabitosCompanion.insert(
        nombre: nombre,
        creado: DateTime.now(),
      ));

  Future<List<Habito>> listarHabitos() => (select(habitos)..orderBy([(h) => OrderingTerm.asc(h.nombre)])).get();

  Future<void> marcarHabito(int habito, String dia) => into(marcasHabito).insert(
        MarcasHabitoCompanion.insert(habito: habito, dia: dia),
        mode: InsertMode.insertOrIgnore,
      );

  Future<List<MarcasHabitoData>> marcasDe(int habito) =>
      (select(marcasHabito)..where((m) => m.habito.equals(habito))).get();

  // -------------------------------------------------------------------- Actas
  Future<int> guardarActa(String titulo, String transcripcion, String acta, String? ruta) =>
      into(actas).insert(ActasCompanion.insert(
        titulo: titulo,
        transcripcion: transcripcion,
        acta: acta,
        rutaAudio: Value(ruta),
        creada: DateTime.now(),
      ));

  Future<List<Acta>> ultimasActas({int limite = 10}) => (select(actas)
        ..orderBy([(a) => OrderingTerm.desc(a.creada)])
        ..limit(limite))
      .get();

  // ------------------------------------------------------------------ Rutinas
  Future<int> crearRutina(String nombre, String pasos, int? umbralBateria) => into(rutinas).insert(RutinasCompanion.insert(
        nombre: nombre,
        pasos: pasos,
        umbralBateria: Value(umbralBateria),
        creada: DateTime.now(),
      ));

  Future<List<Rutina>> listarRutinas() => (select(rutinas)..orderBy([(r) => OrderingTerm.asc(r.nombre)])).get();

  Future<void> borrarRutina(int id) => (delete(rutinas)..where((r) => r.id.equals(id))).go();

  // ------------------------------------------------------------------ Lugares
  Future<int> guardarLugar(String nombre, double latitud, double longitud, double? precision) =>
      into(lugares).insert(LugaresCompanion.insert(
        nombre: nombre,
        latitud: latitud,
        longitud: longitud,
        precisionMetros: Value(precision),
        creada: DateTime.now(),
      ));

  Future<List<Lugar>> listarLugares() => (select(lugares)..orderBy([(l) => OrderingTerm.asc(l.nombre)])).get();

  Future<void> borrarLugar(int id) => (delete(lugares)..where((l) => l.id.equals(id))).go();

  // --------------------------------------------------------------- Freelance
  Future<int> crearCliente(String nombre, {String? contacto, String? nota}) => into(clientes).insert(ClientesCompanion.insert(
        nombre: nombre,
        contacto: Value(contacto),
        nota: Value(nota),
        creada: DateTime.now(),
      ));

  Future<List<Cliente>> listarClientes() => (select(clientes)..orderBy([(c) => OrderingTerm.asc(c.nombre)])).get();

  Future<int> trabajosDeCliente(int clienteId) async =>
      (select(trabajos)..where((t) => t.clienteId.equals(clienteId))).get().then((l) => l.length);

  Future<void> borrarCliente(int id) => (delete(clientes)..where((c) => c.id.equals(id))).go();

  Future<int> crearTrabajo(int clienteId, String titulo, {double? monto, String moneda = 'USD'}) =>
      into(trabajos).insert(TrabajosCompanion.insert(
        clienteId: clienteId,
        titulo: titulo,
        monto: Value(monto),
        moneda: Value(moneda),
        creada: DateTime.now(),
      ));

  Future<List<Trabajo>> listarTrabajos() => (select(trabajos)..orderBy([(t) => OrderingTerm.desc(t.creada)])).get();

  Future<void> marcarCobrado(int id) =>
      (update(trabajos)..where((t) => t.id.equals(id))).write(const TrabajosCompanion(estado: Value('cobrado')));

  Future<void> borrarTrabajo(int id) async {
    await (delete(sesionesTrabajo)..where((s) => s.trabajoId.equals(id))).go();
    await (delete(trabajos)..where((t) => t.id.equals(id))).go();
  }

  Future<int> iniciarSesion(int trabajoId) => into(sesionesTrabajo).insert(SesionesTrabajoCompanion.insert(
        trabajoId: trabajoId,
        inicio: DateTime.now(),
      ));

  Future<SesionTrabajo?> sesionAbierta(int trabajoId) => (select(sesionesTrabajo)
        ..where((s) => s.trabajoId.equals(trabajoId) & s.fin.isNull())
        ..limit(1))
      .getSingleOrNull();

  Future<void> cerrarSesion(int id, DateTime fin) =>
      (update(sesionesTrabajo)..where((s) => s.id.equals(id))).write(SesionesTrabajoCompanion(fin: Value(fin)));

  Future<List<SesionTrabajo>> sesionesDe(int trabajoId) =>
      (select(sesionesTrabajo)..where((s) => s.trabajoId.equals(trabajoId))).get();

  // ------------------------------------------------------------------ Textos
  Future<int> crearBorradorTexto(String titulo, String cuerpo) {
    final ahora = DateTime.now();
    return into(borradoresTexto).insert(BorradoresTextoCompanion.insert(
      titulo: titulo,
      cuerpo: cuerpo,
      creada: ahora,
      actualizada: ahora,
    ));
  }

  Future<List<BorradorTexto>> listarBorradoresTexto() =>
      (select(borradoresTexto)..orderBy([(b) => OrderingTerm.desc(b.actualizada)])).get();

  Future<void> borrarBorradorTexto(int id) => (delete(borradoresTexto)..where((b) => b.id.equals(id))).go();

  // ----------------------------------------------------------------- Estudio
  Future<int> crearTarjetaEstudio(String frente, String reverso) {
    final ahora = DateTime.now();
    return into(tarjetasEstudio).insert(TarjetasEstudioCompanion.insert(
      frente: frente,
      reverso: reverso,
      proxima: ahora,
      creada: ahora,
    ));
  }

  Future<List<TarjetaEstudio>> listarTarjetasEstudio() =>
      (select(tarjetasEstudio)..orderBy([(t) => OrderingTerm.asc(t.proxima)])).get();

  Future<TarjetaEstudio?> siguienteTarjeta(DateTime ahora) => (select(tarjetasEstudio)
        ..where((t) => t.proxima.isSmallerOrEqualValue(ahora))
        ..orderBy([(t) => OrderingTerm.asc(t.proxima)])
        ..limit(1))
      .getSingleOrNull();

  Future<TarjetaEstudio?> tarjetaEnCurso() =>
      (select(tarjetasEstudio)..where((t) => t.enCurso.equals(true))..limit(1)).getSingleOrNull();

  Future<void> marcarTarjetaEnCurso(int id) async {
    await (update(tarjetasEstudio)..where((t) => t.enCurso.equals(true))).write(const TarjetasEstudioCompanion(enCurso: Value(false)));
    await (update(tarjetasEstudio)..where((t) => t.id.equals(id))).write(const TarjetasEstudioCompanion(enCurso: Value(true)));
  }

  Future<void> guardarRepaso(int id, {required double facilidad, required int intervalo, required int repeticiones, required DateTime proxima}) =>
      (update(tarjetasEstudio)..where((t) => t.id.equals(id))).write(TarjetasEstudioCompanion(
        facilidad: Value(facilidad),
        intervaloDias: Value(intervalo),
        repeticiones: Value(repeticiones),
        proxima: Value(proxima),
        enCurso: const Value(false),
      ));

  Future<void> borrarTarjetaEstudio(int id) => (delete(tarjetasEstudio)..where((t) => t.id.equals(id))).go();

  // ------------------------------------------------------------------ Enlaces
  Future<int> guardarEnlace(String nombre, String url) => into(enlaces).insert(EnlacesCompanion.insert(
        nombre: nombre,
        url: url,
        creada: DateTime.now(),
      ));

  Future<List<EnlaceGuardado>> listarEnlaces() => (select(enlaces)..orderBy([(e) => OrderingTerm.asc(e.nombre)])).get();

  Future<void> borrarEnlace(int id) => (delete(enlaces)..where((e) => e.id.equals(id))).go();

  Future<List<Gasto>> listarGastos() => (select(gastos)..orderBy([(g) => OrderingTerm.desc(g.fecha)])).get();

  // ---------------------------------------------------------- Recordatorios
  Future<int> crearRecordatorio(String texto, DateTime fecha, bool exacto) =>
      into(recordatorios).insert(RecordatoriosCompanion.insert(
        texto: texto,
        fecha: fecha,
        exacto: Value(exacto),
      ));

  Future<List<Recordatorio>> recordatoriosPendientes() => (select(recordatorios)
        ..where((r) =>
            r.cancelado.equals(false) & r.fecha.isBiggerThanValue(DateTime.now()))
        ..orderBy([(r) => OrderingTerm.asc(r.fecha)]))
      .get();

  Future<void> cancelarRecordatorio(int id) =>
      (update(recordatorios)..where((r) => r.id.equals(id)))
          .write(const RecordatoriosCompanion(cancelado: Value(true)));

  // ------------------------------------------------------------------ Gastos
  Future<int> registrarGasto(GastosCompanion g) => into(gastos).insert(g);

  Future<List<Gasto>> gastosDesde(DateTime desde) => (select(gastos)
        ..where((g) => g.fecha.isBiggerOrEqualValue(desde))
        ..orderBy([(g) => OrderingTerm.desc(g.fecha)]))
      .get();

  // ---------------------------------------------------------------- Mensajes
  Future<int> guardarMensaje(String rol, String cifrado) =>
      into(mensajes).insert(MensajesCompanion.insert(
        rol: rol,
        contenidoCifrado: cifrado,
        fecha: DateTime.now(),
      ));

  Future<List<Mensaje>> ultimosMensajes(int limite) async {
    final filas = await (select(mensajes)
          ..orderBy([(m) => OrderingTerm.desc(m.id)])
          ..limit(limite))
        .get();
    return filas.reversed.toList();
  }

  Future<int> borrarMemoria() => delete(mensajes).go();

  Future<int> guardarSecreto(String nombre, String cifrado) => into(boveda).insert(BovedaCompanion.insert(
        nombre: nombre,
        secretoCifrado: cifrado,
        creada: DateTime.now(),
      ));

  Future<List<SecretoBoveda>> listarSecretos() => (select(boveda)..orderBy([(b) => OrderingTerm.asc(b.nombre)])).get();

  Future<void> borrarSecreto(int id) => (delete(boveda)..where((b) => b.id.equals(id))).go();

  Future<int> guardarSemilla(String nombre, String cifrado) => into(semillasTotp).insert(SemillasTotpCompanion.insert(
        nombre: nombre,
        secretoCifrado: cifrado,
        creada: DateTime.now(),
      ));

  Future<List<SemillaTotp>> listarSemillas() => (select(semillasTotp)..orderBy([(s) => OrderingTerm.asc(s.nombre)])).get();

  Future<void> borrarSemilla(int id) => (delete(semillasTotp)..where((s) => s.id.equals(id))).go();

  Future<int> anotarAnimo(int valor, String? nota) => into(animos).insert(AnimosCompanion.insert(
        valor: valor,
        nota: Value(nota),
        fecha: DateTime.now(),
      ));

  Future<List<Animo>> listarAnimos() => (select(animos)..orderBy([(a) => OrderingTerm.desc(a.fecha)])).get();

  Future<int> guardarPieza(String titulo, String guion, DateTime fecha) => into(editorial).insert(EditorialCompanion.insert(
        titulo: titulo,
        guion: guion,
        fecha: fecha,
      ));

  Future<List<PiezaEditorial>> listarPiezas() => (select(editorial)..orderBy([(e) => OrderingTerm.asc(e.fecha)])).get();

  Future<void> borrarPieza(int id) => (delete(editorial)..where((e) => e.id.equals(id))).go();

  Future<int> guardarEmergencia(String nombre, String telefono) => into(emergencias).insert(EmergenciasCompanion.insert(
        nombre: nombre,
        telefono: telefono,
      ));

  Future<List<ContactoEmergencia>> listarEmergencias() => (select(emergencias)..orderBy([(e) => OrderingTerm.asc(e.nombre)])).get();

  Future<void> borrarEmergencia(int id) => (delete(emergencias)..where((e) => e.id.equals(id))).go();

  Future<int> guardarRecorte(String texto) => into(portapapeles).insert(PortapapelesCompanion.insert(
        texto: texto,
        fecha: DateTime.now(),
      ));

  Future<List<RecortePortapapeles>> listarRecortes() => (select(portapapeles)
        ..orderBy([(p) => OrderingTerm.desc(p.fecha)])
        ..limit(30))
      .get();

  Future<void> guardarUso(String dia, String paquete, int minutos) async {
    await (delete(usosDiarios)..where((u) => u.dia.equals(dia) & u.paquete.equals(paquete))).go();
    await into(usosDiarios).insert(UsosDiariosCompanion.insert(dia: dia, paquete: paquete, minutos: minutos));
  }

  Future<List<UsoGuardado>> usosDesde(String dia) =>
      (select(usosDiarios)..where((u) => u.dia.isBiggerOrEqualValue(dia))).get();

  Future<int> guardarAtajo(String nombre, String destino) => into(atajos).insert(AtajosCompanion.insert(
        nombre: nombre,
        destino: destino,
      ));

  Future<List<AtajoApp>> listarAtajos() => (select(atajos)..orderBy([(a) => OrderingTerm.asc(a.nombre)])).get();

  Future<void> anotarAlmacen(int bytes) => into(medicionesAlmacen).insert(MedicionesAlmacenCompanion.insert(
        bytesLibres: bytes,
        fecha: DateTime.now(),
      ));

  Future<List<MedicionAlmacen>> ultimasMediciones() => (select(medicionesAlmacen)
        ..orderBy([(m) => OrderingTerm.desc(m.fecha)])
        ..limit(2))
      .get();
}

LazyDatabase _abrir() {
  return LazyDatabase(() async {
    final carpeta = await getApplicationSupportDirectory();
    final archivo = File(p.join(carpeta.path, 'aura.sqlite'));
    return NativeDatabase.createInBackground(archivo);
  });
}
