import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/corrida_repository.dart';
import '../../data/seed/seed_loader.dart';
import '../../domain/models/corrida.dart' as domain;

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final seedInitializationProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  await applySeedIfNeeded(db);
});

final corridaRepositoryProvider = Provider<CorridaRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CorridaRepository(db);
});

final corridasStreamProvider = StreamProvider<List<domain.Corrida>>((ref) {
  ref.watch(seedInitializationProvider);
  final repository = ref.watch(corridaRepositoryProvider);
  return repository.watchAll();
});

/// Seed + primera emision del stream; el splash espera esto antes de cerrar.
final appBootstrapProvider = FutureProvider<void>((ref) async {
  await ref.watch(seedInitializationProvider.future);
  await ref.watch(corridasStreamProvider.future);
});
