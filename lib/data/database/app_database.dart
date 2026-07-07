import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Corridas])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<int> countCorridas() async {
    final countExpr = corridas.id.count();
    final query = selectOnly(corridas)..addColumns([countExpr]);
    final row = await query.getSingle();
    return row.read(countExpr) ?? 0;
  }

  Future<void> insertCorrida(CorridasCompanion row) =>
      into(corridas).insert(row);

  Future<void> updateCorrida(String id, CorridasCompanion row) =>
      (update(corridas)..where((tbl) => tbl.id.equals(id))).write(row);

  Future<void> deleteCorrida(String id) =>
      (delete(corridas)..where((tbl) => tbl.id.equals(id))).go();

  Stream<List<Corrida>> watchCorridas() =>
      (select(corridas)
            ..orderBy([
              (t) => OrderingTerm.desc(t.fecha),
              (t) => OrderingTerm.desc(t.horaRegistrada),
            ]))
          .watch();

  Future<List<Corrida>> getAllCorridas() => select(corridas).get();

  Future<List<Corrida>> getCorridasByRuta(String ruta) =>
      (select(corridas)
            ..where((tbl) => tbl.ruta.equals(ruta))
            ..orderBy([
              (t) => OrderingTerm.desc(t.fecha),
              (t) => OrderingTerm.desc(t.horaRegistrada),
            ]))
          .get();

  Future<Corrida?> getCorridaById(String id) =>
      (select(corridas)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();

  Future<Corrida?> getUltimaCorridaPorRuta(String ruta) =>
      (select(corridas)
            ..where((tbl) => tbl.ruta.equals(ruta))
            ..orderBy([
              (t) => OrderingTerm.desc(t.fecha),
              (t) => OrderingTerm.desc(t.horaRegistrada),
            ])
            ..limit(1))
          .getSingleOrNull();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'rutas.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}