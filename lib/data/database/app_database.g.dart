// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CorridasTable extends Corridas with TableInfo<$CorridasTable, Corrida> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CorridasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rutaMeta = const VerificationMeta('ruta');
  @override
  late final GeneratedColumn<String> ruta = GeneratedColumn<String>(
    'ruta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horaRegistradaMeta = const VerificationMeta(
    'horaRegistrada',
  );
  @override
  late final GeneratedColumn<String> horaRegistrada = GeneratedColumn<String>(
    'hora_registrada',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horaBotonMeta = const VerificationMeta(
    'horaBoton',
  );
  @override
  late final GeneratedColumn<String> horaBoton = GeneratedColumn<String>(
    'hora_boton',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diaSemanaMeta = const VerificationMeta(
    'diaSemana',
  );
  @override
  late final GeneratedColumn<int> diaSemana = GeneratedColumn<int>(
    'dia_semana',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fuenteMeta = const VerificationMeta('fuente');
  @override
  late final GeneratedColumn<String> fuente = GeneratedColumn<String>(
    'fuente',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<String> creadoEn = GeneratedColumn<String>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editadoEnMeta = const VerificationMeta(
    'editadoEn',
  );
  @override
  late final GeneratedColumn<String> editadoEn = GeneratedColumn<String>(
    'editado_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ruta,
    fecha,
    horaRegistrada,
    horaBoton,
    diaSemana,
    fuente,
    creadoEn,
    editadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'corridas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Corrida> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ruta')) {
      context.handle(
        _rutaMeta,
        ruta.isAcceptableOrUnknown(data['ruta']!, _rutaMeta),
      );
    } else if (isInserting) {
      context.missing(_rutaMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('hora_registrada')) {
      context.handle(
        _horaRegistradaMeta,
        horaRegistrada.isAcceptableOrUnknown(
          data['hora_registrada']!,
          _horaRegistradaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_horaRegistradaMeta);
    }
    if (data.containsKey('hora_boton')) {
      context.handle(
        _horaBotonMeta,
        horaBoton.isAcceptableOrUnknown(data['hora_boton']!, _horaBotonMeta),
      );
    }
    if (data.containsKey('dia_semana')) {
      context.handle(
        _diaSemanaMeta,
        diaSemana.isAcceptableOrUnknown(data['dia_semana']!, _diaSemanaMeta),
      );
    } else if (isInserting) {
      context.missing(_diaSemanaMeta);
    }
    if (data.containsKey('fuente')) {
      context.handle(
        _fuenteMeta,
        fuente.isAcceptableOrUnknown(data['fuente']!, _fuenteMeta),
      );
    } else if (isInserting) {
      context.missing(_fuenteMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('editado_en')) {
      context.handle(
        _editadoEnMeta,
        editadoEn.isAcceptableOrUnknown(data['editado_en']!, _editadoEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Corrida map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Corrida(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ruta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      horaRegistrada: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hora_registrada'],
      )!,
      horaBoton: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hora_boton'],
      ),
      diaSemana: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_semana'],
      )!,
      fuente: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuente'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_en'],
      )!,
      editadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}editado_en'],
      ),
    );
  }

  @override
  $CorridasTable createAlias(String alias) {
    return $CorridasTable(attachedDatabase, alias);
  }
}

