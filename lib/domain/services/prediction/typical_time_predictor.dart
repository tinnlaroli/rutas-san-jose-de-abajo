import '../../models/corrida.dart';
import 'prediction_config.dart';
import 'prediction_math.dart';

class TypicalTimeResult {
  const TypicalTimeResult({
    required this.available,
    this.horaEstimada,
    this.marginMinutes = PredictionConfig.weekdayMarginMin,
  });

  final bool available;
  final DateTime? horaEstimada;
  final int marginMinutes;
}

class TypicalTimePredictor {
  const TypicalTimePredictor();

  TypicalTimeResult predict({
    required List<Corrida> samples,
    required DateTime reference,
  }) {
    if (samples.isEmpty) {
      return const TypicalTimeResult(available: false);
    }

    final weightedMinutes = PredictionMath.weightedMinutes(samples, reference);
    if (weightedMinutes.isEmpty) {
      return const TypicalTimeResult(available: false);
    }

    final p50 = PredictionMath.weightedMedian(weightedMinutes);
    final p20 = PredictionMath.weightedPercentile(weightedMinutes, 0.2);
    final p80 = PredictionMath.weightedPercentile(weightedMinutes, 0.8);
    final spread = (p80 - p20).abs();

    final baseMargin = PredictionMath.isWeekday(reference)
        ? PredictionConfig.weekdayMarginMin
        : PredictionConfig.weekendMarginMin;
    final margin = (baseMargin + spread / 4)
        .round()
        .clamp(PredictionConfig.marginMin, PredictionConfig.marginMax);

    final candidate = PredictionMath.atMinuteOfDay(reference, p50.round());
    final horaEstimada = PredictionMath.fuseDateTimes(
      typical: candidate,
      interval: null,
      typicalWeight: 1,
      intervalWeight: 0,
      reference: reference,
    );

    return TypicalTimeResult(
      available: true,
      horaEstimada: horaEstimada,
      marginMinutes: margin,
    );
  }
}
