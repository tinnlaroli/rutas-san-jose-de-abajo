import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

const _seedAppliedKey = 'seed_applied';

Future<void> applySeedIfNeeded(AppDatabase db) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_seedAppliedKey) ?? false) {
    return;
  }

  final count = await db.countCorridas();
  if (count > 0) {
    await prefs.setBool(_seedAppliedKey, true);
    return;
  }

  final jsonStr = await rootBundle.loadString('assets/seed/corridas.json');
  final list = jsonDecode(jsonStr) as List<dynamic>;
  const uuid = Uuid();

  await db.transaction(() async {
    for (final item in list) {
      final map = item as Map<String, dynamic>;
      final fecha = DateTime.parse(map['fecha'] as String);

      await db.insertCorrida(
        CorridasCompanion.insert(
          id: uuid.v4(),
          ruta: map['ruta'] as String,
          fecha: map['fecha'] as String,
          horaRegistrada: map['hora_registrada'] as String,
          horaBoton: const Value.absent(),
          diaSemana: fecha.weekday,
          fuente: map['fuente'] as String,
          creadoEn: DateTime.now().toIso8601String(),
          editadoEn: const Value.absent(),
        ),
      );
    }
  });

  await prefs.setBool(_seedAppliedKey, true);
}
