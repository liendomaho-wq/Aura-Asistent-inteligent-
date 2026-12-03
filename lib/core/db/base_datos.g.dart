// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_datos.dart';

// ignore_for_file: type=lint
class $NotasTable extends Notas with TableInfo<$NotasTable, Nota> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contenidoMeta = const VerificationMeta(
    'contenido',
  );
  @override
  late final GeneratedColumn<String> contenido = GeneratedColumn<String>(
    'contenido',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadaMeta = const VerificationMeta(
    'actualizada',
  );
  @override
  late final GeneratedColumn<DateTime> actualizada = GeneratedColumn<DateTime>(
    'actualizada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _embeddingMeta = const VerificationMeta(
    'embedding',
  );
  @override
  late final GeneratedColumn<String> embedding = GeneratedColumn<String>(
    'embedding',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    titulo,
    contenido,
    creada,
    actualizada,
    embedding,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Nota> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('contenido')) {
      context.handle(
        _contenidoMeta,
        contenido.isAcceptableOrUnknown(data['contenido']!, _contenidoMeta),
      );
    } else if (isInserting) {
      context.missing(_contenidoMeta);
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    if (data.containsKey('actualizada')) {
      context.handle(
        _actualizadaMeta,
        actualizada.isAcceptableOrUnknown(
          data['actualizada']!,
          _actualizadaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadaMeta);
    }
    if (data.containsKey('embedding')) {
      context.handle(
        _embeddingMeta,
        embedding.isAcceptableOrUnknown(data['embedding']!, _embeddingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Nota map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Nota(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      contenido: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contenido'],
      )!,
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
      actualizada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizada'],
      )!,
      embedding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embedding'],
      ),
    );
  }

  @override
  $NotasTable createAlias(String alias) {
    return $NotasTable(attachedDatabase, alias);
  }
}

class Nota extends DataClass implements Insertable<Nota> {
  final int id;
  final String titulo;
  final String contenido;
  final DateTime creada;
  final DateTime actualizada;

  /// Vector de Gemini en JSON, si se pudo calcular. Null = solo búsqueda por palabras.
  final String? embedding;
  const Nota({
    required this.id,
    required this.titulo,
    required this.contenido,
    required this.creada,
    required this.actualizada,
    this.embedding,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['titulo'] = Variable<String>(titulo);
    map['contenido'] = Variable<String>(contenido);
    map['creada'] = Variable<DateTime>(creada);
    map['actualizada'] = Variable<DateTime>(actualizada);
    if (!nullToAbsent || embedding != null) {
      map['embedding'] = Variable<String>(embedding);
    }
    return map;
  }

  NotasCompanion toCompanion(bool nullToAbsent) {
    return NotasCompanion(
      id: Value(id),
      titulo: Value(titulo),
      contenido: Value(contenido),
      creada: Value(creada),
      actualizada: Value(actualizada),
      embedding: embedding == null && nullToAbsent
          ? const Value.absent()
          : Value(embedding),
    );
  }

  factory Nota.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Nota(
      id: serializer.fromJson<int>(json['id']),
      titulo: serializer.fromJson<String>(json['titulo']),
      contenido: serializer.fromJson<String>(json['contenido']),
      creada: serializer.fromJson<DateTime>(json['creada']),
      actualizada: serializer.fromJson<DateTime>(json['actualizada']),
      embedding: serializer.fromJson<String?>(json['embedding']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titulo': serializer.toJson<String>(titulo),
      'contenido': serializer.toJson<String>(contenido),
      'creada': serializer.toJson<DateTime>(creada),
      'actualizada': serializer.toJson<DateTime>(actualizada),
      'embedding': serializer.toJson<String?>(embedding),
    };
  }

  Nota copyWith({
    int? id,
    String? titulo,
    String? contenido,
    DateTime? creada,
    DateTime? actualizada,
    Value<String?> embedding = const Value.absent(),
  }) => Nota(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    contenido: contenido ?? this.contenido,
    creada: creada ?? this.creada,
    actualizada: actualizada ?? this.actualizada,
    embedding: embedding.present ? embedding.value : this.embedding,
  );
  Nota copyWithCompanion(NotasCompanion data) {
    return Nota(
      id: data.id.present ? data.id.value : this.id,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      contenido: data.contenido.present ? data.contenido.value : this.contenido,
      creada: data.creada.present ? data.creada.value : this.creada,
      actualizada: data.actualizada.present
          ? data.actualizada.value
          : this.actualizada,
      embedding: data.embedding.present ? data.embedding.value : this.embedding,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Nota(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('contenido: $contenido, ')
          ..write('creada: $creada, ')
          ..write('actualizada: $actualizada, ')
          ..write('embedding: $embedding')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, titulo, contenido, creada, actualizada, embedding);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Nota &&
          other.id == this.id &&
          other.titulo == this.titulo &&
          other.contenido == this.contenido &&
          other.creada == this.creada &&
          other.actualizada == this.actualizada &&
          other.embedding == this.embedding);
}

class NotasCompanion extends UpdateCompanion<Nota> {
  final Value<int> id;
  final Value<String> titulo;
  final Value<String> contenido;
  final Value<DateTime> creada;
  final Value<DateTime> actualizada;
  final Value<String?> embedding;
  const NotasCompanion({
    this.id = const Value.absent(),
    this.titulo = const Value.absent(),
    this.contenido = const Value.absent(),
    this.creada = const Value.absent(),
    this.actualizada = const Value.absent(),
    this.embedding = const Value.absent(),
  });
  NotasCompanion.insert({
    this.id = const Value.absent(),
    required String titulo,
    required String contenido,
    required DateTime creada,
    required DateTime actualizada,
    this.embedding = const Value.absent(),
  }) : titulo = Value(titulo),
       contenido = Value(contenido),
       creada = Value(creada),
       actualizada = Value(actualizada);
  static Insertable<Nota> custom({
    Expression<int>? id,
    Expression<String>? titulo,
    Expression<String>? contenido,
    Expression<DateTime>? creada,
    Expression<DateTime>? actualizada,
    Expression<String>? embedding,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titulo != null) 'titulo': titulo,
      if (contenido != null) 'contenido': contenido,
      if (creada != null) 'creada': creada,
      if (actualizada != null) 'actualizada': actualizada,
      if (embedding != null) 'embedding': embedding,
    });
  }

  NotasCompanion copyWith({
    Value<int>? id,
    Value<String>? titulo,
    Value<String>? contenido,
    Value<DateTime>? creada,
    Value<DateTime>? actualizada,
    Value<String?>? embedding,
  }) {
    return NotasCompanion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      contenido: contenido ?? this.contenido,
      creada: creada ?? this.creada,
      actualizada: actualizada ?? this.actualizada,
      embedding: embedding ?? this.embedding,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (contenido.present) {
      map['contenido'] = Variable<String>(contenido.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    if (actualizada.present) {
      map['actualizada'] = Variable<DateTime>(actualizada.value);
    }
    if (embedding.present) {
      map['embedding'] = Variable<String>(embedding.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotasCompanion(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('contenido: $contenido, ')
          ..write('creada: $creada, ')
          ..write('actualizada: $actualizada, ')
          ..write('embedding: $embedding')
          ..write(')'))
        .toString();
  }
}

class $RecordatoriosTable extends Recordatorios
    with TableInfo<$RecordatoriosTable, Recordatorio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordatoriosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _textoMeta = const VerificationMeta('texto');
  @override
  late final GeneratedColumn<String> texto = GeneratedColumn<String>(
    'texto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exactoMeta = const VerificationMeta('exacto');
  @override
  late final GeneratedColumn<bool> exacto = GeneratedColumn<bool>(
    'exacto',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("exacto" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _canceladoMeta = const VerificationMeta(
    'cancelado',
  );
  @override
  late final GeneratedColumn<bool> cancelado = GeneratedColumn<bool>(
    'cancelado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cancelado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, texto, fecha, exacto, cancelado];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recordatorios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recordatorio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('texto')) {
      context.handle(
        _textoMeta,
        texto.isAcceptableOrUnknown(data['texto']!, _textoMeta),
      );
    } else if (isInserting) {
      context.missing(_textoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('exacto')) {
      context.handle(
        _exactoMeta,
        exacto.isAcceptableOrUnknown(data['exacto']!, _exactoMeta),
      );
    }
    if (data.containsKey('cancelado')) {
      context.handle(
        _canceladoMeta,
        cancelado.isAcceptableOrUnknown(data['cancelado']!, _canceladoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recordatorio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recordatorio(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      texto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      exacto: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}exacto'],
      )!,
      cancelado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cancelado'],
      )!,
    );
  }

  @override
  $RecordatoriosTable createAlias(String alias) {
    return $RecordatoriosTable(attachedDatabase, alias);
  }
}

class Recordatorio extends DataClass implements Insertable<Recordatorio> {
  final int id;
  final String texto;
  final DateTime fecha;
  final bool exacto;
  final bool cancelado;
  const Recordatorio({
    required this.id,
    required this.texto,
    required this.fecha,
    required this.exacto,
    required this.cancelado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['texto'] = Variable<String>(texto);
    map['fecha'] = Variable<DateTime>(fecha);
    map['exacto'] = Variable<bool>(exacto);
    map['cancelado'] = Variable<bool>(cancelado);
    return map;
  }

  RecordatoriosCompanion toCompanion(bool nullToAbsent) {
    return RecordatoriosCompanion(
      id: Value(id),
      texto: Value(texto),
      fecha: Value(fecha),
      exacto: Value(exacto),
      cancelado: Value(cancelado),
    );
  }

  factory Recordatorio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recordatorio(
      id: serializer.fromJson<int>(json['id']),
      texto: serializer.fromJson<String>(json['texto']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      exacto: serializer.fromJson<bool>(json['exacto']),
      cancelado: serializer.fromJson<bool>(json['cancelado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'texto': serializer.toJson<String>(texto),
      'fecha': serializer.toJson<DateTime>(fecha),
      'exacto': serializer.toJson<bool>(exacto),
      'cancelado': serializer.toJson<bool>(cancelado),
    };
  }

  Recordatorio copyWith({
    int? id,
    String? texto,
    DateTime? fecha,
    bool? exacto,
    bool? cancelado,
  }) => Recordatorio(
    id: id ?? this.id,
    texto: texto ?? this.texto,
    fecha: fecha ?? this.fecha,
    exacto: exacto ?? this.exacto,
    cancelado: cancelado ?? this.cancelado,
  );
  Recordatorio copyWithCompanion(RecordatoriosCompanion data) {
    return Recordatorio(
      id: data.id.present ? data.id.value : this.id,
      texto: data.texto.present ? data.texto.value : this.texto,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      exacto: data.exacto.present ? data.exacto.value : this.exacto,
      cancelado: data.cancelado.present ? data.cancelado.value : this.cancelado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recordatorio(')
          ..write('id: $id, ')
          ..write('texto: $texto, ')
          ..write('fecha: $fecha, ')
          ..write('exacto: $exacto, ')
          ..write('cancelado: $cancelado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, texto, fecha, exacto, cancelado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recordatorio &&
          other.id == this.id &&
          other.texto == this.texto &&
          other.fecha == this.fecha &&
          other.exacto == this.exacto &&
          other.cancelado == this.cancelado);
}

class RecordatoriosCompanion extends UpdateCompanion<Recordatorio> {
  final Value<int> id;
  final Value<String> texto;
  final Value<DateTime> fecha;
  final Value<bool> exacto;
  final Value<bool> cancelado;
  const RecordatoriosCompanion({
    this.id = const Value.absent(),
    this.texto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.exacto = const Value.absent(),
    this.cancelado = const Value.absent(),
  });
  RecordatoriosCompanion.insert({
    this.id = const Value.absent(),
    required String texto,
    required DateTime fecha,
    this.exacto = const Value.absent(),
    this.cancelado = const Value.absent(),
  }) : texto = Value(texto),
       fecha = Value(fecha);
  static Insertable<Recordatorio> custom({
    Expression<int>? id,
    Expression<String>? texto,
    Expression<DateTime>? fecha,
    Expression<bool>? exacto,
    Expression<bool>? cancelado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (texto != null) 'texto': texto,
      if (fecha != null) 'fecha': fecha,
      if (exacto != null) 'exacto': exacto,
      if (cancelado != null) 'cancelado': cancelado,
    });
  }

  RecordatoriosCompanion copyWith({
    Value<int>? id,
    Value<String>? texto,
    Value<DateTime>? fecha,
    Value<bool>? exacto,
    Value<bool>? cancelado,
  }) {
    return RecordatoriosCompanion(
      id: id ?? this.id,
      texto: texto ?? this.texto,
      fecha: fecha ?? this.fecha,
      exacto: exacto ?? this.exacto,
      cancelado: cancelado ?? this.cancelado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (texto.present) {
      map['texto'] = Variable<String>(texto.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (exacto.present) {
      map['exacto'] = Variable<bool>(exacto.value);
    }
    if (cancelado.present) {
      map['cancelado'] = Variable<bool>(cancelado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordatoriosCompanion(')
          ..write('id: $id, ')
          ..write('texto: $texto, ')
          ..write('fecha: $fecha, ')
          ..write('exacto: $exacto, ')
          ..write('cancelado: $cancelado')
          ..write(')'))
        .toString();
  }
}

class $GastosTable extends Gastos with TableInfo<$GastosTable, Gasto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GastosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<double> monto = GeneratedColumn<double>(
    'monto',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monedaMeta = const VerificationMeta('moneda');
  @override
  late final GeneratedColumn<String> moneda = GeneratedColumn<String>(
    'moneda',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoUsdMeta = const VerificationMeta(
    'montoUsd',
  );
  @override
  late final GeneratedColumn<double> montoUsd = GeneratedColumn<double>(
    'monto_usd',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tasaMeta = const VerificationMeta('tasa');
  @override
  late final GeneratedColumn<double> tasa = GeneratedColumn<double>(
    'tasa',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descripcionMeta = const VerificationMeta(
    'descripcion',
  );
  @override
  late final GeneratedColumn<String> descripcion = GeneratedColumn<String>(
    'descripcion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaMeta = const VerificationMeta(
    'categoria',
  );
  @override
  late final GeneratedColumn<String> categoria = GeneratedColumn<String>(
    'categoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monto,
    moneda,
    montoUsd,
    tasa,
    descripcion,
    categoria,
    fecha,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gastos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Gasto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('moneda')) {
      context.handle(
        _monedaMeta,
        moneda.isAcceptableOrUnknown(data['moneda']!, _monedaMeta),
      );
    } else if (isInserting) {
      context.missing(_monedaMeta);
    }
    if (data.containsKey('monto_usd')) {
      context.handle(
        _montoUsdMeta,
        montoUsd.isAcceptableOrUnknown(data['monto_usd']!, _montoUsdMeta),
      );
    }
    if (data.containsKey('tasa')) {
      context.handle(
        _tasaMeta,
        tasa.isAcceptableOrUnknown(data['tasa']!, _tasaMeta),
      );
    }
    if (data.containsKey('descripcion')) {
      context.handle(
        _descripcionMeta,
        descripcion.isAcceptableOrUnknown(
          data['descripcion']!,
          _descripcionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descripcionMeta);
    }
    if (data.containsKey('categoria')) {
      context.handle(
        _categoriaMeta,
        categoria.isAcceptableOrUnknown(data['categoria']!, _categoriaMeta),
      );
    } else if (isInserting) {
      context.missing(_categoriaMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Gasto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gasto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto'],
      )!,
      moneda: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moneda'],
      )!,
      montoUsd: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto_usd'],
      ),
      tasa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tasa'],
      ),
      descripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion'],
      )!,
      categoria: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
    );
  }

  @override
  $GastosTable createAlias(String alias) {
    return $GastosTable(attachedDatabase, alias);
  }
}

class Gasto extends DataClass implements Insertable<Gasto> {
  final int id;
  final double monto;
  final String moneda;
  final double? montoUsd;
  final double? tasa;
  final String descripcion;
  final String categoria;
  final DateTime fecha;
  const Gasto({
    required this.id,
    required this.monto,
    required this.moneda,
    this.montoUsd,
    this.tasa,
    required this.descripcion,
    required this.categoria,
    required this.fecha,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monto'] = Variable<double>(monto);
    map['moneda'] = Variable<String>(moneda);
    if (!nullToAbsent || montoUsd != null) {
      map['monto_usd'] = Variable<double>(montoUsd);
    }
    if (!nullToAbsent || tasa != null) {
      map['tasa'] = Variable<double>(tasa);
    }
    map['descripcion'] = Variable<String>(descripcion);
    map['categoria'] = Variable<String>(categoria);
    map['fecha'] = Variable<DateTime>(fecha);
    return map;
  }

  GastosCompanion toCompanion(bool nullToAbsent) {
    return GastosCompanion(
      id: Value(id),
      monto: Value(monto),
      moneda: Value(moneda),
      montoUsd: montoUsd == null && nullToAbsent
          ? const Value.absent()
          : Value(montoUsd),
      tasa: tasa == null && nullToAbsent ? const Value.absent() : Value(tasa),
      descripcion: Value(descripcion),
      categoria: Value(categoria),
      fecha: Value(fecha),
    );
  }

  factory Gasto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gasto(
      id: serializer.fromJson<int>(json['id']),
      monto: serializer.fromJson<double>(json['monto']),
      moneda: serializer.fromJson<String>(json['moneda']),
      montoUsd: serializer.fromJson<double?>(json['montoUsd']),
      tasa: serializer.fromJson<double?>(json['tasa']),
      descripcion: serializer.fromJson<String>(json['descripcion']),
      categoria: serializer.fromJson<String>(json['categoria']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monto': serializer.toJson<double>(monto),
      'moneda': serializer.toJson<String>(moneda),
      'montoUsd': serializer.toJson<double?>(montoUsd),
      'tasa': serializer.toJson<double?>(tasa),
      'descripcion': serializer.toJson<String>(descripcion),
      'categoria': serializer.toJson<String>(categoria),
      'fecha': serializer.toJson<DateTime>(fecha),
    };
  }

  Gasto copyWith({
    int? id,
    double? monto,
    String? moneda,
    Value<double?> montoUsd = const Value.absent(),
    Value<double?> tasa = const Value.absent(),
    String? descripcion,
    String? categoria,
    DateTime? fecha,
  }) => Gasto(
    id: id ?? this.id,
    monto: monto ?? this.monto,
    moneda: moneda ?? this.moneda,
    montoUsd: montoUsd.present ? montoUsd.value : this.montoUsd,
    tasa: tasa.present ? tasa.value : this.tasa,
    descripcion: descripcion ?? this.descripcion,
    categoria: categoria ?? this.categoria,
    fecha: fecha ?? this.fecha,
  );
  Gasto copyWithCompanion(GastosCompanion data) {
    return Gasto(
      id: data.id.present ? data.id.value : this.id,
      monto: data.monto.present ? data.monto.value : this.monto,
      moneda: data.moneda.present ? data.moneda.value : this.moneda,
      montoUsd: data.montoUsd.present ? data.montoUsd.value : this.montoUsd,
      tasa: data.tasa.present ? data.tasa.value : this.tasa,
      descripcion: data.descripcion.present
          ? data.descripcion.value
          : this.descripcion,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Gasto(')
          ..write('id: $id, ')
          ..write('monto: $monto, ')
          ..write('moneda: $moneda, ')
          ..write('montoUsd: $montoUsd, ')
          ..write('tasa: $tasa, ')
          ..write('descripcion: $descripcion, ')
          ..write('categoria: $categoria, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monto,
    moneda,
    montoUsd,
    tasa,
    descripcion,
    categoria,
    fecha,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Gasto &&
          other.id == this.id &&
          other.monto == this.monto &&
          other.moneda == this.moneda &&
          other.montoUsd == this.montoUsd &&
          other.tasa == this.tasa &&
          other.descripcion == this.descripcion &&
          other.categoria == this.categoria &&
          other.fecha == this.fecha);
}

class GastosCompanion extends UpdateCompanion<Gasto> {
  final Value<int> id;
  final Value<double> monto;
  final Value<String> moneda;
  final Value<double?> montoUsd;
  final Value<double?> tasa;
  final Value<String> descripcion;
  final Value<String> categoria;
  final Value<DateTime> fecha;
  const GastosCompanion({
    this.id = const Value.absent(),
    this.monto = const Value.absent(),
    this.moneda = const Value.absent(),
    this.montoUsd = const Value.absent(),
    this.tasa = const Value.absent(),
    this.descripcion = const Value.absent(),
    this.categoria = const Value.absent(),
    this.fecha = const Value.absent(),
  });
  GastosCompanion.insert({
    this.id = const Value.absent(),
    required double monto,
    required String moneda,
    this.montoUsd = const Value.absent(),
    this.tasa = const Value.absent(),
    required String descripcion,
    required String categoria,
    required DateTime fecha,
  }) : monto = Value(monto),
       moneda = Value(moneda),
       descripcion = Value(descripcion),
       categoria = Value(categoria),
       fecha = Value(fecha);
  static Insertable<Gasto> custom({
    Expression<int>? id,
    Expression<double>? monto,
    Expression<String>? moneda,
    Expression<double>? montoUsd,
    Expression<double>? tasa,
    Expression<String>? descripcion,
    Expression<String>? categoria,
    Expression<DateTime>? fecha,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monto != null) 'monto': monto,
      if (moneda != null) 'moneda': moneda,
      if (montoUsd != null) 'monto_usd': montoUsd,
      if (tasa != null) 'tasa': tasa,
      if (descripcion != null) 'descripcion': descripcion,
      if (categoria != null) 'categoria': categoria,
      if (fecha != null) 'fecha': fecha,
    });
  }

  GastosCompanion copyWith({
    Value<int>? id,
    Value<double>? monto,
    Value<String>? moneda,
    Value<double?>? montoUsd,
    Value<double?>? tasa,
    Value<String>? descripcion,
    Value<String>? categoria,
    Value<DateTime>? fecha,
  }) {
    return GastosCompanion(
      id: id ?? this.id,
      monto: monto ?? this.monto,
      moneda: moneda ?? this.moneda,
      montoUsd: montoUsd ?? this.montoUsd,
      tasa: tasa ?? this.tasa,
      descripcion: descripcion ?? this.descripcion,
      categoria: categoria ?? this.categoria,
      fecha: fecha ?? this.fecha,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monto.present) {
      map['monto'] = Variable<double>(monto.value);
    }
    if (moneda.present) {
      map['moneda'] = Variable<String>(moneda.value);
    }
    if (montoUsd.present) {
      map['monto_usd'] = Variable<double>(montoUsd.value);
    }
    if (tasa.present) {
      map['tasa'] = Variable<double>(tasa.value);
    }
    if (descripcion.present) {
      map['descripcion'] = Variable<String>(descripcion.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(categoria.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GastosCompanion(')
          ..write('id: $id, ')
          ..write('monto: $monto, ')
          ..write('moneda: $moneda, ')
          ..write('montoUsd: $montoUsd, ')
          ..write('tasa: $tasa, ')
          ..write('descripcion: $descripcion, ')
          ..write('categoria: $categoria, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }
}

class $MensajesTable extends Mensajes with TableInfo<$MensajesTable, Mensaje> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MensajesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _rolMeta = const VerificationMeta('rol');
  @override
  late final GeneratedColumn<String> rol = GeneratedColumn<String>(
    'rol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contenidoCifradoMeta = const VerificationMeta(
    'contenidoCifrado',
  );
  @override
  late final GeneratedColumn<String> contenidoCifrado = GeneratedColumn<String>(
    'contenido_cifrado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, rol, contenidoCifrado, fecha];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mensajes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mensaje> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('rol')) {
      context.handle(
        _rolMeta,
        rol.isAcceptableOrUnknown(data['rol']!, _rolMeta),
      );
    } else if (isInserting) {
      context.missing(_rolMeta);
    }
    if (data.containsKey('contenido_cifrado')) {
      context.handle(
        _contenidoCifradoMeta,
        contenidoCifrado.isAcceptableOrUnknown(
          data['contenido_cifrado']!,
          _contenidoCifradoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contenidoCifradoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Mensaje map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mensaje(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      rol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rol'],
      )!,
      contenidoCifrado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contenido_cifrado'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
    );
  }

  @override
  $MensajesTable createAlias(String alias) {
    return $MensajesTable(attachedDatabase, alias);
  }
}

class Mensaje extends DataClass implements Insertable<Mensaje> {
  final int id;
  final String rol;
  final String contenidoCifrado;
  final DateTime fecha;
  const Mensaje({
    required this.id,
    required this.rol,
    required this.contenidoCifrado,
    required this.fecha,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['rol'] = Variable<String>(rol);
    map['contenido_cifrado'] = Variable<String>(contenidoCifrado);
    map['fecha'] = Variable<DateTime>(fecha);
    return map;
  }

  MensajesCompanion toCompanion(bool nullToAbsent) {
    return MensajesCompanion(
      id: Value(id),
      rol: Value(rol),
      contenidoCifrado: Value(contenidoCifrado),
      fecha: Value(fecha),
    );
  }

  factory Mensaje.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mensaje(
      id: serializer.fromJson<int>(json['id']),
      rol: serializer.fromJson<String>(json['rol']),
      contenidoCifrado: serializer.fromJson<String>(json['contenidoCifrado']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'rol': serializer.toJson<String>(rol),
      'contenidoCifrado': serializer.toJson<String>(contenidoCifrado),
      'fecha': serializer.toJson<DateTime>(fecha),
    };
  }

  Mensaje copyWith({
    int? id,
    String? rol,
    String? contenidoCifrado,
    DateTime? fecha,
  }) => Mensaje(
    id: id ?? this.id,
    rol: rol ?? this.rol,
    contenidoCifrado: contenidoCifrado ?? this.contenidoCifrado,
    fecha: fecha ?? this.fecha,
  );
  Mensaje copyWithCompanion(MensajesCompanion data) {
    return Mensaje(
      id: data.id.present ? data.id.value : this.id,
      rol: data.rol.present ? data.rol.value : this.rol,
      contenidoCifrado: data.contenidoCifrado.present
          ? data.contenidoCifrado.value
          : this.contenidoCifrado,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mensaje(')
          ..write('id: $id, ')
          ..write('rol: $rol, ')
          ..write('contenidoCifrado: $contenidoCifrado, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, rol, contenidoCifrado, fecha);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mensaje &&
          other.id == this.id &&
          other.rol == this.rol &&
          other.contenidoCifrado == this.contenidoCifrado &&
          other.fecha == this.fecha);
}

class MensajesCompanion extends UpdateCompanion<Mensaje> {
  final Value<int> id;
  final Value<String> rol;
  final Value<String> contenidoCifrado;
  final Value<DateTime> fecha;
  const MensajesCompanion({
    this.id = const Value.absent(),
    this.rol = const Value.absent(),
    this.contenidoCifrado = const Value.absent(),
    this.fecha = const Value.absent(),
  });
  MensajesCompanion.insert({
    this.id = const Value.absent(),
    required String rol,
    required String contenidoCifrado,
    required DateTime fecha,
  }) : rol = Value(rol),
       contenidoCifrado = Value(contenidoCifrado),
       fecha = Value(fecha);
  static Insertable<Mensaje> custom({
    Expression<int>? id,
    Expression<String>? rol,
    Expression<String>? contenidoCifrado,
    Expression<DateTime>? fecha,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rol != null) 'rol': rol,
      if (contenidoCifrado != null) 'contenido_cifrado': contenidoCifrado,
      if (fecha != null) 'fecha': fecha,
    });
  }

  MensajesCompanion copyWith({
    Value<int>? id,
    Value<String>? rol,
    Value<String>? contenidoCifrado,
    Value<DateTime>? fecha,
  }) {
    return MensajesCompanion(
      id: id ?? this.id,
      rol: rol ?? this.rol,
      contenidoCifrado: contenidoCifrado ?? this.contenidoCifrado,
      fecha: fecha ?? this.fecha,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (rol.present) {
      map['rol'] = Variable<String>(rol.value);
    }
    if (contenidoCifrado.present) {
      map['contenido_cifrado'] = Variable<String>(contenidoCifrado.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MensajesCompanion(')
          ..write('id: $id, ')
          ..write('rol: $rol, ')
          ..write('contenidoCifrado: $contenidoCifrado, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }
}

class $TareasTable extends Tareas with TableInfo<$TareasTable, Tarea> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TareasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hechaMeta = const VerificationMeta('hecha');
  @override
  late final GeneratedColumn<bool> hecha = GeneratedColumn<bool>(
    'hecha',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hecha" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _venceMeta = const VerificationMeta('vence');
  @override
  late final GeneratedColumn<DateTime> vence = GeneratedColumn<DateTime>(
    'vence',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, titulo, hecha, creada, vence];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tareas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tarea> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('hecha')) {
      context.handle(
        _hechaMeta,
        hecha.isAcceptableOrUnknown(data['hecha']!, _hechaMeta),
      );
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    if (data.containsKey('vence')) {
      context.handle(
        _venceMeta,
        vence.isAcceptableOrUnknown(data['vence']!, _venceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tarea map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tarea(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      hecha: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hecha'],
      )!,
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
      vence: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vence'],
      ),
    );
  }

  @override
  $TareasTable createAlias(String alias) {
    return $TareasTable(attachedDatabase, alias);
  }
}

class Tarea extends DataClass implements Insertable<Tarea> {
  final int id;
  final String titulo;
  final bool hecha;
  final DateTime creada;
  final DateTime? vence;
  const Tarea({
    required this.id,
    required this.titulo,
    required this.hecha,
    required this.creada,
    this.vence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['titulo'] = Variable<String>(titulo);
    map['hecha'] = Variable<bool>(hecha);
    map['creada'] = Variable<DateTime>(creada);
    if (!nullToAbsent || vence != null) {
      map['vence'] = Variable<DateTime>(vence);
    }
    return map;
  }

  TareasCompanion toCompanion(bool nullToAbsent) {
    return TareasCompanion(
      id: Value(id),
      titulo: Value(titulo),
      hecha: Value(hecha),
      creada: Value(creada),
      vence: vence == null && nullToAbsent
          ? const Value.absent()
          : Value(vence),
    );
  }

  factory Tarea.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tarea(
      id: serializer.fromJson<int>(json['id']),
      titulo: serializer.fromJson<String>(json['titulo']),
      hecha: serializer.fromJson<bool>(json['hecha']),
      creada: serializer.fromJson<DateTime>(json['creada']),
      vence: serializer.fromJson<DateTime?>(json['vence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titulo': serializer.toJson<String>(titulo),
      'hecha': serializer.toJson<bool>(hecha),
      'creada': serializer.toJson<DateTime>(creada),
      'vence': serializer.toJson<DateTime?>(vence),
    };
  }

  Tarea copyWith({
    int? id,
    String? titulo,
    bool? hecha,
    DateTime? creada,
    Value<DateTime?> vence = const Value.absent(),
  }) => Tarea(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    hecha: hecha ?? this.hecha,
    creada: creada ?? this.creada,
    vence: vence.present ? vence.value : this.vence,
  );
  Tarea copyWithCompanion(TareasCompanion data) {
    return Tarea(
      id: data.id.present ? data.id.value : this.id,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      hecha: data.hecha.present ? data.hecha.value : this.hecha,
      creada: data.creada.present ? data.creada.value : this.creada,
      vence: data.vence.present ? data.vence.value : this.vence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tarea(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('hecha: $hecha, ')
          ..write('creada: $creada, ')
          ..write('vence: $vence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, titulo, hecha, creada, vence);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tarea &&
          other.id == this.id &&
          other.titulo == this.titulo &&
          other.hecha == this.hecha &&
          other.creada == this.creada &&
          other.vence == this.vence);
}

class TareasCompanion extends UpdateCompanion<Tarea> {
  final Value<int> id;
  final Value<String> titulo;
  final Value<bool> hecha;
  final Value<DateTime> creada;
  final Value<DateTime?> vence;
  const TareasCompanion({
    this.id = const Value.absent(),
    this.titulo = const Value.absent(),
    this.hecha = const Value.absent(),
    this.creada = const Value.absent(),
    this.vence = const Value.absent(),
  });
  TareasCompanion.insert({
    this.id = const Value.absent(),
    required String titulo,
    this.hecha = const Value.absent(),
    required DateTime creada,
    this.vence = const Value.absent(),
  }) : titulo = Value(titulo),
       creada = Value(creada);
  static Insertable<Tarea> custom({
    Expression<int>? id,
    Expression<String>? titulo,
    Expression<bool>? hecha,
    Expression<DateTime>? creada,
    Expression<DateTime>? vence,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titulo != null) 'titulo': titulo,
      if (hecha != null) 'hecha': hecha,
      if (creada != null) 'creada': creada,
      if (vence != null) 'vence': vence,
    });
  }

  TareasCompanion copyWith({
    Value<int>? id,
    Value<String>? titulo,
    Value<bool>? hecha,
    Value<DateTime>? creada,
    Value<DateTime?>? vence,
  }) {
    return TareasCompanion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      hecha: hecha ?? this.hecha,
      creada: creada ?? this.creada,
      vence: vence ?? this.vence,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (hecha.present) {
      map['hecha'] = Variable<bool>(hecha.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    if (vence.present) {
      map['vence'] = Variable<DateTime>(vence.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TareasCompanion(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('hecha: $hecha, ')
          ..write('creada: $creada, ')
          ..write('vence: $vence')
          ..write(')'))
        .toString();
  }
}

class $HabitosTable extends Habitos with TableInfo<$HabitosTable, Habito> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoMeta = const VerificationMeta('creado');
  @override
  late final GeneratedColumn<DateTime> creado = GeneratedColumn<DateTime>(
    'creado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, creado];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habitos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Habito> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('creado')) {
      context.handle(
        _creadoMeta,
        creado.isAcceptableOrUnknown(data['creado']!, _creadoMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Habito map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Habito(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      creado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado'],
      )!,
    );
  }

  @override
  $HabitosTable createAlias(String alias) {
    return $HabitosTable(attachedDatabase, alias);
  }
}

class Habito extends DataClass implements Insertable<Habito> {
  final int id;
  final String nombre;
  final DateTime creado;
  const Habito({required this.id, required this.nombre, required this.creado});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['creado'] = Variable<DateTime>(creado);
    return map;
  }

  HabitosCompanion toCompanion(bool nullToAbsent) {
    return HabitosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      creado: Value(creado),
    );
  }

  factory Habito.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Habito(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      creado: serializer.fromJson<DateTime>(json['creado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'creado': serializer.toJson<DateTime>(creado),
    };
  }

  Habito copyWith({int? id, String? nombre, DateTime? creado}) => Habito(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    creado: creado ?? this.creado,
  );
  Habito copyWithCompanion(HabitosCompanion data) {
    return Habito(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      creado: data.creado.present ? data.creado.value : this.creado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Habito(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('creado: $creado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, creado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Habito &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.creado == this.creado);
}

class HabitosCompanion extends UpdateCompanion<Habito> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<DateTime> creado;
  const HabitosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.creado = const Value.absent(),
  });
  HabitosCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required DateTime creado,
  }) : nombre = Value(nombre),
       creado = Value(creado);
  static Insertable<Habito> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<DateTime>? creado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (creado != null) 'creado': creado,
    });
  }

  HabitosCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<DateTime>? creado,
  }) {
    return HabitosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      creado: creado ?? this.creado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (creado.present) {
      map['creado'] = Variable<DateTime>(creado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('creado: $creado')
          ..write(')'))
        .toString();
  }
}

class $MarcasHabitoTable extends MarcasHabito
    with TableInfo<$MarcasHabitoTable, MarcasHabitoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarcasHabitoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _habitoMeta = const VerificationMeta('habito');
  @override
  late final GeneratedColumn<int> habito = GeneratedColumn<int>(
    'habito',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diaMeta = const VerificationMeta('dia');
  @override
  late final GeneratedColumn<String> dia = GeneratedColumn<String>(
    'dia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, habito, dia];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'marcas_habito';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarcasHabitoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('habito')) {
      context.handle(
        _habitoMeta,
        habito.isAcceptableOrUnknown(data['habito']!, _habitoMeta),
      );
    } else if (isInserting) {
      context.missing(_habitoMeta);
    }
    if (data.containsKey('dia')) {
      context.handle(
        _diaMeta,
        dia.isAcceptableOrUnknown(data['dia']!, _diaMeta),
      );
    } else if (isInserting) {
      context.missing(_diaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {habito, dia},
  ];
  @override
  MarcasHabitoData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarcasHabitoData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      habito: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habito'],
      )!,
      dia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dia'],
      )!,
    );
  }

  @override
  $MarcasHabitoTable createAlias(String alias) {
    return $MarcasHabitoTable(attachedDatabase, alias);
  }
}

class MarcasHabitoData extends DataClass
    implements Insertable<MarcasHabitoData> {
  final int id;
  final int habito;
  final String dia;
  const MarcasHabitoData({
    required this.id,
    required this.habito,
    required this.dia,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['habito'] = Variable<int>(habito);
    map['dia'] = Variable<String>(dia);
    return map;
  }

  MarcasHabitoCompanion toCompanion(bool nullToAbsent) {
    return MarcasHabitoCompanion(
      id: Value(id),
      habito: Value(habito),
      dia: Value(dia),
    );
  }

  factory MarcasHabitoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarcasHabitoData(
      id: serializer.fromJson<int>(json['id']),
      habito: serializer.fromJson<int>(json['habito']),
      dia: serializer.fromJson<String>(json['dia']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'habito': serializer.toJson<int>(habito),
      'dia': serializer.toJson<String>(dia),
    };
  }

  MarcasHabitoData copyWith({int? id, int? habito, String? dia}) =>
      MarcasHabitoData(
        id: id ?? this.id,
        habito: habito ?? this.habito,
        dia: dia ?? this.dia,
      );
  MarcasHabitoData copyWithCompanion(MarcasHabitoCompanion data) {
    return MarcasHabitoData(
      id: data.id.present ? data.id.value : this.id,
      habito: data.habito.present ? data.habito.value : this.habito,
      dia: data.dia.present ? data.dia.value : this.dia,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarcasHabitoData(')
          ..write('id: $id, ')
          ..write('habito: $habito, ')
          ..write('dia: $dia')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, habito, dia);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarcasHabitoData &&
          other.id == this.id &&
          other.habito == this.habito &&
          other.dia == this.dia);
}

class MarcasHabitoCompanion extends UpdateCompanion<MarcasHabitoData> {
  final Value<int> id;
  final Value<int> habito;
  final Value<String> dia;
  const MarcasHabitoCompanion({
    this.id = const Value.absent(),
    this.habito = const Value.absent(),
    this.dia = const Value.absent(),
  });
  MarcasHabitoCompanion.insert({
    this.id = const Value.absent(),
    required int habito,
    required String dia,
  }) : habito = Value(habito),
       dia = Value(dia);
  static Insertable<MarcasHabitoData> custom({
    Expression<int>? id,
    Expression<int>? habito,
    Expression<String>? dia,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (habito != null) 'habito': habito,
      if (dia != null) 'dia': dia,
    });
  }

  MarcasHabitoCompanion copyWith({
    Value<int>? id,
    Value<int>? habito,
    Value<String>? dia,
  }) {
    return MarcasHabitoCompanion(
      id: id ?? this.id,
      habito: habito ?? this.habito,
      dia: dia ?? this.dia,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (habito.present) {
      map['habito'] = Variable<int>(habito.value);
    }
    if (dia.present) {
      map['dia'] = Variable<String>(dia.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarcasHabitoCompanion(')
          ..write('id: $id, ')
          ..write('habito: $habito, ')
          ..write('dia: $dia')
          ..write(')'))
        .toString();
  }
}

class $ActasTable extends Actas with TableInfo<$ActasTable, Acta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transcripcionMeta = const VerificationMeta(
    'transcripcion',
  );
  @override
  late final GeneratedColumn<String> transcripcion = GeneratedColumn<String>(
    'transcripcion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actaMeta = const VerificationMeta('acta');
  @override
  late final GeneratedColumn<String> acta = GeneratedColumn<String>(
    'acta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rutaAudioMeta = const VerificationMeta(
    'rutaAudio',
  );
  @override
  late final GeneratedColumn<String> rutaAudio = GeneratedColumn<String>(
    'ruta_audio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    titulo,
    transcripcion,
    acta,
    rutaAudio,
    creada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'actas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Acta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('transcripcion')) {
      context.handle(
        _transcripcionMeta,
        transcripcion.isAcceptableOrUnknown(
          data['transcripcion']!,
          _transcripcionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcripcionMeta);
    }
    if (data.containsKey('acta')) {
      context.handle(
        _actaMeta,
        acta.isAcceptableOrUnknown(data['acta']!, _actaMeta),
      );
    } else if (isInserting) {
      context.missing(_actaMeta);
    }
    if (data.containsKey('ruta_audio')) {
      context.handle(
        _rutaAudioMeta,
        rutaAudio.isAcceptableOrUnknown(data['ruta_audio']!, _rutaAudioMeta),
      );
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Acta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Acta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      transcripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcripcion'],
      )!,
      acta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acta'],
      )!,
      rutaAudio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta_audio'],
      ),
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
    );
  }

  @override
  $ActasTable createAlias(String alias) {
    return $ActasTable(attachedDatabase, alias);
  }
}

class Acta extends DataClass implements Insertable<Acta> {
  final int id;
  final String titulo;
  final String transcripcion;
  final String acta;
  final String? rutaAudio;
  final DateTime creada;
  const Acta({
    required this.id,
    required this.titulo,
    required this.transcripcion,
    required this.acta,
    this.rutaAudio,
    required this.creada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['titulo'] = Variable<String>(titulo);
    map['transcripcion'] = Variable<String>(transcripcion);
    map['acta'] = Variable<String>(acta);
    if (!nullToAbsent || rutaAudio != null) {
      map['ruta_audio'] = Variable<String>(rutaAudio);
    }
    map['creada'] = Variable<DateTime>(creada);
    return map;
  }

  ActasCompanion toCompanion(bool nullToAbsent) {
    return ActasCompanion(
      id: Value(id),
      titulo: Value(titulo),
      transcripcion: Value(transcripcion),
      acta: Value(acta),
      rutaAudio: rutaAudio == null && nullToAbsent
          ? const Value.absent()
          : Value(rutaAudio),
      creada: Value(creada),
    );
  }

  factory Acta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Acta(
      id: serializer.fromJson<int>(json['id']),
      titulo: serializer.fromJson<String>(json['titulo']),
      transcripcion: serializer.fromJson<String>(json['transcripcion']),
      acta: serializer.fromJson<String>(json['acta']),
      rutaAudio: serializer.fromJson<String?>(json['rutaAudio']),
      creada: serializer.fromJson<DateTime>(json['creada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titulo': serializer.toJson<String>(titulo),
      'transcripcion': serializer.toJson<String>(transcripcion),
      'acta': serializer.toJson<String>(acta),
      'rutaAudio': serializer.toJson<String?>(rutaAudio),
      'creada': serializer.toJson<DateTime>(creada),
    };
  }

  Acta copyWith({
    int? id,
    String? titulo,
    String? transcripcion,
    String? acta,
    Value<String?> rutaAudio = const Value.absent(),
    DateTime? creada,
  }) => Acta(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    transcripcion: transcripcion ?? this.transcripcion,
    acta: acta ?? this.acta,
    rutaAudio: rutaAudio.present ? rutaAudio.value : this.rutaAudio,
    creada: creada ?? this.creada,
  );
  Acta copyWithCompanion(ActasCompanion data) {
    return Acta(
      id: data.id.present ? data.id.value : this.id,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      transcripcion: data.transcripcion.present
          ? data.transcripcion.value
          : this.transcripcion,
      acta: data.acta.present ? data.acta.value : this.acta,
      rutaAudio: data.rutaAudio.present ? data.rutaAudio.value : this.rutaAudio,
      creada: data.creada.present ? data.creada.value : this.creada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Acta(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('transcripcion: $transcripcion, ')
          ..write('acta: $acta, ')
          ..write('rutaAudio: $rutaAudio, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, titulo, transcripcion, acta, rutaAudio, creada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Acta &&
          other.id == this.id &&
          other.titulo == this.titulo &&
          other.transcripcion == this.transcripcion &&
          other.acta == this.acta &&
          other.rutaAudio == this.rutaAudio &&
          other.creada == this.creada);
}

class ActasCompanion extends UpdateCompanion<Acta> {
  final Value<int> id;
  final Value<String> titulo;
  final Value<String> transcripcion;
  final Value<String> acta;
  final Value<String?> rutaAudio;
  final Value<DateTime> creada;
  const ActasCompanion({
    this.id = const Value.absent(),
    this.titulo = const Value.absent(),
    this.transcripcion = const Value.absent(),
    this.acta = const Value.absent(),
    this.rutaAudio = const Value.absent(),
    this.creada = const Value.absent(),
  });
  ActasCompanion.insert({
    this.id = const Value.absent(),
    required String titulo,
    required String transcripcion,
    required String acta,
    this.rutaAudio = const Value.absent(),
    required DateTime creada,
  }) : titulo = Value(titulo),
       transcripcion = Value(transcripcion),
       acta = Value(acta),
       creada = Value(creada);
  static Insertable<Acta> custom({
    Expression<int>? id,
    Expression<String>? titulo,
    Expression<String>? transcripcion,
    Expression<String>? acta,
    Expression<String>? rutaAudio,
    Expression<DateTime>? creada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titulo != null) 'titulo': titulo,
      if (transcripcion != null) 'transcripcion': transcripcion,
      if (acta != null) 'acta': acta,
      if (rutaAudio != null) 'ruta_audio': rutaAudio,
      if (creada != null) 'creada': creada,
    });
  }

  ActasCompanion copyWith({
    Value<int>? id,
    Value<String>? titulo,
    Value<String>? transcripcion,
    Value<String>? acta,
    Value<String?>? rutaAudio,
    Value<DateTime>? creada,
  }) {
    return ActasCompanion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      transcripcion: transcripcion ?? this.transcripcion,
      acta: acta ?? this.acta,
      rutaAudio: rutaAudio ?? this.rutaAudio,
      creada: creada ?? this.creada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (transcripcion.present) {
      map['transcripcion'] = Variable<String>(transcripcion.value);
    }
    if (acta.present) {
      map['acta'] = Variable<String>(acta.value);
    }
    if (rutaAudio.present) {
      map['ruta_audio'] = Variable<String>(rutaAudio.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActasCompanion(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('transcripcion: $transcripcion, ')
          ..write('acta: $acta, ')
          ..write('rutaAudio: $rutaAudio, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }
}

class $RutinasTable extends Rutinas with TableInfo<$RutinasTable, Rutina> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RutinasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pasosMeta = const VerificationMeta('pasos');
  @override
  late final GeneratedColumn<String> pasos = GeneratedColumn<String>(
    'pasos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _umbralBateriaMeta = const VerificationMeta(
    'umbralBateria',
  );
  @override
  late final GeneratedColumn<int> umbralBateria = GeneratedColumn<int>(
    'umbral_bateria',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
    'activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activa" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    pasos,
    umbralBateria,
    activa,
    creada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rutinas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Rutina> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('pasos')) {
      context.handle(
        _pasosMeta,
        pasos.isAcceptableOrUnknown(data['pasos']!, _pasosMeta),
      );
    } else if (isInserting) {
      context.missing(_pasosMeta);
    }
    if (data.containsKey('umbral_bateria')) {
      context.handle(
        _umbralBateriaMeta,
        umbralBateria.isAcceptableOrUnknown(
          data['umbral_bateria']!,
          _umbralBateriaMeta,
        ),
      );
    }
    if (data.containsKey('activa')) {
      context.handle(
        _activaMeta,
        activa.isAcceptableOrUnknown(data['activa']!, _activaMeta),
      );
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Rutina map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rutina(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      pasos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pasos'],
      )!,
      umbralBateria: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}umbral_bateria'],
      ),
      activa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activa'],
      )!,
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
    );
  }

  @override
  $RutinasTable createAlias(String alias) {
    return $RutinasTable(attachedDatabase, alias);
  }
}

class Rutina extends DataClass implements Insertable<Rutina> {
  final int id;
  final String nombre;
  final String pasos;
  final int? umbralBateria;
  final bool activa;
  final DateTime creada;
  const Rutina({
    required this.id,
    required this.nombre,
    required this.pasos,
    this.umbralBateria,
    required this.activa,
    required this.creada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['pasos'] = Variable<String>(pasos);
    if (!nullToAbsent || umbralBateria != null) {
      map['umbral_bateria'] = Variable<int>(umbralBateria);
    }
    map['activa'] = Variable<bool>(activa);
    map['creada'] = Variable<DateTime>(creada);
    return map;
  }

  RutinasCompanion toCompanion(bool nullToAbsent) {
    return RutinasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      pasos: Value(pasos),
      umbralBateria: umbralBateria == null && nullToAbsent
          ? const Value.absent()
          : Value(umbralBateria),
      activa: Value(activa),
      creada: Value(creada),
    );
  }

  factory Rutina.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rutina(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      pasos: serializer.fromJson<String>(json['pasos']),
      umbralBateria: serializer.fromJson<int?>(json['umbralBateria']),
      activa: serializer.fromJson<bool>(json['activa']),
      creada: serializer.fromJson<DateTime>(json['creada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'pasos': serializer.toJson<String>(pasos),
      'umbralBateria': serializer.toJson<int?>(umbralBateria),
      'activa': serializer.toJson<bool>(activa),
      'creada': serializer.toJson<DateTime>(creada),
    };
  }

  Rutina copyWith({
    int? id,
    String? nombre,
    String? pasos,
    Value<int?> umbralBateria = const Value.absent(),
    bool? activa,
    DateTime? creada,
  }) => Rutina(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    pasos: pasos ?? this.pasos,
    umbralBateria: umbralBateria.present
        ? umbralBateria.value
        : this.umbralBateria,
    activa: activa ?? this.activa,
    creada: creada ?? this.creada,
  );
  Rutina copyWithCompanion(RutinasCompanion data) {
    return Rutina(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      pasos: data.pasos.present ? data.pasos.value : this.pasos,
      umbralBateria: data.umbralBateria.present
          ? data.umbralBateria.value
          : this.umbralBateria,
      activa: data.activa.present ? data.activa.value : this.activa,
      creada: data.creada.present ? data.creada.value : this.creada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rutina(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('pasos: $pasos, ')
          ..write('umbralBateria: $umbralBateria, ')
          ..write('activa: $activa, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombre, pasos, umbralBateria, activa, creada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rutina &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.pasos == this.pasos &&
          other.umbralBateria == this.umbralBateria &&
          other.activa == this.activa &&
          other.creada == this.creada);
}

class RutinasCompanion extends UpdateCompanion<Rutina> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> pasos;
  final Value<int?> umbralBateria;
  final Value<bool> activa;
  final Value<DateTime> creada;
  const RutinasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.pasos = const Value.absent(),
    this.umbralBateria = const Value.absent(),
    this.activa = const Value.absent(),
    this.creada = const Value.absent(),
  });
  RutinasCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String pasos,
    this.umbralBateria = const Value.absent(),
    this.activa = const Value.absent(),
    required DateTime creada,
  }) : nombre = Value(nombre),
       pasos = Value(pasos),
       creada = Value(creada);
  static Insertable<Rutina> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? pasos,
    Expression<int>? umbralBateria,
    Expression<bool>? activa,
    Expression<DateTime>? creada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (pasos != null) 'pasos': pasos,
      if (umbralBateria != null) 'umbral_bateria': umbralBateria,
      if (activa != null) 'activa': activa,
      if (creada != null) 'creada': creada,
    });
  }

  RutinasCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? pasos,
    Value<int?>? umbralBateria,
    Value<bool>? activa,
    Value<DateTime>? creada,
  }) {
    return RutinasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      pasos: pasos ?? this.pasos,
      umbralBateria: umbralBateria ?? this.umbralBateria,
      activa: activa ?? this.activa,
      creada: creada ?? this.creada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (pasos.present) {
      map['pasos'] = Variable<String>(pasos.value);
    }
    if (umbralBateria.present) {
      map['umbral_bateria'] = Variable<int>(umbralBateria.value);
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RutinasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('pasos: $pasos, ')
          ..write('umbralBateria: $umbralBateria, ')
          ..write('activa: $activa, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }
}

class $LugaresTable extends Lugares with TableInfo<$LugaresTable, Lugar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LugaresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precisionMetrosMeta = const VerificationMeta(
    'precisionMetros',
  );
  @override
  late final GeneratedColumn<double> precisionMetros = GeneratedColumn<double>(
    'precision_metros',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    latitud,
    longitud,
    precisionMetros,
    creada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lugares';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lugar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudMeta);
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudMeta);
    }
    if (data.containsKey('precision_metros')) {
      context.handle(
        _precisionMetrosMeta,
        precisionMetros.isAcceptableOrUnknown(
          data['precision_metros']!,
          _precisionMetrosMeta,
        ),
      );
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lugar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lugar(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      )!,
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      )!,
      precisionMetros: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}precision_metros'],
      ),
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
    );
  }

  @override
  $LugaresTable createAlias(String alias) {
    return $LugaresTable(attachedDatabase, alias);
  }
}

class Lugar extends DataClass implements Insertable<Lugar> {
  final int id;
  final String nombre;
  final double latitud;
  final double longitud;
  final double? precisionMetros;
  final DateTime creada;
  const Lugar({
    required this.id,
    required this.nombre,
    required this.latitud,
    required this.longitud,
    this.precisionMetros,
    required this.creada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['latitud'] = Variable<double>(latitud);
    map['longitud'] = Variable<double>(longitud);
    if (!nullToAbsent || precisionMetros != null) {
      map['precision_metros'] = Variable<double>(precisionMetros);
    }
    map['creada'] = Variable<DateTime>(creada);
    return map;
  }

  LugaresCompanion toCompanion(bool nullToAbsent) {
    return LugaresCompanion(
      id: Value(id),
      nombre: Value(nombre),
      latitud: Value(latitud),
      longitud: Value(longitud),
      precisionMetros: precisionMetros == null && nullToAbsent
          ? const Value.absent()
          : Value(precisionMetros),
      creada: Value(creada),
    );
  }

  factory Lugar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lugar(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      latitud: serializer.fromJson<double>(json['latitud']),
      longitud: serializer.fromJson<double>(json['longitud']),
      precisionMetros: serializer.fromJson<double?>(json['precisionMetros']),
      creada: serializer.fromJson<DateTime>(json['creada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'latitud': serializer.toJson<double>(latitud),
      'longitud': serializer.toJson<double>(longitud),
      'precisionMetros': serializer.toJson<double?>(precisionMetros),
      'creada': serializer.toJson<DateTime>(creada),
    };
  }

  Lugar copyWith({
    int? id,
    String? nombre,
    double? latitud,
    double? longitud,
    Value<double?> precisionMetros = const Value.absent(),
    DateTime? creada,
  }) => Lugar(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    latitud: latitud ?? this.latitud,
    longitud: longitud ?? this.longitud,
    precisionMetros: precisionMetros.present
        ? precisionMetros.value
        : this.precisionMetros,
    creada: creada ?? this.creada,
  );
  Lugar copyWithCompanion(LugaresCompanion data) {
    return Lugar(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      precisionMetros: data.precisionMetros.present
          ? data.precisionMetros.value
          : this.precisionMetros,
      creada: data.creada.present ? data.creada.value : this.creada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lugar(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('precisionMetros: $precisionMetros, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombre, latitud, longitud, precisionMetros, creada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lugar &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.precisionMetros == this.precisionMetros &&
          other.creada == this.creada);
}

class LugaresCompanion extends UpdateCompanion<Lugar> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<double> latitud;
  final Value<double> longitud;
  final Value<double?> precisionMetros;
  final Value<DateTime> creada;
  const LugaresCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.precisionMetros = const Value.absent(),
    this.creada = const Value.absent(),
  });
  LugaresCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required double latitud,
    required double longitud,
    this.precisionMetros = const Value.absent(),
    required DateTime creada,
  }) : nombre = Value(nombre),
       latitud = Value(latitud),
       longitud = Value(longitud),
       creada = Value(creada);
  static Insertable<Lugar> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<double>? precisionMetros,
    Expression<DateTime>? creada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (precisionMetros != null) 'precision_metros': precisionMetros,
      if (creada != null) 'creada': creada,
    });
  }

  LugaresCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<double>? latitud,
    Value<double>? longitud,
    Value<double?>? precisionMetros,
    Value<DateTime>? creada,
  }) {
    return LugaresCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      precisionMetros: precisionMetros ?? this.precisionMetros,
      creada: creada ?? this.creada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (precisionMetros.present) {
      map['precision_metros'] = Variable<double>(precisionMetros.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LugaresCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('precisionMetros: $precisionMetros, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }
}

class $ClientesTable extends Clientes with TableInfo<$ClientesTable, Cliente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactoMeta = const VerificationMeta(
    'contacto',
  );
  @override
  late final GeneratedColumn<String> contacto = GeneratedColumn<String>(
    'contacto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, contacto, nota, creada];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cliente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('contacto')) {
      context.handle(
        _contactoMeta,
        contacto.isAcceptableOrUnknown(data['contacto']!, _contactoMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cliente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cliente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      contacto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contacto'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
    );
  }

  @override
  $ClientesTable createAlias(String alias) {
    return $ClientesTable(attachedDatabase, alias);
  }
}

class Cliente extends DataClass implements Insertable<Cliente> {
  final int id;
  final String nombre;
  final String? contacto;
  final String? nota;
  final DateTime creada;
  const Cliente({
    required this.id,
    required this.nombre,
    this.contacto,
    this.nota,
    required this.creada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || contacto != null) {
      map['contacto'] = Variable<String>(contacto);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['creada'] = Variable<DateTime>(creada);
    return map;
  }

  ClientesCompanion toCompanion(bool nullToAbsent) {
    return ClientesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      contacto: contacto == null && nullToAbsent
          ? const Value.absent()
          : Value(contacto),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      creada: Value(creada),
    );
  }

  factory Cliente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cliente(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      contacto: serializer.fromJson<String?>(json['contacto']),
      nota: serializer.fromJson<String?>(json['nota']),
      creada: serializer.fromJson<DateTime>(json['creada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'contacto': serializer.toJson<String?>(contacto),
      'nota': serializer.toJson<String?>(nota),
      'creada': serializer.toJson<DateTime>(creada),
    };
  }

  Cliente copyWith({
    int? id,
    String? nombre,
    Value<String?> contacto = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    DateTime? creada,
  }) => Cliente(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    contacto: contacto.present ? contacto.value : this.contacto,
    nota: nota.present ? nota.value : this.nota,
    creada: creada ?? this.creada,
  );
  Cliente copyWithCompanion(ClientesCompanion data) {
    return Cliente(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      contacto: data.contacto.present ? data.contacto.value : this.contacto,
      nota: data.nota.present ? data.nota.value : this.nota,
      creada: data.creada.present ? data.creada.value : this.creada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cliente(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('contacto: $contacto, ')
          ..write('nota: $nota, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, contacto, nota, creada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cliente &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.contacto == this.contacto &&
          other.nota == this.nota &&
          other.creada == this.creada);
}

class ClientesCompanion extends UpdateCompanion<Cliente> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String?> contacto;
  final Value<String?> nota;
  final Value<DateTime> creada;
  const ClientesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.contacto = const Value.absent(),
    this.nota = const Value.absent(),
    this.creada = const Value.absent(),
  });
  ClientesCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.contacto = const Value.absent(),
    this.nota = const Value.absent(),
    required DateTime creada,
  }) : nombre = Value(nombre),
       creada = Value(creada);
  static Insertable<Cliente> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? contacto,
    Expression<String>? nota,
    Expression<DateTime>? creada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (contacto != null) 'contacto': contacto,
      if (nota != null) 'nota': nota,
      if (creada != null) 'creada': creada,
    });
  }

  ClientesCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String?>? contacto,
    Value<String?>? nota,
    Value<DateTime>? creada,
  }) {
    return ClientesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      contacto: contacto ?? this.contacto,
      nota: nota ?? this.nota,
      creada: creada ?? this.creada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (contacto.present) {
      map['contacto'] = Variable<String>(contacto.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('contacto: $contacto, ')
          ..write('nota: $nota, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }
}

class $TrabajosTable extends Trabajos with TableInfo<$TrabajosTable, Trabajo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrabajosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<int> clienteId = GeneratedColumn<int>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('presupuesto'),
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<double> monto = GeneratedColumn<double>(
    'monto',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monedaMeta = const VerificationMeta('moneda');
  @override
  late final GeneratedColumn<String> moneda = GeneratedColumn<String>(
    'moneda',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('USD'),
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clienteId,
    titulo,
    estado,
    monto,
    moneda,
    creada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trabajos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Trabajo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    }
    if (data.containsKey('moneda')) {
      context.handle(
        _monedaMeta,
        moneda.isAcceptableOrUnknown(data['moneda']!, _monedaMeta),
      );
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Trabajo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Trabajo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cliente_id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto'],
      ),
      moneda: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moneda'],
      )!,
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
    );
  }

  @override
  $TrabajosTable createAlias(String alias) {
    return $TrabajosTable(attachedDatabase, alias);
  }
}

class Trabajo extends DataClass implements Insertable<Trabajo> {
  final int id;
  final int clienteId;
  final String titulo;
  final String estado;
  final double? monto;
  final String moneda;
  final DateTime creada;
  const Trabajo({
    required this.id,
    required this.clienteId,
    required this.titulo,
    required this.estado,
    this.monto,
    required this.moneda,
    required this.creada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cliente_id'] = Variable<int>(clienteId);
    map['titulo'] = Variable<String>(titulo);
    map['estado'] = Variable<String>(estado);
    if (!nullToAbsent || monto != null) {
      map['monto'] = Variable<double>(monto);
    }
    map['moneda'] = Variable<String>(moneda);
    map['creada'] = Variable<DateTime>(creada);
    return map;
  }

  TrabajosCompanion toCompanion(bool nullToAbsent) {
    return TrabajosCompanion(
      id: Value(id),
      clienteId: Value(clienteId),
      titulo: Value(titulo),
      estado: Value(estado),
      monto: monto == null && nullToAbsent
          ? const Value.absent()
          : Value(monto),
      moneda: Value(moneda),
      creada: Value(creada),
    );
  }

  factory Trabajo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Trabajo(
      id: serializer.fromJson<int>(json['id']),
      clienteId: serializer.fromJson<int>(json['clienteId']),
      titulo: serializer.fromJson<String>(json['titulo']),
      estado: serializer.fromJson<String>(json['estado']),
      monto: serializer.fromJson<double?>(json['monto']),
      moneda: serializer.fromJson<String>(json['moneda']),
      creada: serializer.fromJson<DateTime>(json['creada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clienteId': serializer.toJson<int>(clienteId),
      'titulo': serializer.toJson<String>(titulo),
      'estado': serializer.toJson<String>(estado),
      'monto': serializer.toJson<double?>(monto),
      'moneda': serializer.toJson<String>(moneda),
      'creada': serializer.toJson<DateTime>(creada),
    };
  }

  Trabajo copyWith({
    int? id,
    int? clienteId,
    String? titulo,
    String? estado,
    Value<double?> monto = const Value.absent(),
    String? moneda,
    DateTime? creada,
  }) => Trabajo(
    id: id ?? this.id,
    clienteId: clienteId ?? this.clienteId,
    titulo: titulo ?? this.titulo,
    estado: estado ?? this.estado,
    monto: monto.present ? monto.value : this.monto,
    moneda: moneda ?? this.moneda,
    creada: creada ?? this.creada,
  );
  Trabajo copyWithCompanion(TrabajosCompanion data) {
    return Trabajo(
      id: data.id.present ? data.id.value : this.id,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      estado: data.estado.present ? data.estado.value : this.estado,
      monto: data.monto.present ? data.monto.value : this.monto,
      moneda: data.moneda.present ? data.moneda.value : this.moneda,
      creada: data.creada.present ? data.creada.value : this.creada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Trabajo(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('titulo: $titulo, ')
          ..write('estado: $estado, ')
          ..write('monto: $monto, ')
          ..write('moneda: $moneda, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, clienteId, titulo, estado, monto, moneda, creada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Trabajo &&
          other.id == this.id &&
          other.clienteId == this.clienteId &&
          other.titulo == this.titulo &&
          other.estado == this.estado &&
          other.monto == this.monto &&
          other.moneda == this.moneda &&
          other.creada == this.creada);
}

class TrabajosCompanion extends UpdateCompanion<Trabajo> {
  final Value<int> id;
  final Value<int> clienteId;
  final Value<String> titulo;
  final Value<String> estado;
  final Value<double?> monto;
  final Value<String> moneda;
  final Value<DateTime> creada;
  const TrabajosCompanion({
    this.id = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.titulo = const Value.absent(),
    this.estado = const Value.absent(),
    this.monto = const Value.absent(),
    this.moneda = const Value.absent(),
    this.creada = const Value.absent(),
  });
  TrabajosCompanion.insert({
    this.id = const Value.absent(),
    required int clienteId,
    required String titulo,
    this.estado = const Value.absent(),
    this.monto = const Value.absent(),
    this.moneda = const Value.absent(),
    required DateTime creada,
  }) : clienteId = Value(clienteId),
       titulo = Value(titulo),
       creada = Value(creada);
  static Insertable<Trabajo> custom({
    Expression<int>? id,
    Expression<int>? clienteId,
    Expression<String>? titulo,
    Expression<String>? estado,
    Expression<double>? monto,
    Expression<String>? moneda,
    Expression<DateTime>? creada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clienteId != null) 'cliente_id': clienteId,
      if (titulo != null) 'titulo': titulo,
      if (estado != null) 'estado': estado,
      if (monto != null) 'monto': monto,
      if (moneda != null) 'moneda': moneda,
      if (creada != null) 'creada': creada,
    });
  }

  TrabajosCompanion copyWith({
    Value<int>? id,
    Value<int>? clienteId,
    Value<String>? titulo,
    Value<String>? estado,
    Value<double?>? monto,
    Value<String>? moneda,
    Value<DateTime>? creada,
  }) {
    return TrabajosCompanion(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      titulo: titulo ?? this.titulo,
      estado: estado ?? this.estado,
      monto: monto ?? this.monto,
      moneda: moneda ?? this.moneda,
      creada: creada ?? this.creada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<int>(clienteId.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (monto.present) {
      map['monto'] = Variable<double>(monto.value);
    }
    if (moneda.present) {
      map['moneda'] = Variable<String>(moneda.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrabajosCompanion(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('titulo: $titulo, ')
          ..write('estado: $estado, ')
          ..write('monto: $monto, ')
          ..write('moneda: $moneda, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }
}

class $SesionesTrabajoTable extends SesionesTrabajo
    with TableInfo<$SesionesTrabajoTable, SesionTrabajo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SesionesTrabajoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _trabajoIdMeta = const VerificationMeta(
    'trabajoId',
  );
  @override
  late final GeneratedColumn<int> trabajoId = GeneratedColumn<int>(
    'trabajo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inicioMeta = const VerificationMeta('inicio');
  @override
  late final GeneratedColumn<DateTime> inicio = GeneratedColumn<DateTime>(
    'inicio',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finMeta = const VerificationMeta('fin');
  @override
  late final GeneratedColumn<DateTime> fin = GeneratedColumn<DateTime>(
    'fin',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, trabajoId, inicio, fin];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sesiones_trabajo';
  @override
  VerificationContext validateIntegrity(
    Insertable<SesionTrabajo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('trabajo_id')) {
      context.handle(
        _trabajoIdMeta,
        trabajoId.isAcceptableOrUnknown(data['trabajo_id']!, _trabajoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trabajoIdMeta);
    }
    if (data.containsKey('inicio')) {
      context.handle(
        _inicioMeta,
        inicio.isAcceptableOrUnknown(data['inicio']!, _inicioMeta),
      );
    } else if (isInserting) {
      context.missing(_inicioMeta);
    }
    if (data.containsKey('fin')) {
      context.handle(
        _finMeta,
        fin.isAcceptableOrUnknown(data['fin']!, _finMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SesionTrabajo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SesionTrabajo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      trabajoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trabajo_id'],
      )!,
      inicio: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}inicio'],
      )!,
      fin: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fin'],
      ),
    );
  }

  @override
  $SesionesTrabajoTable createAlias(String alias) {
    return $SesionesTrabajoTable(attachedDatabase, alias);
  }
}

class SesionTrabajo extends DataClass implements Insertable<SesionTrabajo> {
  final int id;
  final int trabajoId;
  final DateTime inicio;
  final DateTime? fin;
  const SesionTrabajo({
    required this.id,
    required this.trabajoId,
    required this.inicio,
    this.fin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['trabajo_id'] = Variable<int>(trabajoId);
    map['inicio'] = Variable<DateTime>(inicio);
    if (!nullToAbsent || fin != null) {
      map['fin'] = Variable<DateTime>(fin);
    }
    return map;
  }

  SesionesTrabajoCompanion toCompanion(bool nullToAbsent) {
    return SesionesTrabajoCompanion(
      id: Value(id),
      trabajoId: Value(trabajoId),
      inicio: Value(inicio),
      fin: fin == null && nullToAbsent ? const Value.absent() : Value(fin),
    );
  }

  factory SesionTrabajo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SesionTrabajo(
      id: serializer.fromJson<int>(json['id']),
      trabajoId: serializer.fromJson<int>(json['trabajoId']),
      inicio: serializer.fromJson<DateTime>(json['inicio']),
      fin: serializer.fromJson<DateTime?>(json['fin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'trabajoId': serializer.toJson<int>(trabajoId),
      'inicio': serializer.toJson<DateTime>(inicio),
      'fin': serializer.toJson<DateTime?>(fin),
    };
  }

  SesionTrabajo copyWith({
    int? id,
    int? trabajoId,
    DateTime? inicio,
    Value<DateTime?> fin = const Value.absent(),
  }) => SesionTrabajo(
    id: id ?? this.id,
    trabajoId: trabajoId ?? this.trabajoId,
    inicio: inicio ?? this.inicio,
    fin: fin.present ? fin.value : this.fin,
  );
  SesionTrabajo copyWithCompanion(SesionesTrabajoCompanion data) {
    return SesionTrabajo(
      id: data.id.present ? data.id.value : this.id,
      trabajoId: data.trabajoId.present ? data.trabajoId.value : this.trabajoId,
      inicio: data.inicio.present ? data.inicio.value : this.inicio,
      fin: data.fin.present ? data.fin.value : this.fin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SesionTrabajo(')
          ..write('id: $id, ')
          ..write('trabajoId: $trabajoId, ')
          ..write('inicio: $inicio, ')
          ..write('fin: $fin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, trabajoId, inicio, fin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SesionTrabajo &&
          other.id == this.id &&
          other.trabajoId == this.trabajoId &&
          other.inicio == this.inicio &&
          other.fin == this.fin);
}

class SesionesTrabajoCompanion extends UpdateCompanion<SesionTrabajo> {
  final Value<int> id;
  final Value<int> trabajoId;
  final Value<DateTime> inicio;
  final Value<DateTime?> fin;
  const SesionesTrabajoCompanion({
    this.id = const Value.absent(),
    this.trabajoId = const Value.absent(),
    this.inicio = const Value.absent(),
    this.fin = const Value.absent(),
  });
  SesionesTrabajoCompanion.insert({
    this.id = const Value.absent(),
    required int trabajoId,
    required DateTime inicio,
    this.fin = const Value.absent(),
  }) : trabajoId = Value(trabajoId),
       inicio = Value(inicio);
  static Insertable<SesionTrabajo> custom({
    Expression<int>? id,
    Expression<int>? trabajoId,
    Expression<DateTime>? inicio,
    Expression<DateTime>? fin,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trabajoId != null) 'trabajo_id': trabajoId,
      if (inicio != null) 'inicio': inicio,
      if (fin != null) 'fin': fin,
    });
  }

  SesionesTrabajoCompanion copyWith({
    Value<int>? id,
    Value<int>? trabajoId,
    Value<DateTime>? inicio,
    Value<DateTime?>? fin,
  }) {
    return SesionesTrabajoCompanion(
      id: id ?? this.id,
      trabajoId: trabajoId ?? this.trabajoId,
      inicio: inicio ?? this.inicio,
      fin: fin ?? this.fin,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (trabajoId.present) {
      map['trabajo_id'] = Variable<int>(trabajoId.value);
    }
    if (inicio.present) {
      map['inicio'] = Variable<DateTime>(inicio.value);
    }
    if (fin.present) {
      map['fin'] = Variable<DateTime>(fin.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SesionesTrabajoCompanion(')
          ..write('id: $id, ')
          ..write('trabajoId: $trabajoId, ')
          ..write('inicio: $inicio, ')
          ..write('fin: $fin')
          ..write(')'))
        .toString();
  }
}

class $BorradoresTextoTable extends BorradoresTexto
    with TableInfo<$BorradoresTextoTable, BorradorTexto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BorradoresTextoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuerpoMeta = const VerificationMeta('cuerpo');
  @override
  late final GeneratedColumn<String> cuerpo = GeneratedColumn<String>(
    'cuerpo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadaMeta = const VerificationMeta(
    'actualizada',
  );
  @override
  late final GeneratedColumn<DateTime> actualizada = GeneratedColumn<DateTime>(
    'actualizada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    titulo,
    cuerpo,
    creada,
    actualizada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'borradores_texto';
  @override
  VerificationContext validateIntegrity(
    Insertable<BorradorTexto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('cuerpo')) {
      context.handle(
        _cuerpoMeta,
        cuerpo.isAcceptableOrUnknown(data['cuerpo']!, _cuerpoMeta),
      );
    } else if (isInserting) {
      context.missing(_cuerpoMeta);
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    if (data.containsKey('actualizada')) {
      context.handle(
        _actualizadaMeta,
        actualizada.isAcceptableOrUnknown(
          data['actualizada']!,
          _actualizadaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BorradorTexto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BorradorTexto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      cuerpo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuerpo'],
      )!,
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
      actualizada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizada'],
      )!,
    );
  }

  @override
  $BorradoresTextoTable createAlias(String alias) {
    return $BorradoresTextoTable(attachedDatabase, alias);
  }
}

class BorradorTexto extends DataClass implements Insertable<BorradorTexto> {
  final int id;
  final String titulo;
  final String cuerpo;
  final DateTime creada;
  final DateTime actualizada;
  const BorradorTexto({
    required this.id,
    required this.titulo,
    required this.cuerpo,
    required this.creada,
    required this.actualizada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['titulo'] = Variable<String>(titulo);
    map['cuerpo'] = Variable<String>(cuerpo);
    map['creada'] = Variable<DateTime>(creada);
    map['actualizada'] = Variable<DateTime>(actualizada);
    return map;
  }

  BorradoresTextoCompanion toCompanion(bool nullToAbsent) {
    return BorradoresTextoCompanion(
      id: Value(id),
      titulo: Value(titulo),
      cuerpo: Value(cuerpo),
      creada: Value(creada),
      actualizada: Value(actualizada),
    );
  }

  factory BorradorTexto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BorradorTexto(
      id: serializer.fromJson<int>(json['id']),
      titulo: serializer.fromJson<String>(json['titulo']),
      cuerpo: serializer.fromJson<String>(json['cuerpo']),
      creada: serializer.fromJson<DateTime>(json['creada']),
      actualizada: serializer.fromJson<DateTime>(json['actualizada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titulo': serializer.toJson<String>(titulo),
      'cuerpo': serializer.toJson<String>(cuerpo),
      'creada': serializer.toJson<DateTime>(creada),
      'actualizada': serializer.toJson<DateTime>(actualizada),
    };
  }

  BorradorTexto copyWith({
    int? id,
    String? titulo,
    String? cuerpo,
    DateTime? creada,
    DateTime? actualizada,
  }) => BorradorTexto(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    cuerpo: cuerpo ?? this.cuerpo,
    creada: creada ?? this.creada,
    actualizada: actualizada ?? this.actualizada,
  );
  BorradorTexto copyWithCompanion(BorradoresTextoCompanion data) {
    return BorradorTexto(
      id: data.id.present ? data.id.value : this.id,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      cuerpo: data.cuerpo.present ? data.cuerpo.value : this.cuerpo,
      creada: data.creada.present ? data.creada.value : this.creada,
      actualizada: data.actualizada.present
          ? data.actualizada.value
          : this.actualizada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BorradorTexto(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('cuerpo: $cuerpo, ')
          ..write('creada: $creada, ')
          ..write('actualizada: $actualizada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, titulo, cuerpo, creada, actualizada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BorradorTexto &&
          other.id == this.id &&
          other.titulo == this.titulo &&
          other.cuerpo == this.cuerpo &&
          other.creada == this.creada &&
          other.actualizada == this.actualizada);
}

class BorradoresTextoCompanion extends UpdateCompanion<BorradorTexto> {
  final Value<int> id;
  final Value<String> titulo;
  final Value<String> cuerpo;
  final Value<DateTime> creada;
  final Value<DateTime> actualizada;
  const BorradoresTextoCompanion({
    this.id = const Value.absent(),
    this.titulo = const Value.absent(),
    this.cuerpo = const Value.absent(),
    this.creada = const Value.absent(),
    this.actualizada = const Value.absent(),
  });
  BorradoresTextoCompanion.insert({
    this.id = const Value.absent(),
    required String titulo,
    required String cuerpo,
    required DateTime creada,
    required DateTime actualizada,
  }) : titulo = Value(titulo),
       cuerpo = Value(cuerpo),
       creada = Value(creada),
       actualizada = Value(actualizada);
  static Insertable<BorradorTexto> custom({
    Expression<int>? id,
    Expression<String>? titulo,
    Expression<String>? cuerpo,
    Expression<DateTime>? creada,
    Expression<DateTime>? actualizada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titulo != null) 'titulo': titulo,
      if (cuerpo != null) 'cuerpo': cuerpo,
      if (creada != null) 'creada': creada,
      if (actualizada != null) 'actualizada': actualizada,
    });
  }

  BorradoresTextoCompanion copyWith({
    Value<int>? id,
    Value<String>? titulo,
    Value<String>? cuerpo,
    Value<DateTime>? creada,
    Value<DateTime>? actualizada,
  }) {
    return BorradoresTextoCompanion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      cuerpo: cuerpo ?? this.cuerpo,
      creada: creada ?? this.creada,
      actualizada: actualizada ?? this.actualizada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (cuerpo.present) {
      map['cuerpo'] = Variable<String>(cuerpo.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    if (actualizada.present) {
      map['actualizada'] = Variable<DateTime>(actualizada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BorradoresTextoCompanion(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('cuerpo: $cuerpo, ')
          ..write('creada: $creada, ')
          ..write('actualizada: $actualizada')
          ..write(')'))
        .toString();
  }
}

class $TarjetasEstudioTable extends TarjetasEstudio
    with TableInfo<$TarjetasEstudioTable, TarjetaEstudio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TarjetasEstudioTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _frenteMeta = const VerificationMeta('frente');
  @override
  late final GeneratedColumn<String> frente = GeneratedColumn<String>(
    'frente',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reversoMeta = const VerificationMeta(
    'reverso',
  );
  @override
  late final GeneratedColumn<String> reverso = GeneratedColumn<String>(
    'reverso',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _facilidadMeta = const VerificationMeta(
    'facilidad',
  );
  @override
  late final GeneratedColumn<double> facilidad = GeneratedColumn<double>(
    'facilidad',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _intervaloDiasMeta = const VerificationMeta(
    'intervaloDias',
  );
  @override
  late final GeneratedColumn<int> intervaloDias = GeneratedColumn<int>(
    'intervalo_dias',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repeticionesMeta = const VerificationMeta(
    'repeticiones',
  );
  @override
  late final GeneratedColumn<int> repeticiones = GeneratedColumn<int>(
    'repeticiones',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _proximaMeta = const VerificationMeta(
    'proxima',
  );
  @override
  late final GeneratedColumn<DateTime> proxima = GeneratedColumn<DateTime>(
    'proxima',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enCursoMeta = const VerificationMeta(
    'enCurso',
  );
  @override
  late final GeneratedColumn<bool> enCurso = GeneratedColumn<bool>(
    'en_curso',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("en_curso" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    frente,
    reverso,
    facilidad,
    intervaloDias,
    repeticiones,
    proxima,
    enCurso,
    creada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tarjetas_estudio';
  @override
  VerificationContext validateIntegrity(
    Insertable<TarjetaEstudio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('frente')) {
      context.handle(
        _frenteMeta,
        frente.isAcceptableOrUnknown(data['frente']!, _frenteMeta),
      );
    } else if (isInserting) {
      context.missing(_frenteMeta);
    }
    if (data.containsKey('reverso')) {
      context.handle(
        _reversoMeta,
        reverso.isAcceptableOrUnknown(data['reverso']!, _reversoMeta),
      );
    } else if (isInserting) {
      context.missing(_reversoMeta);
    }
    if (data.containsKey('facilidad')) {
      context.handle(
        _facilidadMeta,
        facilidad.isAcceptableOrUnknown(data['facilidad']!, _facilidadMeta),
      );
    }
    if (data.containsKey('intervalo_dias')) {
      context.handle(
        _intervaloDiasMeta,
        intervaloDias.isAcceptableOrUnknown(
          data['intervalo_dias']!,
          _intervaloDiasMeta,
        ),
      );
    }
    if (data.containsKey('repeticiones')) {
      context.handle(
        _repeticionesMeta,
        repeticiones.isAcceptableOrUnknown(
          data['repeticiones']!,
          _repeticionesMeta,
        ),
      );
    }
    if (data.containsKey('proxima')) {
      context.handle(
        _proximaMeta,
        proxima.isAcceptableOrUnknown(data['proxima']!, _proximaMeta),
      );
    } else if (isInserting) {
      context.missing(_proximaMeta);
    }
    if (data.containsKey('en_curso')) {
      context.handle(
        _enCursoMeta,
        enCurso.isAcceptableOrUnknown(data['en_curso']!, _enCursoMeta),
      );
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TarjetaEstudio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TarjetaEstudio(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      frente: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frente'],
      )!,
      reverso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverso'],
      )!,
      facilidad: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}facilidad'],
      )!,
      intervaloDias: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intervalo_dias'],
      )!,
      repeticiones: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeticiones'],
      )!,
      proxima: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}proxima'],
      )!,
      enCurso: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}en_curso'],
      )!,
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
    );
  }

  @override
  $TarjetasEstudioTable createAlias(String alias) {
    return $TarjetasEstudioTable(attachedDatabase, alias);
  }
}

class TarjetaEstudio extends DataClass implements Insertable<TarjetaEstudio> {
  final int id;
  final String frente;
  final String reverso;
  final double facilidad;
  final int intervaloDias;
  final int repeticiones;
  final DateTime proxima;
  final bool enCurso;
  final DateTime creada;
  const TarjetaEstudio({
    required this.id,
    required this.frente,
    required this.reverso,
    required this.facilidad,
    required this.intervaloDias,
    required this.repeticiones,
    required this.proxima,
    required this.enCurso,
    required this.creada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['frente'] = Variable<String>(frente);
    map['reverso'] = Variable<String>(reverso);
    map['facilidad'] = Variable<double>(facilidad);
    map['intervalo_dias'] = Variable<int>(intervaloDias);
    map['repeticiones'] = Variable<int>(repeticiones);
    map['proxima'] = Variable<DateTime>(proxima);
    map['en_curso'] = Variable<bool>(enCurso);
    map['creada'] = Variable<DateTime>(creada);
    return map;
  }

  TarjetasEstudioCompanion toCompanion(bool nullToAbsent) {
    return TarjetasEstudioCompanion(
      id: Value(id),
      frente: Value(frente),
      reverso: Value(reverso),
      facilidad: Value(facilidad),
      intervaloDias: Value(intervaloDias),
      repeticiones: Value(repeticiones),
      proxima: Value(proxima),
      enCurso: Value(enCurso),
      creada: Value(creada),
    );
  }

  factory TarjetaEstudio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TarjetaEstudio(
      id: serializer.fromJson<int>(json['id']),
      frente: serializer.fromJson<String>(json['frente']),
      reverso: serializer.fromJson<String>(json['reverso']),
      facilidad: serializer.fromJson<double>(json['facilidad']),
      intervaloDias: serializer.fromJson<int>(json['intervaloDias']),
      repeticiones: serializer.fromJson<int>(json['repeticiones']),
      proxima: serializer.fromJson<DateTime>(json['proxima']),
      enCurso: serializer.fromJson<bool>(json['enCurso']),
      creada: serializer.fromJson<DateTime>(json['creada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'frente': serializer.toJson<String>(frente),
      'reverso': serializer.toJson<String>(reverso),
      'facilidad': serializer.toJson<double>(facilidad),
      'intervaloDias': serializer.toJson<int>(intervaloDias),
      'repeticiones': serializer.toJson<int>(repeticiones),
      'proxima': serializer.toJson<DateTime>(proxima),
      'enCurso': serializer.toJson<bool>(enCurso),
      'creada': serializer.toJson<DateTime>(creada),
    };
  }

  TarjetaEstudio copyWith({
    int? id,
    String? frente,
    String? reverso,
    double? facilidad,
    int? intervaloDias,
    int? repeticiones,
    DateTime? proxima,
    bool? enCurso,
    DateTime? creada,
  }) => TarjetaEstudio(
    id: id ?? this.id,
    frente: frente ?? this.frente,
    reverso: reverso ?? this.reverso,
    facilidad: facilidad ?? this.facilidad,
    intervaloDias: intervaloDias ?? this.intervaloDias,
    repeticiones: repeticiones ?? this.repeticiones,
    proxima: proxima ?? this.proxima,
    enCurso: enCurso ?? this.enCurso,
    creada: creada ?? this.creada,
  );
  TarjetaEstudio copyWithCompanion(TarjetasEstudioCompanion data) {
    return TarjetaEstudio(
      id: data.id.present ? data.id.value : this.id,
      frente: data.frente.present ? data.frente.value : this.frente,
      reverso: data.reverso.present ? data.reverso.value : this.reverso,
      facilidad: data.facilidad.present ? data.facilidad.value : this.facilidad,
      intervaloDias: data.intervaloDias.present
          ? data.intervaloDias.value
          : this.intervaloDias,
      repeticiones: data.repeticiones.present
          ? data.repeticiones.value
          : this.repeticiones,
      proxima: data.proxima.present ? data.proxima.value : this.proxima,
      enCurso: data.enCurso.present ? data.enCurso.value : this.enCurso,
      creada: data.creada.present ? data.creada.value : this.creada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TarjetaEstudio(')
          ..write('id: $id, ')
          ..write('frente: $frente, ')
          ..write('reverso: $reverso, ')
          ..write('facilidad: $facilidad, ')
          ..write('intervaloDias: $intervaloDias, ')
          ..write('repeticiones: $repeticiones, ')
          ..write('proxima: $proxima, ')
          ..write('enCurso: $enCurso, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    frente,
    reverso,
    facilidad,
    intervaloDias,
    repeticiones,
    proxima,
    enCurso,
    creada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TarjetaEstudio &&
          other.id == this.id &&
          other.frente == this.frente &&
          other.reverso == this.reverso &&
          other.facilidad == this.facilidad &&
          other.intervaloDias == this.intervaloDias &&
          other.repeticiones == this.repeticiones &&
          other.proxima == this.proxima &&
          other.enCurso == this.enCurso &&
          other.creada == this.creada);
}

class TarjetasEstudioCompanion extends UpdateCompanion<TarjetaEstudio> {
  final Value<int> id;
  final Value<String> frente;
  final Value<String> reverso;
  final Value<double> facilidad;
  final Value<int> intervaloDias;
  final Value<int> repeticiones;
  final Value<DateTime> proxima;
  final Value<bool> enCurso;
  final Value<DateTime> creada;
  const TarjetasEstudioCompanion({
    this.id = const Value.absent(),
    this.frente = const Value.absent(),
    this.reverso = const Value.absent(),
    this.facilidad = const Value.absent(),
    this.intervaloDias = const Value.absent(),
    this.repeticiones = const Value.absent(),
    this.proxima = const Value.absent(),
    this.enCurso = const Value.absent(),
    this.creada = const Value.absent(),
  });
  TarjetasEstudioCompanion.insert({
    this.id = const Value.absent(),
    required String frente,
    required String reverso,
    this.facilidad = const Value.absent(),
    this.intervaloDias = const Value.absent(),
    this.repeticiones = const Value.absent(),
    required DateTime proxima,
    this.enCurso = const Value.absent(),
    required DateTime creada,
  }) : frente = Value(frente),
       reverso = Value(reverso),
       proxima = Value(proxima),
       creada = Value(creada);
  static Insertable<TarjetaEstudio> custom({
    Expression<int>? id,
    Expression<String>? frente,
    Expression<String>? reverso,
    Expression<double>? facilidad,
    Expression<int>? intervaloDias,
    Expression<int>? repeticiones,
    Expression<DateTime>? proxima,
    Expression<bool>? enCurso,
    Expression<DateTime>? creada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (frente != null) 'frente': frente,
      if (reverso != null) 'reverso': reverso,
      if (facilidad != null) 'facilidad': facilidad,
      if (intervaloDias != null) 'intervalo_dias': intervaloDias,
      if (repeticiones != null) 'repeticiones': repeticiones,
      if (proxima != null) 'proxima': proxima,
      if (enCurso != null) 'en_curso': enCurso,
      if (creada != null) 'creada': creada,
    });
  }

  TarjetasEstudioCompanion copyWith({
    Value<int>? id,
    Value<String>? frente,
    Value<String>? reverso,
    Value<double>? facilidad,
    Value<int>? intervaloDias,
    Value<int>? repeticiones,
    Value<DateTime>? proxima,
    Value<bool>? enCurso,
    Value<DateTime>? creada,
  }) {
    return TarjetasEstudioCompanion(
      id: id ?? this.id,
      frente: frente ?? this.frente,
      reverso: reverso ?? this.reverso,
      facilidad: facilidad ?? this.facilidad,
      intervaloDias: intervaloDias ?? this.intervaloDias,
      repeticiones: repeticiones ?? this.repeticiones,
      proxima: proxima ?? this.proxima,
      enCurso: enCurso ?? this.enCurso,
      creada: creada ?? this.creada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (frente.present) {
      map['frente'] = Variable<String>(frente.value);
    }
    if (reverso.present) {
      map['reverso'] = Variable<String>(reverso.value);
    }
    if (facilidad.present) {
      map['facilidad'] = Variable<double>(facilidad.value);
    }
    if (intervaloDias.present) {
      map['intervalo_dias'] = Variable<int>(intervaloDias.value);
    }
    if (repeticiones.present) {
      map['repeticiones'] = Variable<int>(repeticiones.value);
    }
    if (proxima.present) {
      map['proxima'] = Variable<DateTime>(proxima.value);
    }
    if (enCurso.present) {
      map['en_curso'] = Variable<bool>(enCurso.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TarjetasEstudioCompanion(')
          ..write('id: $id, ')
          ..write('frente: $frente, ')
          ..write('reverso: $reverso, ')
          ..write('facilidad: $facilidad, ')
          ..write('intervaloDias: $intervaloDias, ')
          ..write('repeticiones: $repeticiones, ')
          ..write('proxima: $proxima, ')
          ..write('enCurso: $enCurso, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }
}

class $EnlacesTable extends Enlaces
    with TableInfo<$EnlacesTable, EnlaceGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnlacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadaMeta = const VerificationMeta('creada');
  @override
  late final GeneratedColumn<DateTime> creada = GeneratedColumn<DateTime>(
    'creada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, url, creada];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'enlaces';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnlaceGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('creada')) {
      context.handle(
        _creadaMeta,
        creada.isAcceptableOrUnknown(data['creada']!, _creadaMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EnlaceGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnlaceGuardado(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      creada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada'],
      )!,
    );
  }

  @override
  $EnlacesTable createAlias(String alias) {
    return $EnlacesTable(attachedDatabase, alias);
  }
}

class EnlaceGuardado extends DataClass implements Insertable<EnlaceGuardado> {
  final int id;
  final String nombre;
  final String url;
  final DateTime creada;
  const EnlaceGuardado({
    required this.id,
    required this.nombre,
    required this.url,
    required this.creada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['url'] = Variable<String>(url);
    map['creada'] = Variable<DateTime>(creada);
    return map;
  }

  EnlacesCompanion toCompanion(bool nullToAbsent) {
    return EnlacesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      url: Value(url),
      creada: Value(creada),
    );
  }

  factory EnlaceGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnlaceGuardado(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      url: serializer.fromJson<String>(json['url']),
      creada: serializer.fromJson<DateTime>(json['creada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'url': serializer.toJson<String>(url),
      'creada': serializer.toJson<DateTime>(creada),
    };
  }

  EnlaceGuardado copyWith({
    int? id,
    String? nombre,
    String? url,
    DateTime? creada,
  }) => EnlaceGuardado(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    url: url ?? this.url,
    creada: creada ?? this.creada,
  );
  EnlaceGuardado copyWithCompanion(EnlacesCompanion data) {
    return EnlaceGuardado(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      url: data.url.present ? data.url.value : this.url,
      creada: data.creada.present ? data.creada.value : this.creada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnlaceGuardado(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('url: $url, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, url, creada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnlaceGuardado &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.url == this.url &&
          other.creada == this.creada);
}

class EnlacesCompanion extends UpdateCompanion<EnlaceGuardado> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> url;
  final Value<DateTime> creada;
  const EnlacesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.url = const Value.absent(),
    this.creada = const Value.absent(),
  });
  EnlacesCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String url,
    required DateTime creada,
  }) : nombre = Value(nombre),
       url = Value(url),
       creada = Value(creada);
  static Insertable<EnlaceGuardado> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? url,
    Expression<DateTime>? creada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (url != null) 'url': url,
      if (creada != null) 'creada': creada,
    });
  }

  EnlacesCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? url,
    Value<DateTime>? creada,
  }) {
    return EnlacesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      url: url ?? this.url,
      creada: creada ?? this.creada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (creada.present) {
      map['creada'] = Variable<DateTime>(creada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnlacesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('url: $url, ')
          ..write('creada: $creada')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseDatos extends GeneratedDatabase {
  _$BaseDatos(QueryExecutor e) : super(e);
  $BaseDatosManager get managers => $BaseDatosManager(this);
  late final $NotasTable notas = $NotasTable(this);
  late final $RecordatoriosTable recordatorios = $RecordatoriosTable(this);
  late final $GastosTable gastos = $GastosTable(this);
  late final $MensajesTable mensajes = $MensajesTable(this);
  late final $TareasTable tareas = $TareasTable(this);
  late final $HabitosTable habitos = $HabitosTable(this);
  late final $MarcasHabitoTable marcasHabito = $MarcasHabitoTable(this);
  late final $ActasTable actas = $ActasTable(this);
  late final $RutinasTable rutinas = $RutinasTable(this);
  late final $LugaresTable lugares = $LugaresTable(this);
  late final $ClientesTable clientes = $ClientesTable(this);
  late final $TrabajosTable trabajos = $TrabajosTable(this);
  late final $SesionesTrabajoTable sesionesTrabajo = $SesionesTrabajoTable(
    this,
  );
  late final $BorradoresTextoTable borradoresTexto = $BorradoresTextoTable(
    this,
  );
  late final $TarjetasEstudioTable tarjetasEstudio = $TarjetasEstudioTable(
    this,
  );
  late final $EnlacesTable enlaces = $EnlacesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    notas,
    recordatorios,
    gastos,
    mensajes,
    tareas,
    habitos,
    marcasHabito,
    actas,
    rutinas,
    lugares,
    clientes,
    trabajos,
    sesionesTrabajo,
    borradoresTexto,
    tarjetasEstudio,
    enlaces,
  ];
}

typedef $$NotasTableCreateCompanionBuilder = NotasCompanion Function({
  Value<int> id,
  required String titulo,
  required String contenido,
  required DateTime creada,
  required DateTime actualizada,
  Value<String?> embedding,
});
typedef $$NotasTableUpdateCompanionBuilder = NotasCompanion Function({
  Value<int> id,
  Value<String> titulo,
  Value<String> contenido,
  Value<DateTime> creada,
  Value<DateTime> actualizada,
  Value<String?> embedding,
});

class $$NotasTableFilterComposer extends Composer<_$BaseDatos, $NotasTable> {
  $$NotasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contenido => $composableBuilder(
    column: $table.contenido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizada => $composableBuilder(
    column: $table.actualizada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotasTableOrderingComposer extends Composer<_$BaseDatos, $NotasTable> {
  $$NotasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contenido => $composableBuilder(
    column: $table.contenido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizada => $composableBuilder(
    column: $table.actualizada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotasTableAnnotationComposer
    extends Composer<_$BaseDatos, $NotasTable> {
  $$NotasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get contenido =>
      $composableBuilder(column: $table.contenido, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizada => $composableBuilder(
    column: $table.actualizada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get embedding =>
      $composableBuilder(column: $table.embedding, builder: (column) => column);
}

class $$NotasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $NotasTable,
          Nota,
          $$NotasTableFilterComposer,
          $$NotasTableOrderingComposer,
          $$NotasTableAnnotationComposer,
          $$NotasTableCreateCompanionBuilder,
          $$NotasTableUpdateCompanionBuilder,
          (Nota, BaseReferences<_$BaseDatos, $NotasTable, Nota>),
          Nota,
          PrefetchHooks Function()
        > {
  $$NotasTableTableManager(_$BaseDatos db, $NotasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> contenido = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
                Value<DateTime> actualizada = const Value.absent(),
                Value<String?> embedding = const Value.absent(),
              }) => NotasCompanion(
                id: id,
                titulo: titulo,
                contenido: contenido,
                creada: creada,
                actualizada: actualizada,
                embedding: embedding,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String titulo,
                required String contenido,
                required DateTime creada,
                required DateTime actualizada,
                Value<String?> embedding = const Value.absent(),
              }) => NotasCompanion.insert(
                id: id,
                titulo: titulo,
                contenido: contenido,
                creada: creada,
                actualizada: actualizada,
                embedding: embedding,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotasTable, Nota>(table),
                  BaseReferences<_$BaseDatos, $NotasTable, Nota>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $NotasTable,
      Nota,
      $$NotasTableFilterComposer,
      $$NotasTableOrderingComposer,
      $$NotasTableAnnotationComposer,
      $$NotasTableCreateCompanionBuilder,
      $$NotasTableUpdateCompanionBuilder,
      (Nota, BaseReferences<_$BaseDatos, $NotasTable, Nota>),
      Nota,
      PrefetchHooks Function()
    >;
typedef $$RecordatoriosTableCreateCompanionBuilder =
    RecordatoriosCompanion Function({
      Value<int> id,
      required String texto,
      required DateTime fecha,
      Value<bool> exacto,
      Value<bool> cancelado,
    });
typedef $$RecordatoriosTableUpdateCompanionBuilder =
    RecordatoriosCompanion Function({
      Value<int> id,
      Value<String> texto,
      Value<DateTime> fecha,
      Value<bool> exacto,
      Value<bool> cancelado,
    });

class $$RecordatoriosTableFilterComposer
    extends Composer<_$BaseDatos, $RecordatoriosTable> {
  $$RecordatoriosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get exacto => $composableBuilder(
    column: $table.exacto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cancelado => $composableBuilder(
    column: $table.cancelado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecordatoriosTableOrderingComposer
    extends Composer<_$BaseDatos, $RecordatoriosTable> {
  $$RecordatoriosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get exacto => $composableBuilder(
    column: $table.exacto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cancelado => $composableBuilder(
    column: $table.cancelado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordatoriosTableAnnotationComposer
    extends Composer<_$BaseDatos, $RecordatoriosTable> {
  $$RecordatoriosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get texto =>
      $composableBuilder(column: $table.texto, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<bool> get exacto =>
      $composableBuilder(column: $table.exacto, builder: (column) => column);

  GeneratedColumn<bool> get cancelado =>
      $composableBuilder(column: $table.cancelado, builder: (column) => column);
}

class $$RecordatoriosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RecordatoriosTable,
          Recordatorio,
          $$RecordatoriosTableFilterComposer,
          $$RecordatoriosTableOrderingComposer,
          $$RecordatoriosTableAnnotationComposer,
          $$RecordatoriosTableCreateCompanionBuilder,
          $$RecordatoriosTableUpdateCompanionBuilder,
          (
            Recordatorio,
            BaseReferences<_$BaseDatos, $RecordatoriosTable, Recordatorio>,
          ),
          Recordatorio,
          PrefetchHooks Function()
        > {
  $$RecordatoriosTableTableManager(_$BaseDatos db, $RecordatoriosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordatoriosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordatoriosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordatoriosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> texto = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<bool> exacto = const Value.absent(),
                Value<bool> cancelado = const Value.absent(),
              }) => RecordatoriosCompanion(
                id: id,
                texto: texto,
                fecha: fecha,
                exacto: exacto,
                cancelado: cancelado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String texto,
                required DateTime fecha,
                Value<bool> exacto = const Value.absent(),
                Value<bool> cancelado = const Value.absent(),
              }) => RecordatoriosCompanion.insert(
                id: id,
                texto: texto,
                fecha: fecha,
                exacto: exacto,
                cancelado: cancelado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordatoriosTable, Recordatorio>(table),
                  BaseReferences<
                    _$BaseDatos,
                    $RecordatoriosTable,
                    Recordatorio
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecordatoriosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RecordatoriosTable,
      Recordatorio,
      $$RecordatoriosTableFilterComposer,
      $$RecordatoriosTableOrderingComposer,
      $$RecordatoriosTableAnnotationComposer,
      $$RecordatoriosTableCreateCompanionBuilder,
      $$RecordatoriosTableUpdateCompanionBuilder,
      (
        Recordatorio,
        BaseReferences<_$BaseDatos, $RecordatoriosTable, Recordatorio>,
      ),
      Recordatorio,
      PrefetchHooks Function()
    >;
typedef $$GastosTableCreateCompanionBuilder = GastosCompanion Function({
  Value<int> id,
  required double monto,
  required String moneda,
  Value<double?> montoUsd,
  Value<double?> tasa,
  required String descripcion,
  required String categoria,
  required DateTime fecha,
});
typedef $$GastosTableUpdateCompanionBuilder = GastosCompanion Function({
  Value<int> id,
  Value<double> monto,
  Value<String> moneda,
  Value<double?> montoUsd,
  Value<double?> tasa,
  Value<String> descripcion,
  Value<String> categoria,
  Value<DateTime> fecha,
});

class $$GastosTableFilterComposer extends Composer<_$BaseDatos, $GastosTable> {
  $$GastosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moneda => $composableBuilder(
    column: $table.moneda,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get montoUsd => $composableBuilder(
    column: $table.montoUsd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tasa => $composableBuilder(
    column: $table.tasa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GastosTableOrderingComposer
    extends Composer<_$BaseDatos, $GastosTable> {
  $$GastosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moneda => $composableBuilder(
    column: $table.moneda,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get montoUsd => $composableBuilder(
    column: $table.montoUsd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tasa => $composableBuilder(
    column: $table.tasa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GastosTableAnnotationComposer
    extends Composer<_$BaseDatos, $GastosTable> {
  $$GastosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<String> get moneda =>
      $composableBuilder(column: $table.moneda, builder: (column) => column);

  GeneratedColumn<double> get montoUsd =>
      $composableBuilder(column: $table.montoUsd, builder: (column) => column);

  GeneratedColumn<double> get tasa =>
      $composableBuilder(column: $table.tasa, builder: (column) => column);

  GeneratedColumn<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);
}

class $$GastosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $GastosTable,
          Gasto,
          $$GastosTableFilterComposer,
          $$GastosTableOrderingComposer,
          $$GastosTableAnnotationComposer,
          $$GastosTableCreateCompanionBuilder,
          $$GastosTableUpdateCompanionBuilder,
          (Gasto, BaseReferences<_$BaseDatos, $GastosTable, Gasto>),
          Gasto,
          PrefetchHooks Function()
        > {
  $$GastosTableTableManager(_$BaseDatos db, $GastosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GastosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GastosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GastosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> monto = const Value.absent(),
                Value<String> moneda = const Value.absent(),
                Value<double?> montoUsd = const Value.absent(),
                Value<double?> tasa = const Value.absent(),
                Value<String> descripcion = const Value.absent(),
                Value<String> categoria = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
              }) => GastosCompanion(
                id: id,
                monto: monto,
                moneda: moneda,
                montoUsd: montoUsd,
                tasa: tasa,
                descripcion: descripcion,
                categoria: categoria,
                fecha: fecha,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double monto,
                required String moneda,
                Value<double?> montoUsd = const Value.absent(),
                Value<double?> tasa = const Value.absent(),
                required String descripcion,
                required String categoria,
                required DateTime fecha,
              }) => GastosCompanion.insert(
                id: id,
                monto: monto,
                moneda: moneda,
                montoUsd: montoUsd,
                tasa: tasa,
                descripcion: descripcion,
                categoria: categoria,
                fecha: fecha,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GastosTable, Gasto>(table),
                  BaseReferences<_$BaseDatos, $GastosTable, Gasto>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GastosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $GastosTable,
      Gasto,
      $$GastosTableFilterComposer,
      $$GastosTableOrderingComposer,
      $$GastosTableAnnotationComposer,
      $$GastosTableCreateCompanionBuilder,
      $$GastosTableUpdateCompanionBuilder,
      (Gasto, BaseReferences<_$BaseDatos, $GastosTable, Gasto>),
      Gasto,
      PrefetchHooks Function()
    >;
typedef $$MensajesTableCreateCompanionBuilder = MensajesCompanion Function({
  Value<int> id,
  required String rol,
  required String contenidoCifrado,
  required DateTime fecha,
});
typedef $$MensajesTableUpdateCompanionBuilder = MensajesCompanion Function({
  Value<int> id,
  Value<String> rol,
  Value<String> contenidoCifrado,
  Value<DateTime> fecha,
});

class $$MensajesTableFilterComposer
    extends Composer<_$BaseDatos, $MensajesTable> {
  $$MensajesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contenidoCifrado => $composableBuilder(
    column: $table.contenidoCifrado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MensajesTableOrderingComposer
    extends Composer<_$BaseDatos, $MensajesTable> {
  $$MensajesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contenidoCifrado => $composableBuilder(
    column: $table.contenidoCifrado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MensajesTableAnnotationComposer
    extends Composer<_$BaseDatos, $MensajesTable> {
  $$MensajesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rol =>
      $composableBuilder(column: $table.rol, builder: (column) => column);

  GeneratedColumn<String> get contenidoCifrado => $composableBuilder(
    column: $table.contenidoCifrado,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);
}

class $$MensajesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $MensajesTable,
          Mensaje,
          $$MensajesTableFilterComposer,
          $$MensajesTableOrderingComposer,
          $$MensajesTableAnnotationComposer,
          $$MensajesTableCreateCompanionBuilder,
          $$MensajesTableUpdateCompanionBuilder,
          (Mensaje, BaseReferences<_$BaseDatos, $MensajesTable, Mensaje>),
          Mensaje,
          PrefetchHooks Function()
        > {
  $$MensajesTableTableManager(_$BaseDatos db, $MensajesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MensajesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MensajesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MensajesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> rol = const Value.absent(),
                Value<String> contenidoCifrado = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
              }) => MensajesCompanion(
                id: id,
                rol: rol,
                contenidoCifrado: contenidoCifrado,
                fecha: fecha,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String rol,
                required String contenidoCifrado,
                required DateTime fecha,
              }) => MensajesCompanion.insert(
                id: id,
                rol: rol,
                contenidoCifrado: contenidoCifrado,
                fecha: fecha,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MensajesTable, Mensaje>(table),
                  BaseReferences<_$BaseDatos, $MensajesTable, Mensaje>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MensajesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $MensajesTable,
      Mensaje,
      $$MensajesTableFilterComposer,
      $$MensajesTableOrderingComposer,
      $$MensajesTableAnnotationComposer,
      $$MensajesTableCreateCompanionBuilder,
      $$MensajesTableUpdateCompanionBuilder,
      (Mensaje, BaseReferences<_$BaseDatos, $MensajesTable, Mensaje>),
      Mensaje,
      PrefetchHooks Function()
    >;
typedef $$TareasTableCreateCompanionBuilder = TareasCompanion Function({
  Value<int> id,
  required String titulo,
  Value<bool> hecha,
  required DateTime creada,
  Value<DateTime?> vence,
});
typedef $$TareasTableUpdateCompanionBuilder = TareasCompanion Function({
  Value<int> id,
  Value<String> titulo,
  Value<bool> hecha,
  Value<DateTime> creada,
  Value<DateTime?> vence,
});

class $$TareasTableFilterComposer extends Composer<_$BaseDatos, $TareasTable> {
  $$TareasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hecha => $composableBuilder(
    column: $table.hecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get vence => $composableBuilder(
    column: $table.vence,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TareasTableOrderingComposer
    extends Composer<_$BaseDatos, $TareasTable> {
  $$TareasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hecha => $composableBuilder(
    column: $table.hecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get vence => $composableBuilder(
    column: $table.vence,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TareasTableAnnotationComposer
    extends Composer<_$BaseDatos, $TareasTable> {
  $$TareasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<bool> get hecha =>
      $composableBuilder(column: $table.hecha, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);

  GeneratedColumn<DateTime> get vence =>
      $composableBuilder(column: $table.vence, builder: (column) => column);
}

class $$TareasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $TareasTable,
          Tarea,
          $$TareasTableFilterComposer,
          $$TareasTableOrderingComposer,
          $$TareasTableAnnotationComposer,
          $$TareasTableCreateCompanionBuilder,
          $$TareasTableUpdateCompanionBuilder,
          (Tarea, BaseReferences<_$BaseDatos, $TareasTable, Tarea>),
          Tarea,
          PrefetchHooks Function()
        > {
  $$TareasTableTableManager(_$BaseDatos db, $TareasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TareasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TareasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TareasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<bool> hecha = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
                Value<DateTime?> vence = const Value.absent(),
              }) => TareasCompanion(
                id: id,
                titulo: titulo,
                hecha: hecha,
                creada: creada,
                vence: vence,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String titulo,
                Value<bool> hecha = const Value.absent(),
                required DateTime creada,
                Value<DateTime?> vence = const Value.absent(),
              }) => TareasCompanion.insert(
                id: id,
                titulo: titulo,
                hecha: hecha,
                creada: creada,
                vence: vence,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TareasTable, Tarea>(table),
                  BaseReferences<_$BaseDatos, $TareasTable, Tarea>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TareasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $TareasTable,
      Tarea,
      $$TareasTableFilterComposer,
      $$TareasTableOrderingComposer,
      $$TareasTableAnnotationComposer,
      $$TareasTableCreateCompanionBuilder,
      $$TareasTableUpdateCompanionBuilder,
      (Tarea, BaseReferences<_$BaseDatos, $TareasTable, Tarea>),
      Tarea,
      PrefetchHooks Function()
    >;
typedef $$HabitosTableCreateCompanionBuilder = HabitosCompanion Function({
  Value<int> id,
  required String nombre,
  required DateTime creado,
});
typedef $$HabitosTableUpdateCompanionBuilder = HabitosCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<DateTime> creado,
});

class $$HabitosTableFilterComposer
    extends Composer<_$BaseDatos, $HabitosTable> {
  $$HabitosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HabitosTableOrderingComposer
    extends Composer<_$BaseDatos, $HabitosTable> {
  $$HabitosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitosTableAnnotationComposer
    extends Composer<_$BaseDatos, $HabitosTable> {
  $$HabitosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<DateTime> get creado =>
      $composableBuilder(column: $table.creado, builder: (column) => column);
}

class $$HabitosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $HabitosTable,
          Habito,
          $$HabitosTableFilterComposer,
          $$HabitosTableOrderingComposer,
          $$HabitosTableAnnotationComposer,
          $$HabitosTableCreateCompanionBuilder,
          $$HabitosTableUpdateCompanionBuilder,
          (Habito, BaseReferences<_$BaseDatos, $HabitosTable, Habito>),
          Habito,
          PrefetchHooks Function()
        > {
  $$HabitosTableTableManager(_$BaseDatos db, $HabitosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<DateTime> creado = const Value.absent(),
          }) => HabitosCompanion(id: id, nombre: nombre, creado: creado),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nombre,
            required DateTime creado,
          }) => HabitosCompanion.insert(id: id, nombre: nombre, creado: creado),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitosTable, Habito>(table),
                  BaseReferences<_$BaseDatos, $HabitosTable, Habito>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $HabitosTable,
      Habito,
      $$HabitosTableFilterComposer,
      $$HabitosTableOrderingComposer,
      $$HabitosTableAnnotationComposer,
      $$HabitosTableCreateCompanionBuilder,
      $$HabitosTableUpdateCompanionBuilder,
      (Habito, BaseReferences<_$BaseDatos, $HabitosTable, Habito>),
      Habito,
      PrefetchHooks Function()
    >;
typedef $$MarcasHabitoTableCreateCompanionBuilder =
    MarcasHabitoCompanion Function({
      Value<int> id,
      required int habito,
      required String dia,
    });
typedef $$MarcasHabitoTableUpdateCompanionBuilder =
    MarcasHabitoCompanion Function({
      Value<int> id,
      Value<int> habito,
      Value<String> dia,
    });

class $$MarcasHabitoTableFilterComposer
    extends Composer<_$BaseDatos, $MarcasHabitoTable> {
  $$MarcasHabitoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get habito => $composableBuilder(
    column: $table.habito,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MarcasHabitoTableOrderingComposer
    extends Composer<_$BaseDatos, $MarcasHabitoTable> {
  $$MarcasHabitoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get habito => $composableBuilder(
    column: $table.habito,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MarcasHabitoTableAnnotationComposer
    extends Composer<_$BaseDatos, $MarcasHabitoTable> {
  $$MarcasHabitoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get habito =>
      $composableBuilder(column: $table.habito, builder: (column) => column);

  GeneratedColumn<String> get dia =>
      $composableBuilder(column: $table.dia, builder: (column) => column);
}

class $$MarcasHabitoTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $MarcasHabitoTable,
          MarcasHabitoData,
          $$MarcasHabitoTableFilterComposer,
          $$MarcasHabitoTableOrderingComposer,
          $$MarcasHabitoTableAnnotationComposer,
          $$MarcasHabitoTableCreateCompanionBuilder,
          $$MarcasHabitoTableUpdateCompanionBuilder,
          (
            MarcasHabitoData,
            BaseReferences<_$BaseDatos, $MarcasHabitoTable, MarcasHabitoData>,
          ),
          MarcasHabitoData,
          PrefetchHooks Function()
        > {
  $$MarcasHabitoTableTableManager(_$BaseDatos db, $MarcasHabitoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarcasHabitoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarcasHabitoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarcasHabitoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> habito = const Value.absent(),
            Value<String> dia = const Value.absent(),
          }) => MarcasHabitoCompanion(id: id, habito: habito, dia: dia),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int habito,
            required String dia,
          }) => MarcasHabitoCompanion.insert(id: id, habito: habito, dia: dia),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MarcasHabitoTable, MarcasHabitoData>(table),
                  BaseReferences<
                    _$BaseDatos,
                    $MarcasHabitoTable,
                    MarcasHabitoData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MarcasHabitoTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $MarcasHabitoTable,
      MarcasHabitoData,
      $$MarcasHabitoTableFilterComposer,
      $$MarcasHabitoTableOrderingComposer,
      $$MarcasHabitoTableAnnotationComposer,
      $$MarcasHabitoTableCreateCompanionBuilder,
      $$MarcasHabitoTableUpdateCompanionBuilder,
      (
        MarcasHabitoData,
        BaseReferences<_$BaseDatos, $MarcasHabitoTable, MarcasHabitoData>,
      ),
      MarcasHabitoData,
      PrefetchHooks Function()
    >;
typedef $$ActasTableCreateCompanionBuilder = ActasCompanion Function({
  Value<int> id,
  required String titulo,
  required String transcripcion,
  required String acta,
  Value<String?> rutaAudio,
  required DateTime creada,
});
typedef $$ActasTableUpdateCompanionBuilder = ActasCompanion Function({
  Value<int> id,
  Value<String> titulo,
  Value<String> transcripcion,
  Value<String> acta,
  Value<String?> rutaAudio,
  Value<DateTime> creada,
});

class $$ActasTableFilterComposer extends Composer<_$BaseDatos, $ActasTable> {
  $$ActasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcripcion => $composableBuilder(
    column: $table.transcripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acta => $composableBuilder(
    column: $table.acta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rutaAudio => $composableBuilder(
    column: $table.rutaAudio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActasTableOrderingComposer extends Composer<_$BaseDatos, $ActasTable> {
  $$ActasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcripcion => $composableBuilder(
    column: $table.transcripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acta => $composableBuilder(
    column: $table.acta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rutaAudio => $composableBuilder(
    column: $table.rutaAudio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActasTableAnnotationComposer
    extends Composer<_$BaseDatos, $ActasTable> {
  $$ActasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get transcripcion => $composableBuilder(
    column: $table.transcripcion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get acta =>
      $composableBuilder(column: $table.acta, builder: (column) => column);

  GeneratedColumn<String> get rutaAudio =>
      $composableBuilder(column: $table.rutaAudio, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);
}

class $$ActasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ActasTable,
          Acta,
          $$ActasTableFilterComposer,
          $$ActasTableOrderingComposer,
          $$ActasTableAnnotationComposer,
          $$ActasTableCreateCompanionBuilder,
          $$ActasTableUpdateCompanionBuilder,
          (Acta, BaseReferences<_$BaseDatos, $ActasTable, Acta>),
          Acta,
          PrefetchHooks Function()
        > {
  $$ActasTableTableManager(_$BaseDatos db, $ActasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> transcripcion = const Value.absent(),
                Value<String> acta = const Value.absent(),
                Value<String?> rutaAudio = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
              }) => ActasCompanion(
                id: id,
                titulo: titulo,
                transcripcion: transcripcion,
                acta: acta,
                rutaAudio: rutaAudio,
                creada: creada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String titulo,
                required String transcripcion,
                required String acta,
                Value<String?> rutaAudio = const Value.absent(),
                required DateTime creada,
              }) => ActasCompanion.insert(
                id: id,
                titulo: titulo,
                transcripcion: transcripcion,
                acta: acta,
                rutaAudio: rutaAudio,
                creada: creada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActasTable, Acta>(table),
                  BaseReferences<_$BaseDatos, $ActasTable, Acta>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ActasTable,
      Acta,
      $$ActasTableFilterComposer,
      $$ActasTableOrderingComposer,
      $$ActasTableAnnotationComposer,
      $$ActasTableCreateCompanionBuilder,
      $$ActasTableUpdateCompanionBuilder,
      (Acta, BaseReferences<_$BaseDatos, $ActasTable, Acta>),
      Acta,
      PrefetchHooks Function()
    >;
typedef $$RutinasTableCreateCompanionBuilder = RutinasCompanion Function({
  Value<int> id,
  required String nombre,
  required String pasos,
  Value<int?> umbralBateria,
  Value<bool> activa,
  required DateTime creada,
});
typedef $$RutinasTableUpdateCompanionBuilder = RutinasCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String> pasos,
  Value<int?> umbralBateria,
  Value<bool> activa,
  Value<DateTime> creada,
});

class $$RutinasTableFilterComposer
    extends Composer<_$BaseDatos, $RutinasTable> {
  $$RutinasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pasos => $composableBuilder(
    column: $table.pasos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get umbralBateria => $composableBuilder(
    column: $table.umbralBateria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RutinasTableOrderingComposer
    extends Composer<_$BaseDatos, $RutinasTable> {
  $$RutinasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pasos => $composableBuilder(
    column: $table.pasos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get umbralBateria => $composableBuilder(
    column: $table.umbralBateria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RutinasTableAnnotationComposer
    extends Composer<_$BaseDatos, $RutinasTable> {
  $$RutinasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get pasos =>
      $composableBuilder(column: $table.pasos, builder: (column) => column);

  GeneratedColumn<int> get umbralBateria => $composableBuilder(
    column: $table.umbralBateria,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);
}

class $$RutinasTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $RutinasTable,
          Rutina,
          $$RutinasTableFilterComposer,
          $$RutinasTableOrderingComposer,
          $$RutinasTableAnnotationComposer,
          $$RutinasTableCreateCompanionBuilder,
          $$RutinasTableUpdateCompanionBuilder,
          (Rutina, BaseReferences<_$BaseDatos, $RutinasTable, Rutina>),
          Rutina,
          PrefetchHooks Function()
        > {
  $$RutinasTableTableManager(_$BaseDatos db, $RutinasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RutinasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RutinasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RutinasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> pasos = const Value.absent(),
                Value<int?> umbralBateria = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
              }) => RutinasCompanion(
                id: id,
                nombre: nombre,
                pasos: pasos,
                umbralBateria: umbralBateria,
                activa: activa,
                creada: creada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String pasos,
                Value<int?> umbralBateria = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                required DateTime creada,
              }) => RutinasCompanion.insert(
                id: id,
                nombre: nombre,
                pasos: pasos,
                umbralBateria: umbralBateria,
                activa: activa,
                creada: creada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RutinasTable, Rutina>(table),
                  BaseReferences<_$BaseDatos, $RutinasTable, Rutina>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RutinasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $RutinasTable,
      Rutina,
      $$RutinasTableFilterComposer,
      $$RutinasTableOrderingComposer,
      $$RutinasTableAnnotationComposer,
      $$RutinasTableCreateCompanionBuilder,
      $$RutinasTableUpdateCompanionBuilder,
      (Rutina, BaseReferences<_$BaseDatos, $RutinasTable, Rutina>),
      Rutina,
      PrefetchHooks Function()
    >;
typedef $$LugaresTableCreateCompanionBuilder = LugaresCompanion Function({
  Value<int> id,
  required String nombre,
  required double latitud,
  required double longitud,
  Value<double?> precisionMetros,
  required DateTime creada,
});
typedef $$LugaresTableUpdateCompanionBuilder = LugaresCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<double> latitud,
  Value<double> longitud,
  Value<double?> precisionMetros,
  Value<DateTime> creada,
});

class $$LugaresTableFilterComposer
    extends Composer<_$BaseDatos, $LugaresTable> {
  $$LugaresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precisionMetros => $composableBuilder(
    column: $table.precisionMetros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LugaresTableOrderingComposer
    extends Composer<_$BaseDatos, $LugaresTable> {
  $$LugaresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precisionMetros => $composableBuilder(
    column: $table.precisionMetros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LugaresTableAnnotationComposer
    extends Composer<_$BaseDatos, $LugaresTable> {
  $$LugaresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<double> get precisionMetros => $composableBuilder(
    column: $table.precisionMetros,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);
}

class $$LugaresTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $LugaresTable,
          Lugar,
          $$LugaresTableFilterComposer,
          $$LugaresTableOrderingComposer,
          $$LugaresTableAnnotationComposer,
          $$LugaresTableCreateCompanionBuilder,
          $$LugaresTableUpdateCompanionBuilder,
          (Lugar, BaseReferences<_$BaseDatos, $LugaresTable, Lugar>),
          Lugar,
          PrefetchHooks Function()
        > {
  $$LugaresTableTableManager(_$BaseDatos db, $LugaresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LugaresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LugaresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LugaresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<double> latitud = const Value.absent(),
                Value<double> longitud = const Value.absent(),
                Value<double?> precisionMetros = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
              }) => LugaresCompanion(
                id: id,
                nombre: nombre,
                latitud: latitud,
                longitud: longitud,
                precisionMetros: precisionMetros,
                creada: creada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required double latitud,
                required double longitud,
                Value<double?> precisionMetros = const Value.absent(),
                required DateTime creada,
              }) => LugaresCompanion.insert(
                id: id,
                nombre: nombre,
                latitud: latitud,
                longitud: longitud,
                precisionMetros: precisionMetros,
                creada: creada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LugaresTable, Lugar>(table),
                  BaseReferences<_$BaseDatos, $LugaresTable, Lugar>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LugaresTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $LugaresTable,
      Lugar,
      $$LugaresTableFilterComposer,
      $$LugaresTableOrderingComposer,
      $$LugaresTableAnnotationComposer,
      $$LugaresTableCreateCompanionBuilder,
      $$LugaresTableUpdateCompanionBuilder,
      (Lugar, BaseReferences<_$BaseDatos, $LugaresTable, Lugar>),
      Lugar,
      PrefetchHooks Function()
    >;
typedef $$ClientesTableCreateCompanionBuilder = ClientesCompanion Function({
  Value<int> id,
  required String nombre,
  Value<String?> contacto,
  Value<String?> nota,
  required DateTime creada,
});
typedef $$ClientesTableUpdateCompanionBuilder = ClientesCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String?> contacto,
  Value<String?> nota,
  Value<DateTime> creada,
});

class $$ClientesTableFilterComposer
    extends Composer<_$BaseDatos, $ClientesTable> {
  $$ClientesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contacto => $composableBuilder(
    column: $table.contacto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClientesTableOrderingComposer
    extends Composer<_$BaseDatos, $ClientesTable> {
  $$ClientesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contacto => $composableBuilder(
    column: $table.contacto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientesTableAnnotationComposer
    extends Composer<_$BaseDatos, $ClientesTable> {
  $$ClientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get contacto =>
      $composableBuilder(column: $table.contacto, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);
}

class $$ClientesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $ClientesTable,
          Cliente,
          $$ClientesTableFilterComposer,
          $$ClientesTableOrderingComposer,
          $$ClientesTableAnnotationComposer,
          $$ClientesTableCreateCompanionBuilder,
          $$ClientesTableUpdateCompanionBuilder,
          (Cliente, BaseReferences<_$BaseDatos, $ClientesTable, Cliente>),
          Cliente,
          PrefetchHooks Function()
        > {
  $$ClientesTableTableManager(_$BaseDatos db, $ClientesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String?> contacto = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
              }) => ClientesCompanion(
                id: id,
                nombre: nombre,
                contacto: contacto,
                nota: nota,
                creada: creada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<String?> contacto = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                required DateTime creada,
              }) => ClientesCompanion.insert(
                id: id,
                nombre: nombre,
                contacto: contacto,
                nota: nota,
                creada: creada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClientesTable, Cliente>(table),
                  BaseReferences<_$BaseDatos, $ClientesTable, Cliente>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClientesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $ClientesTable,
      Cliente,
      $$ClientesTableFilterComposer,
      $$ClientesTableOrderingComposer,
      $$ClientesTableAnnotationComposer,
      $$ClientesTableCreateCompanionBuilder,
      $$ClientesTableUpdateCompanionBuilder,
      (Cliente, BaseReferences<_$BaseDatos, $ClientesTable, Cliente>),
      Cliente,
      PrefetchHooks Function()
    >;
typedef $$TrabajosTableCreateCompanionBuilder = TrabajosCompanion Function({
  Value<int> id,
  required int clienteId,
  required String titulo,
  Value<String> estado,
  Value<double?> monto,
  Value<String> moneda,
  required DateTime creada,
});
typedef $$TrabajosTableUpdateCompanionBuilder = TrabajosCompanion Function({
  Value<int> id,
  Value<int> clienteId,
  Value<String> titulo,
  Value<String> estado,
  Value<double?> monto,
  Value<String> moneda,
  Value<DateTime> creada,
});

class $$TrabajosTableFilterComposer
    extends Composer<_$BaseDatos, $TrabajosTable> {
  $$TrabajosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moneda => $composableBuilder(
    column: $table.moneda,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrabajosTableOrderingComposer
    extends Composer<_$BaseDatos, $TrabajosTable> {
  $$TrabajosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moneda => $composableBuilder(
    column: $table.moneda,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrabajosTableAnnotationComposer
    extends Composer<_$BaseDatos, $TrabajosTable> {
  $$TrabajosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<double> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<String> get moneda =>
      $composableBuilder(column: $table.moneda, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);
}

class $$TrabajosTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $TrabajosTable,
          Trabajo,
          $$TrabajosTableFilterComposer,
          $$TrabajosTableOrderingComposer,
          $$TrabajosTableAnnotationComposer,
          $$TrabajosTableCreateCompanionBuilder,
          $$TrabajosTableUpdateCompanionBuilder,
          (Trabajo, BaseReferences<_$BaseDatos, $TrabajosTable, Trabajo>),
          Trabajo,
          PrefetchHooks Function()
        > {
  $$TrabajosTableTableManager(_$BaseDatos db, $TrabajosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrabajosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrabajosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrabajosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> clienteId = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<double?> monto = const Value.absent(),
                Value<String> moneda = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
              }) => TrabajosCompanion(
                id: id,
                clienteId: clienteId,
                titulo: titulo,
                estado: estado,
                monto: monto,
                moneda: moneda,
                creada: creada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int clienteId,
                required String titulo,
                Value<String> estado = const Value.absent(),
                Value<double?> monto = const Value.absent(),
                Value<String> moneda = const Value.absent(),
                required DateTime creada,
              }) => TrabajosCompanion.insert(
                id: id,
                clienteId: clienteId,
                titulo: titulo,
                estado: estado,
                monto: monto,
                moneda: moneda,
                creada: creada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrabajosTable, Trabajo>(table),
                  BaseReferences<_$BaseDatos, $TrabajosTable, Trabajo>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrabajosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $TrabajosTable,
      Trabajo,
      $$TrabajosTableFilterComposer,
      $$TrabajosTableOrderingComposer,
      $$TrabajosTableAnnotationComposer,
      $$TrabajosTableCreateCompanionBuilder,
      $$TrabajosTableUpdateCompanionBuilder,
      (Trabajo, BaseReferences<_$BaseDatos, $TrabajosTable, Trabajo>),
      Trabajo,
      PrefetchHooks Function()
    >;
typedef $$SesionesTrabajoTableCreateCompanionBuilder =
    SesionesTrabajoCompanion Function({
      Value<int> id,
      required int trabajoId,
      required DateTime inicio,
      Value<DateTime?> fin,
    });
typedef $$SesionesTrabajoTableUpdateCompanionBuilder =
    SesionesTrabajoCompanion Function({
      Value<int> id,
      Value<int> trabajoId,
      Value<DateTime> inicio,
      Value<DateTime?> fin,
    });

class $$SesionesTrabajoTableFilterComposer
    extends Composer<_$BaseDatos, $SesionesTrabajoTable> {
  $$SesionesTrabajoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trabajoId => $composableBuilder(
    column: $table.trabajoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get inicio => $composableBuilder(
    column: $table.inicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fin => $composableBuilder(
    column: $table.fin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SesionesTrabajoTableOrderingComposer
    extends Composer<_$BaseDatos, $SesionesTrabajoTable> {
  $$SesionesTrabajoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trabajoId => $composableBuilder(
    column: $table.trabajoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get inicio => $composableBuilder(
    column: $table.inicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fin => $composableBuilder(
    column: $table.fin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SesionesTrabajoTableAnnotationComposer
    extends Composer<_$BaseDatos, $SesionesTrabajoTable> {
  $$SesionesTrabajoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get trabajoId =>
      $composableBuilder(column: $table.trabajoId, builder: (column) => column);

  GeneratedColumn<DateTime> get inicio =>
      $composableBuilder(column: $table.inicio, builder: (column) => column);

  GeneratedColumn<DateTime> get fin =>
      $composableBuilder(column: $table.fin, builder: (column) => column);
}

class $$SesionesTrabajoTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $SesionesTrabajoTable,
          SesionTrabajo,
          $$SesionesTrabajoTableFilterComposer,
          $$SesionesTrabajoTableOrderingComposer,
          $$SesionesTrabajoTableAnnotationComposer,
          $$SesionesTrabajoTableCreateCompanionBuilder,
          $$SesionesTrabajoTableUpdateCompanionBuilder,
          (
            SesionTrabajo,
            BaseReferences<_$BaseDatos, $SesionesTrabajoTable, SesionTrabajo>,
          ),
          SesionTrabajo,
          PrefetchHooks Function()
        > {
  $$SesionesTrabajoTableTableManager(
    _$BaseDatos db,
    $SesionesTrabajoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SesionesTrabajoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SesionesTrabajoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SesionesTrabajoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> trabajoId = const Value.absent(),
                Value<DateTime> inicio = const Value.absent(),
                Value<DateTime?> fin = const Value.absent(),
              }) => SesionesTrabajoCompanion(
                id: id,
                trabajoId: trabajoId,
                inicio: inicio,
                fin: fin,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int trabajoId,
                required DateTime inicio,
                Value<DateTime?> fin = const Value.absent(),
              }) => SesionesTrabajoCompanion.insert(
                id: id,
                trabajoId: trabajoId,
                inicio: inicio,
                fin: fin,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SesionesTrabajoTable, SesionTrabajo>(table),
                  BaseReferences<
                    _$BaseDatos,
                    $SesionesTrabajoTable,
                    SesionTrabajo
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SesionesTrabajoTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $SesionesTrabajoTable,
      SesionTrabajo,
      $$SesionesTrabajoTableFilterComposer,
      $$SesionesTrabajoTableOrderingComposer,
      $$SesionesTrabajoTableAnnotationComposer,
      $$SesionesTrabajoTableCreateCompanionBuilder,
      $$SesionesTrabajoTableUpdateCompanionBuilder,
      (
        SesionTrabajo,
        BaseReferences<_$BaseDatos, $SesionesTrabajoTable, SesionTrabajo>,
      ),
      SesionTrabajo,
      PrefetchHooks Function()
    >;
typedef $$BorradoresTextoTableCreateCompanionBuilder =
    BorradoresTextoCompanion Function({
      Value<int> id,
      required String titulo,
      required String cuerpo,
      required DateTime creada,
      required DateTime actualizada,
    });
typedef $$BorradoresTextoTableUpdateCompanionBuilder =
    BorradoresTextoCompanion Function({
      Value<int> id,
      Value<String> titulo,
      Value<String> cuerpo,
      Value<DateTime> creada,
      Value<DateTime> actualizada,
    });

class $$BorradoresTextoTableFilterComposer
    extends Composer<_$BaseDatos, $BorradoresTextoTable> {
  $$BorradoresTextoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cuerpo => $composableBuilder(
    column: $table.cuerpo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizada => $composableBuilder(
    column: $table.actualizada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BorradoresTextoTableOrderingComposer
    extends Composer<_$BaseDatos, $BorradoresTextoTable> {
  $$BorradoresTextoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cuerpo => $composableBuilder(
    column: $table.cuerpo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizada => $composableBuilder(
    column: $table.actualizada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BorradoresTextoTableAnnotationComposer
    extends Composer<_$BaseDatos, $BorradoresTextoTable> {
  $$BorradoresTextoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get cuerpo =>
      $composableBuilder(column: $table.cuerpo, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizada => $composableBuilder(
    column: $table.actualizada,
    builder: (column) => column,
  );
}

class $$BorradoresTextoTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $BorradoresTextoTable,
          BorradorTexto,
          $$BorradoresTextoTableFilterComposer,
          $$BorradoresTextoTableOrderingComposer,
          $$BorradoresTextoTableAnnotationComposer,
          $$BorradoresTextoTableCreateCompanionBuilder,
          $$BorradoresTextoTableUpdateCompanionBuilder,
          (
            BorradorTexto,
            BaseReferences<_$BaseDatos, $BorradoresTextoTable, BorradorTexto>,
          ),
          BorradorTexto,
          PrefetchHooks Function()
        > {
  $$BorradoresTextoTableTableManager(
    _$BaseDatos db,
    $BorradoresTextoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BorradoresTextoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BorradoresTextoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BorradoresTextoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> cuerpo = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
                Value<DateTime> actualizada = const Value.absent(),
              }) => BorradoresTextoCompanion(
                id: id,
                titulo: titulo,
                cuerpo: cuerpo,
                creada: creada,
                actualizada: actualizada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String titulo,
                required String cuerpo,
                required DateTime creada,
                required DateTime actualizada,
              }) => BorradoresTextoCompanion.insert(
                id: id,
                titulo: titulo,
                cuerpo: cuerpo,
                creada: creada,
                actualizada: actualizada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BorradoresTextoTable, BorradorTexto>(table),
                  BaseReferences<
                    _$BaseDatos,
                    $BorradoresTextoTable,
                    BorradorTexto
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BorradoresTextoTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $BorradoresTextoTable,
      BorradorTexto,
      $$BorradoresTextoTableFilterComposer,
      $$BorradoresTextoTableOrderingComposer,
      $$BorradoresTextoTableAnnotationComposer,
      $$BorradoresTextoTableCreateCompanionBuilder,
      $$BorradoresTextoTableUpdateCompanionBuilder,
      (
        BorradorTexto,
        BaseReferences<_$BaseDatos, $BorradoresTextoTable, BorradorTexto>,
      ),
      BorradorTexto,
      PrefetchHooks Function()
    >;
typedef $$TarjetasEstudioTableCreateCompanionBuilder =
    TarjetasEstudioCompanion Function({
      Value<int> id,
      required String frente,
      required String reverso,
      Value<double> facilidad,
      Value<int> intervaloDias,
      Value<int> repeticiones,
      required DateTime proxima,
      Value<bool> enCurso,
      required DateTime creada,
    });
typedef $$TarjetasEstudioTableUpdateCompanionBuilder =
    TarjetasEstudioCompanion Function({
      Value<int> id,
      Value<String> frente,
      Value<String> reverso,
      Value<double> facilidad,
      Value<int> intervaloDias,
      Value<int> repeticiones,
      Value<DateTime> proxima,
      Value<bool> enCurso,
      Value<DateTime> creada,
    });

class $$TarjetasEstudioTableFilterComposer
    extends Composer<_$BaseDatos, $TarjetasEstudioTable> {
  $$TarjetasEstudioTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frente => $composableBuilder(
    column: $table.frente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reverso => $composableBuilder(
    column: $table.reverso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get facilidad => $composableBuilder(
    column: $table.facilidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervaloDias => $composableBuilder(
    column: $table.intervaloDias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeticiones => $composableBuilder(
    column: $table.repeticiones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get proxima => $composableBuilder(
    column: $table.proxima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enCurso => $composableBuilder(
    column: $table.enCurso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TarjetasEstudioTableOrderingComposer
    extends Composer<_$BaseDatos, $TarjetasEstudioTable> {
  $$TarjetasEstudioTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frente => $composableBuilder(
    column: $table.frente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reverso => $composableBuilder(
    column: $table.reverso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get facilidad => $composableBuilder(
    column: $table.facilidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervaloDias => $composableBuilder(
    column: $table.intervaloDias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeticiones => $composableBuilder(
    column: $table.repeticiones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get proxima => $composableBuilder(
    column: $table.proxima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enCurso => $composableBuilder(
    column: $table.enCurso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TarjetasEstudioTableAnnotationComposer
    extends Composer<_$BaseDatos, $TarjetasEstudioTable> {
  $$TarjetasEstudioTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get frente =>
      $composableBuilder(column: $table.frente, builder: (column) => column);

  GeneratedColumn<String> get reverso =>
      $composableBuilder(column: $table.reverso, builder: (column) => column);

  GeneratedColumn<double> get facilidad =>
      $composableBuilder(column: $table.facilidad, builder: (column) => column);

  GeneratedColumn<int> get intervaloDias => $composableBuilder(
    column: $table.intervaloDias,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeticiones => $composableBuilder(
    column: $table.repeticiones,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get proxima =>
      $composableBuilder(column: $table.proxima, builder: (column) => column);

  GeneratedColumn<bool> get enCurso =>
      $composableBuilder(column: $table.enCurso, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);
}

class $$TarjetasEstudioTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $TarjetasEstudioTable,
          TarjetaEstudio,
          $$TarjetasEstudioTableFilterComposer,
          $$TarjetasEstudioTableOrderingComposer,
          $$TarjetasEstudioTableAnnotationComposer,
          $$TarjetasEstudioTableCreateCompanionBuilder,
          $$TarjetasEstudioTableUpdateCompanionBuilder,
          (
            TarjetaEstudio,
            BaseReferences<_$BaseDatos, $TarjetasEstudioTable, TarjetaEstudio>,
          ),
          TarjetaEstudio,
          PrefetchHooks Function()
        > {
  $$TarjetasEstudioTableTableManager(
    _$BaseDatos db,
    $TarjetasEstudioTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TarjetasEstudioTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TarjetasEstudioTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TarjetasEstudioTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> frente = const Value.absent(),
                Value<String> reverso = const Value.absent(),
                Value<double> facilidad = const Value.absent(),
                Value<int> intervaloDias = const Value.absent(),
                Value<int> repeticiones = const Value.absent(),
                Value<DateTime> proxima = const Value.absent(),
                Value<bool> enCurso = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
              }) => TarjetasEstudioCompanion(
                id: id,
                frente: frente,
                reverso: reverso,
                facilidad: facilidad,
                intervaloDias: intervaloDias,
                repeticiones: repeticiones,
                proxima: proxima,
                enCurso: enCurso,
                creada: creada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String frente,
                required String reverso,
                Value<double> facilidad = const Value.absent(),
                Value<int> intervaloDias = const Value.absent(),
                Value<int> repeticiones = const Value.absent(),
                required DateTime proxima,
                Value<bool> enCurso = const Value.absent(),
                required DateTime creada,
              }) => TarjetasEstudioCompanion.insert(
                id: id,
                frente: frente,
                reverso: reverso,
                facilidad: facilidad,
                intervaloDias: intervaloDias,
                repeticiones: repeticiones,
                proxima: proxima,
                enCurso: enCurso,
                creada: creada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TarjetasEstudioTable, TarjetaEstudio>(table),
                  BaseReferences<
                    _$BaseDatos,
                    $TarjetasEstudioTable,
                    TarjetaEstudio
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TarjetasEstudioTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $TarjetasEstudioTable,
      TarjetaEstudio,
      $$TarjetasEstudioTableFilterComposer,
      $$TarjetasEstudioTableOrderingComposer,
      $$TarjetasEstudioTableAnnotationComposer,
      $$TarjetasEstudioTableCreateCompanionBuilder,
      $$TarjetasEstudioTableUpdateCompanionBuilder,
      (
        TarjetaEstudio,
        BaseReferences<_$BaseDatos, $TarjetasEstudioTable, TarjetaEstudio>,
      ),
      TarjetaEstudio,
      PrefetchHooks Function()
    >;
typedef $$EnlacesTableCreateCompanionBuilder = EnlacesCompanion Function({
  Value<int> id,
  required String nombre,
  required String url,
  required DateTime creada,
});
typedef $$EnlacesTableUpdateCompanionBuilder = EnlacesCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String> url,
  Value<DateTime> creada,
});

class $$EnlacesTableFilterComposer
    extends Composer<_$BaseDatos, $EnlacesTable> {
  $$EnlacesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EnlacesTableOrderingComposer
    extends Composer<_$BaseDatos, $EnlacesTable> {
  $$EnlacesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creada => $composableBuilder(
    column: $table.creada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EnlacesTableAnnotationComposer
    extends Composer<_$BaseDatos, $EnlacesTable> {
  $$EnlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<DateTime> get creada =>
      $composableBuilder(column: $table.creada, builder: (column) => column);
}

class $$EnlacesTableTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          $EnlacesTable,
          EnlaceGuardado,
          $$EnlacesTableFilterComposer,
          $$EnlacesTableOrderingComposer,
          $$EnlacesTableAnnotationComposer,
          $$EnlacesTableCreateCompanionBuilder,
          $$EnlacesTableUpdateCompanionBuilder,
          (
            EnlaceGuardado,
            BaseReferences<_$BaseDatos, $EnlacesTable, EnlaceGuardado>,
          ),
          EnlaceGuardado,
          PrefetchHooks Function()
        > {
  $$EnlacesTableTableManager(_$BaseDatos db, $EnlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EnlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EnlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<DateTime> creada = const Value.absent(),
              }) => EnlacesCompanion(
                id: id,
                nombre: nombre,
                url: url,
                creada: creada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String url,
                required DateTime creada,
              }) => EnlacesCompanion.insert(
                id: id,
                nombre: nombre,
                url: url,
                creada: creada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EnlacesTable, EnlaceGuardado>(table),
                  BaseReferences<_$BaseDatos, $EnlacesTable, EnlaceGuardado>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EnlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      $EnlacesTable,
      EnlaceGuardado,
      $$EnlacesTableFilterComposer,
      $$EnlacesTableOrderingComposer,
      $$EnlacesTableAnnotationComposer,
      $$EnlacesTableCreateCompanionBuilder,
      $$EnlacesTableUpdateCompanionBuilder,
      (
        EnlaceGuardado,
        BaseReferences<_$BaseDatos, $EnlacesTable, EnlaceGuardado>,
      ),
      EnlaceGuardado,
      PrefetchHooks Function()
    >;

class $BaseDatosManager {
  final _$BaseDatos _db;
  $BaseDatosManager(this._db);
  $$NotasTableTableManager get notas =>
      $$NotasTableTableManager(_db, _db.notas);
  $$RecordatoriosTableTableManager get recordatorios =>
      $$RecordatoriosTableTableManager(_db, _db.recordatorios);
  $$GastosTableTableManager get gastos =>
      $$GastosTableTableManager(_db, _db.gastos);
  $$MensajesTableTableManager get mensajes =>
      $$MensajesTableTableManager(_db, _db.mensajes);
  $$TareasTableTableManager get tareas =>
      $$TareasTableTableManager(_db, _db.tareas);
  $$HabitosTableTableManager get habitos =>
      $$HabitosTableTableManager(_db, _db.habitos);
  $$MarcasHabitoTableTableManager get marcasHabito =>
      $$MarcasHabitoTableTableManager(_db, _db.marcasHabito);
  $$ActasTableTableManager get actas =>
      $$ActasTableTableManager(_db, _db.actas);
  $$RutinasTableTableManager get rutinas =>
      $$RutinasTableTableManager(_db, _db.rutinas);
  $$LugaresTableTableManager get lugares =>
      $$LugaresTableTableManager(_db, _db.lugares);
  $$ClientesTableTableManager get clientes =>
      $$ClientesTableTableManager(_db, _db.clientes);
  $$TrabajosTableTableManager get trabajos =>
      $$TrabajosTableTableManager(_db, _db.trabajos);
  $$SesionesTrabajoTableTableManager get sesionesTrabajo =>
      $$SesionesTrabajoTableTableManager(_db, _db.sesionesTrabajo);
  $$BorradoresTextoTableTableManager get borradoresTexto =>
      $$BorradoresTextoTableTableManager(_db, _db.borradoresTexto);
  $$TarjetasEstudioTableTableManager get tarjetasEstudio =>
      $$TarjetasEstudioTableTableManager(_db, _db.tarjetasEstudio);
  $$EnlacesTableTableManager get enlaces =>
      $$EnlacesTableTableManager(_db, _db.enlaces);
}
