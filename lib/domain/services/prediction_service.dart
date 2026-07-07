import '../models/corrida.dart';
import '../models/prediccion.dart';
import '../models/ruta.dart';
import 'prediction/prediction_config.dart';
import 'prediction/prediction_fusion.dart';

class PredictionService {
  const PredictionService({PredictionFusion? fusion})
      : _fusion = fusion ?? const PredictionFusion();

  final PredictionFusion _fusion;

  Prediccion? predecirRuta(Ruta ruta, List<Corrida> corridas, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final recientes = corridas
        .where((corrida) => corrida.ruta == ruta)
        .where(
          (corrida) => corrida.horaRegistrada.isAfter(
            reference.subtract(
              const Duration(days: PredictionConfig.historyDays),
            ),
          ),
        )
        .toList()
      ..sort((a, b) => a.horaRegistrada.compareTo(b.horaRegistrada));

    return _fusion.fuse(
      ruta: ruta,
      recientes: recientes,
      reference: reference,
    );
  }

  Prediccion? obtenerProximaGlobal(List<Corrida> corridas, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final predictions = Ruta.values
        .map((ruta) => predecirRuta(ruta, corridas, now: reference))
        .whereType<Prediccion>()
        .toList();

    if (predictions.isEmpty) {
      return null;
    }

    predictions.sort((a, b) => a.horaEstimada.compareTo(b.horaEstimada));
    return predictions.first;
  }

  List<Prediccion> obtenerPredicciones(List<Corrida> corridas, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    return Ruta.values
        .map((ruta) => predecirRuta(ruta, corridas, now: reference))
        .whereType<Prediccion>()
        .toList()
      ..sort((a, b) => a.horaEstimada.compareTo(b.horaEstimada));
  }
}
