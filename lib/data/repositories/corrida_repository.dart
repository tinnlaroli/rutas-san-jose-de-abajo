import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants.dart';
import '../../domain/models/corrida.dart' as domain;
import '../../domain/models/fuente_registro.dart';
import '../../domain/models/ruta.dart';
import '../database/app_database.dart' as db;

class CorridaRepository {
  CorridaRepository(this._database);

  final db.AppDatabase _database;
  final Uuid _uuid = const Uuid();

  Stream<List<domain.Corrida>> watchAll() {
    return _database.watchCorridas().map(
          (rows) => rows.map(_mapRow).toList(),
        );
  }

  Future<List<domain.Corrida>> obtenerTodas({
    Ruta? filtro,
    DateTime? desde,
  }) async {
    final rows = filtro == null
        ? await _database.getAllCorridas()
        : await _database.getCorridasByRuta(filtro.dbValue);

    return rows
        .map(_mapRow)
        .where((corrida) => desde == null || !corrida.horaRegistrada.isBefore(desde))
        .toList()
      ..sort((a, b) => b.horaRegistrada.compareTo(a.horaRegistrada));
  }

  Future<domain.Corrida?> obtenerPorId(String id) async {
    final row = await _database.getCorridaById(id);
    return row == null ? null : _mapRow(row);
  }

  Future<domain.Corrida?> obtenerUltimaPorRuta(Ruta ruta) async {
    final row = await _database.getUltimaCorridaPorRuta(ruta.dbValue);
    return row == null ? null : _mapRow(row);
  }

  Future<void> registrarDesdeBoton(Ruta ruta) async {
    final tap = DateTime.now();
    final registrada = tap.subtract(offsetRegistroBoton);
    await _database.insertCorrida(
      db.CorridasCompanion.insert(
        id: _uuid.v4(),
        ruta: ruta.dbValue,
        fecha: _formatDate(registrada),
        horaRegistrada: _formatTime(registrada),
        horaBoton: Value(_formatTime(tap)),
        diaSemana: registrada.weekday,
        fuente: FuenteRegistro.boton.dbValue,
        creadoEn: tap.toIso8601String(),
        editadoEn: const Value.absent(),
      ),
    );
  }

  Future<void> crearManual({
    required Ruta ruta,
    required DateTime fechaHora,
    required FuenteRegistro fuente,
  }) async {
    await _database.insertCorrida(
      db.CorridasCompanion.insert(
        id: _uuid.v4(),
        ruta: ruta.dbValue,
        fecha: _formatDate(fechaHora),
        horaRegistrada: _formatTime(fechaHora),
        horaBoton: const Value.absent(),
        diaSemana: fechaHora.weekday,
        fuente: fuente.dbValue,
        creadoEn: DateTime.now().toIso8601String(),
        editadoEn: const Value.absent(),
      ),
    );
  }

  Future<void> actualizar(domain.Corrida corrida) async {
    await _database.updateCorrida(
      corrida.id,
      db.CorridasCompanion(
        ruta: Value(corrida.ruta.dbValue),
        fecha: Value(_formatDate(corrida.horaRegistrada)),
        horaRegistrada: Value(_formatTime(corrida.horaRegistrada)),
        horaBoton: Value(corrida.horaBoton == null ? null : _formatTime(corrida.horaBoton!)),
        diaSemana: Value(corrida.diaSemana),
        fuente: Value(corrida.fuente.dbValue),
        creadoEn: Value(corrida.creadoEn.toIso8601String()),
        editadoEn: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  Future<void> eliminar(String id) => _database.deleteCorrida(id);

  domain.Corrida _mapRow(db.Corrida row) {
    final fecha = DateTime.parse(row.fecha);
    final horaRegistrada = _parseDateTime(row.fecha, row.horaRegistrada);

    return domain.Corrida(
      id: row.id,
      ruta: Ruta.fromDb(row.ruta),
      fecha: fecha,
      horaRegistrada: horaRegistrada,
      horaBoton: row.horaBoton == null ? null : _parseDateTime(row.fecha, row.horaBoton!),
      diaSemana: row.diaSemana,
      fuente: FuenteRegistro.fromDb(row.fuente),
      creadoEn: DateTime.parse(row.creadoEn),
      editadoEn: row.editadoEn == null ? null : DateTime.parse(row.editadoEn!),
    );
  }

  DateTime _parseDateTime(String isoDate, String hhmmss) {
    final parts = hhmmss.split(':');
    final date = DateTime.parse(isoDate);
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
      parts.length > 2 ? int.parse(parts[2]) : 0,
    );
  }

  String _formatDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  String _formatTime(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    final second = value.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }
}
