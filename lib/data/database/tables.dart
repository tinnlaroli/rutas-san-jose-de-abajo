import 'package:drift/drift.dart';

class Corridas extends Table {
  TextColumn get id => text()();
  TextColumn get ruta => text()();
  TextColumn get fecha => text()(); // yyyy-MM-dd
  TextColumn get horaRegistrada => text()(); // HH:mm:ss
  TextColumn get horaBoton => text().nullable()();
  IntColumn get diaSemana => integer()();
  TextColumn get fuente => text()();
  TextColumn get creadoEn => text()();
  TextColumn get editadoEn => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => const [];

  List<Index> get indexes => [
        Index(
          'idx_corridas_ruta_fecha_hora',
          'CREATE INDEX idx_corridas_ruta_fecha_hora '
          'ON corridas (ruta, fecha, hora_registrada)',
        ),
      ];
}