class Corrida extends DataClass implements Insertable<Corrida> {
  final String id;
  final String ruta;
  final String fecha;
  final String horaRegistrada;
  final String? horaBoton;
  final int diaSemana;
  final String fuente;
  final String creadoEn;
  final String? editadoEn;
  const Corrida({
    required this.id,
    required this.ruta,
    required this.fecha,
    required this.horaRegistrada,
    this.horaBoton,
    required this.diaSemana,
    required this.fuente,
    required this.creadoEn,
    this.editadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ruta'] = Variable<String>(ruta);
    map['fecha'] = Variable<String>(fecha);
    map['hora_registrada'] = Variable<String>(horaRegistrada);
    if (!nullToAbsent || horaBoton != null) {
      map['hora_boton'] = Variable<String>(horaBoton);
    }
    map['dia_semana'] = Variable<int>(diaSemana);
    map['fuente'] = Variable<String>(fuente);
    map['creado_en'] = Variable<String>(creadoEn);
    if (!nullToAbsent || editadoEn != null) {
      map['editado_en'] = Variable<String>(editadoEn);
    }
    return map;
  }

  CorridasCompanion toCompanion(bool nullToAbsent) {
    return CorridasCompanion(
      id: Value(id),
      ruta: Value(ruta),
      fecha: Value(fecha),
      horaRegistrada: Value(horaRegistrada),
      horaBoton: horaBoton == null && nullToAbsent
          ? const Value.absent()
          : Value(horaBoton),
      diaSemana: Value(diaSemana),
      fuente: Value(fuente),
      creadoEn: Value(creadoEn),
      editadoEn: editadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(editadoEn),
    );
  }

  factory Corrida.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Corrida(
      id: serializer.fromJson<String>(json['id']),
      ruta: serializer.fromJson<String>(json['ruta']),
      fecha: serializer.fromJson<String>(json['fecha']),
      horaRegistrada: serializer.fromJson<String>(json['horaRegistrada']),
      horaBoton: serializer.fromJson<String?>(json['horaBoton']),
      diaSemana: serializer.fromJson<int>(json['diaSemana']),
      fuente: serializer.fromJson<String>(json['fuente']),
      creadoEn: serializer.fromJson<String>(json['creadoEn']),
      editadoEn: serializer.fromJson<String?>(json['editadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ruta': serializer.toJson<String>(ruta),
      'fecha': serializer.toJson<String>(fecha),
      'horaRegistrada': serializer.toJson<String>(horaRegistrada),
      'horaBoton': serializer.toJson<String?>(horaBoton),
      'diaSemana': serializer.toJson<int>(diaSemana),
      'fuente': serializer.toJson<String>(fuente),
      'creadoEn': serializer.toJson<String>(creadoEn),
      'editadoEn': serializer.toJson<String?>(editadoEn),
    };
  }

  Corrida copyWith({
    String? id,
    String? ruta,
    String? fecha,
    String? horaRegistrada,
    Value<String?> horaBoton = const Value.absent(),
    int? diaSemana,
    String? fuente,
    String? creadoEn,
    Value<String?> editadoEn = const Value.absent(),
  }) => Corrida(
    id: id ?? this.id,
    ruta: ruta ?? this.ruta,
    fecha: fecha ?? this.fecha,
    horaRegistrada: horaRegistrada ?? this.horaRegistrada,
    horaBoton: horaBoton.present ? horaBoton.value : this.horaBoton,
    diaSemana: diaSemana ?? this.diaSemana,
    fuente: fuente ?? this.fuente,
    creadoEn: creadoEn ?? this.creadoEn,
    editadoEn: editadoEn.present ? editadoEn.value : this.editadoEn,
  );
  Corrida copyWithCompanion(CorridasCompanion data) {
    return Corrida(
      id: data.id.present ? data.id.value : this.id,
      ruta: data.ruta.present ? data.ruta.value : this.ruta,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      horaRegistrada: data.horaRegistrada.present
          ? data.horaRegistrada.value
          : this.horaRegistrada,
      horaBoton: data.horaBoton.present ? data.horaBoton.value : this.horaBoton,
      diaSemana: data.diaSemana.present ? data.diaSemana.value : this.diaSemana,
      fuente: data.fuente.present ? data.fuente.value : this.fuente,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      editadoEn: data.editadoEn.present ? data.editadoEn.value : this.editadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Corrida(')
          ..write('id: $id, ')
          ..write('ruta: $ruta, ')
          ..write('fecha: $fecha, ')
          ..write('horaRegistrada: $horaRegistrada, ')
          ..write('horaBoton: $horaBoton, ')
          ..write('diaSemana: $diaSemana, ')
          ..write('fuente: $fuente, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('editadoEn: $editadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ruta,
    fecha,
    horaRegistrada,
    horaBoton,
    diaSemana,
    fuente,
    creadoEn,
    editadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Corrida &&
          other.id == this.id &&
          other.ruta == this.ruta &&
          other.fecha == this.fecha &&
          other.horaRegistrada == this.horaRegistrada &&
          other.horaBoton == this.horaBoton &&
          other.diaSemana == this.diaSemana &&
          other.fuente == this.fuente &&
          other.creadoEn == this.creadoEn &&
          other.editadoEn == this.editadoEn);
}

class CorridasCompanion extends UpdateCompanion<Corrida> {
  final Value<String> id;
  final Value<String> ruta;
  final Value<String> fecha;
  final Value<String> horaRegistrada;
  final Value<String?> horaBoton;
  final Value<int> diaSemana;
  final Value<String> fuente;
  final Value<String> creadoEn;
  final Value<String?> editadoEn;
  final Value<int> rowid;
  const CorridasCompanion({
    this.id = const Value.absent(),
    this.ruta = const Value.absent(),
    this.fecha = const Value.absent(),
    this.horaRegistrada = const Value.absent(),
    this.horaBoton = const Value.absent(),
    this.diaSemana = const Value.absent(),
    this.fuente = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.editadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CorridasCompanion.insert({
    required String id,
    required String ruta,
    required String fecha,
    required String horaRegistrada,
    this.horaBoton = const Value.absent(),
    required int diaSemana,
    required String fuente,
    required String creadoEn,
    this.editadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ruta = Value(ruta),
       fecha = Value(fecha),
       horaRegistrada = Value(horaRegistrada),
       diaSemana = Value(diaSemana),
       fuente = Value(fuente),
       creadoEn = Value(creadoEn);
  static Insertable<Corrida> custom({
    Expression<String>? id,
    Expression<String>? ruta,
    Expression<String>? fecha,
    Expression<String>? horaRegistrada,
    Expression<String>? horaBoton,
    Expression<int>? diaSemana,
    Expression<String>? fuente,
    Expression<String>? creadoEn,
    Expression<String>? editadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ruta != null) 'ruta': ruta,
      if (fecha != null) 'fecha': fecha,
      if (horaRegistrada != null) 'hora_registrada': horaRegistrada,
      if (horaBoton != null) 'hora_boton': horaBoton,
      if (diaSemana != null) 'dia_semana': diaSemana,
      if (fuente != null) 'fuente': fuente,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (editadoEn != null) 'editado_en': editadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CorridasCompanion copyWith({
    Value<String>? id,
    Value<String>? ruta,
    Value<String>? fecha,
    Value<String>? horaRegistrada,
    Value<String?>? horaBoton,
    Value<int>? diaSemana,
    Value<String>? fuente,
    Value<String>? creadoEn,
    Value<String?>? editadoEn,
    Value<int>? rowid,
  }) {
    return CorridasCompanion(
      id: id ?? this.id,
      ruta: ruta ?? this.ruta,
      fecha: fecha ?? this.fecha,
      horaRegistrada: horaRegistrada ?? this.horaRegistrada,
      horaBoton: horaBoton ?? this.horaBoton,
      diaSemana: diaSemana ?? this.diaSemana,
      fuente: fuente ?? this.fuente,
      creadoEn: creadoEn ?? this.creadoEn,
      editadoEn: editadoEn ?? this.editadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ruta.present) {
      map['ruta'] = Variable<String>(ruta.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (horaRegistrada.present) {
      map['hora_registrada'] = Variable<String>(horaRegistrada.value);
    }
    if (horaBoton.present) {
      map['hora_boton'] = Variable<String>(horaBoton.value);
    }
    if (diaSemana.present) {
      map['dia_semana'] = Variable<int>(diaSemana.value);
    }
    if (fuente.present) {
      map['fuente'] = Variable<String>(fuente.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<String>(creadoEn.value);
    }
    if (editadoEn.present) {
      map['editado_en'] = Variable<String>(editadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CorridasCompanion(')
          ..write('id: $id, ')
          ..write('ruta: $ruta, ')
          ..write('fecha: $fecha, ')
          ..write('horaRegistrada: $horaRegistrada, ')
          ..write('horaBoton: $horaBoton, ')
          ..write('diaSemana: $diaSemana, ')
          ..write('fuente: $fuente, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('editadoEn: $editadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CorridasTable corridas = $CorridasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [corridas];
}

typedef $$CorridasTableCreateCompanionBuilder =
    CorridasCompanion Function({
      required String id,
      required String ruta,
      required String fecha,
      required String horaRegistrada,
      Value<String?> horaBoton,
      required int diaSemana,
      required String fuente,
      required String creadoEn,
      Value<String?> editadoEn,
      Value<int> rowid,
    });
typedef $$CorridasTableUpdateCompanionBuilder =
    CorridasCompanion Function({
      Value<String> id,
      Value<String> ruta,
      Value<String> fecha,
      Value<String> horaRegistrada,
      Value<String?> horaBoton,
      Value<int> diaSemana,
      Value<String> fuente,
      Value<String> creadoEn,
      Value<String?> editadoEn,
      Value<int> rowid,
    });

class $$CorridasTableFilterComposer
    extends Composer<_$AppDatabase, $CorridasTable> {
  $$CorridasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horaRegistrada => $composableBuilder(
    column: $table.horaRegistrada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horaBoton => $composableBuilder(
    column: $table.horaBoton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diaSemana => $composableBuilder(
    column: $table.diaSemana,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuente => $composableBuilder(
    column: $table.fuente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editadoEn => $composableBuilder(
    column: $table.editadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CorridasTableOrderingComposer
    extends Composer<_$AppDatabase, $CorridasTable> {
  $$CorridasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horaRegistrada => $composableBuilder(
    column: $table.horaRegistrada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horaBoton => $composableBuilder(
    column: $table.horaBoton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaSemana => $composableBuilder(
    column: $table.diaSemana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuente => $composableBuilder(
    column: $table.fuente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editadoEn => $composableBuilder(
    column: $table.editadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CorridasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CorridasTable> {
  $$CorridasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ruta =>
      $composableBuilder(column: $table.ruta, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get horaRegistrada => $composableBuilder(
    column: $table.horaRegistrada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get horaBoton =>
      $composableBuilder(column: $table.horaBoton, builder: (column) => column);

  GeneratedColumn<int> get diaSemana =>
      $composableBuilder(column: $table.diaSemana, builder: (column) => column);

  GeneratedColumn<String> get fuente =>
      $composableBuilder(column: $table.fuente, builder: (column) => column);

  GeneratedColumn<String> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<String> get editadoEn =>
      $composableBuilder(column: $table.editadoEn, builder: (column) => column);
}

class $$CorridasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CorridasTable,
          Corrida,
          $$CorridasTableFilterComposer,
          $$CorridasTableOrderingComposer,
          $$CorridasTableAnnotationComposer,
          $$CorridasTableCreateCompanionBuilder,
          $$CorridasTableUpdateCompanionBuilder,
          (Corrida, BaseReferences<_$AppDatabase, $CorridasTable, Corrida>),
          Corrida,
          PrefetchHooks Function()
        > {
  $$CorridasTableTableManager(_$AppDatabase db, $CorridasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CorridasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CorridasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CorridasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ruta = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<String> horaRegistrada = const Value.absent(),
                Value<String?> horaBoton = const Value.absent(),
                Value<int> diaSemana = const Value.absent(),
                Value<String> fuente = const Value.absent(),
                Value<String> creadoEn = const Value.absent(),
                Value<String?> editadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CorridasCompanion(
                id: id,
                ruta: ruta,
                fecha: fecha,
                horaRegistrada: horaRegistrada,
                horaBoton: horaBoton,
                diaSemana: diaSemana,
                fuente: fuente,
                creadoEn: creadoEn,
                editadoEn: editadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ruta,
                required String fecha,
                required String horaRegistrada,
                Value<String?> horaBoton = const Value.absent(),
                required int diaSemana,
                required String fuente,
                required String creadoEn,
                Value<String?> editadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CorridasCompanion.insert(
                id: id,
                ruta: ruta,
                fecha: fecha,
                horaRegistrada: horaRegistrada,
                horaBoton: horaBoton,
                diaSemana: diaSemana,
                fuente: fuente,
                creadoEn: creadoEn,
                editadoEn: editadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CorridasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CorridasTable,
      Corrida,
      $$CorridasTableFilterComposer,
      $$CorridasTableOrderingComposer,
      $$CorridasTableAnnotationComposer,
      $$CorridasTableCreateCompanionBuilder,
      $$CorridasTableUpdateCompanionBuilder,
      (Corrida, BaseReferences<_$AppDatabase, $CorridasTable, Corrida>),
      Corrida,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CorridasTableTableManager get corridas =>
      $$CorridasTableTableManager(_db, _db.corridas);
}
