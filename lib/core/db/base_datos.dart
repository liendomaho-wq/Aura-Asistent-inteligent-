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
class Mensajes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rol => text()(); // usuario | asistente
  TextColumn get contenidoCifrado => text()();
  DateTimeColumn get fecha => dateTime()();
}

@DriftDatabase(tables: [Notas, Recordatorios, Gastos, Mensajes])
class BaseDatos extends _$BaseDatos {
  BaseDatos([QueryExecutor? ejecutor]) : super(ejecutor ?? _abrir());

  /// Base en memoria para pruebas.
  BaseDatos.memoria() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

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
}

LazyDatabase _abrir() {
  return LazyDatabase(() async {
    final carpeta = await getApplicationSupportDirectory();
    final archivo = File(p.join(carpeta.path, 'aura.sqlite'));
    return NativeDatabase.createInBackground(archivo);
  });
}
