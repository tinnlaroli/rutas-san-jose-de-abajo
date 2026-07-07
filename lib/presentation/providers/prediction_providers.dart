import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/home_widget_service.dart';
import '../../domain/models/prediccion.dart';
import '../../domain/services/prediction_service.dart';
import '../../domain/services/whatsapp_service.dart';
import 'corrida_providers.dart';

final predictionServiceProvider = Provider<PredictionService>((ref) {
  return const PredictionService();
});

final whatsappServiceProvider = Provider<WhatsappService>((ref) {
  return const WhatsappService();
});

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) {
  return const HomeWidgetService();
});

final prediccionesPorRutaProvider = Provider<List<Prediccion>>((ref) {
  final corridas = ref.watch(corridasStreamProvider).value ?? const [];
  final service = ref.watch(predictionServiceProvider);
  return service.obtenerPredicciones(corridas);
});

final proximaCorridaProvider = Provider<Prediccion?>((ref) {
  final corridas = ref.watch(corridasStreamProvider).value ?? const [];
  final service = ref.watch(predictionServiceProvider);
  final prediction = service.obtenerProximaGlobal(corridas);
  ref.watch(homeWidgetSyncProvider(prediction));
  return prediction;
});

final homeWidgetSyncProvider = FutureProvider.family<void, Prediccion?>((ref, prediccion) async {
  final widgetService = ref.watch(homeWidgetServiceProvider);
  await widgetService.actualizarWidgets(prediccion);
});
