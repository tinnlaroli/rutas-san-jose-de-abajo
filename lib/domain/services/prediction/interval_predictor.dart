import '../../models/corrida.dart';
import 'prediction_config.dart';
import 'prediction_math.dart';

class IntervalResult {
  const IntervalResult({
    required this.available,
    this.horaEstimada,
    this.marginMinutes = PredictionConfig.weekdayMarginMin,
    this.intradayStable = false,
    this.medianGapMinutes,
    this.lastCorrida,
    this.hasCorridaToday = false,
    this.recentEnough = false,
  });

  final bool available;
  final DateTime? horaEstimada;
  final int marginMinutes;
  final bool intradayStable;
  final double? medianGapMinutes;
  final Corrida? lastCorrida;
  final bool hasCorridaToday;
  final bool recentEnough;
}

class IntervalPredictor {
  const IntervalPredictor();

  IntervalResult predict({
    required List<Corrida> recientes,
    required List<Corrida> bucketSamples,
    required DateTime reference,
  }) {
    if (recientes.isEmpty) {
      return const IntervalResult(available: false);
    }

    final last = recientes.last;
    final hasCorridaToday =
        PredictionMath.isSameDay(last.horaRegistrada, reference);
    final hoursSinceLast =
        PredictionMath.minutesBetween(last.horaRegistrada, reference) / 60;
    final recentEnough = hasCorridaToday ||
        hoursSinceLast <= PredictionConfig.recentRouteHours;

    if (!recentEnough) {
      return IntervalResult(
        available: false,
        lastCorrida: last,
        hasCorridaToday: hasCorridaToday,
        recentEnough: recentEnough,
      );
    }

    final intraday = recientes
        .where((corrida) => PredictionMath.isSameDay(corrida.horaRegistrada, reference))
        .toList();
    final intradayGaps = _gapsFromCorridas(intraday, reference);
    final intradayStd = PredictionMath.stdDev(
      intradayGaps.map((gap) => gap.value).toList(),
    );
    final intradayStable = intradayGaps.length >= 2 &&
        intradayStd < PredictionConfig.intradayStableStdMax;

    final gaps = intradayStable
        ? intradayGaps
        : _gapsFromCorridas(bucketSamples, reference).isNotEmpty
            ? _gapsFromCorridas(bucketSamples, reference)
            : _gapsFromCorridas(recientes, reference);

    if (gaps.isEmpty) {
      return IntervalResult(
        available: false,
        lastCorrida: last,
        hasCorridaToday: hasCorridaToday,
        recentEnough: recentEnough,
        intradayStable: intradayStable,
      );
    }

    final weightedGaps = gaps
        .map((gap) => WeightedValue(value: gap.value, weight: gap.weight))
        .toList();
    final medianGap = PredictionMath.weightedMedian(weightedGaps);
    final gapStd = PredictionMath.stdDev(gaps.map((gap) => gap.value).toList());

    final baseMargin = PredictionMath.isWeekday(reference)
        ? PredictionConfig.weekdayMarginMin
        : PredictionConfig.weekendMarginMin;
    final margin = intradayStable
        ? PredictionConfig.marginMin
        : (baseMargin + gapStd / 2)
            .round()
            .clamp(PredictionConfig.marginMin, PredictionConfig.marginMax);

    final horaEstimada = last.horaRegistrada.add(
      Duration(minutes: medianGap.round()),
    );

    return IntervalResult(
      available: true,
      horaEstimada: horaEstimada,
      marginMinutes: margin,
      intradayStable: intradayStable,
      medianGapMinutes: medianGap,
      lastCorrida: last,
      hasCorridaToday: hasCorridaToday,
      recentEnough: recentEnough,
    );
  }

  List<WeightedValue> _gapsFromCorridas(
    List<Corrida> corridas,
    DateTime reference,
  ) {
    if (corridas.length < 2) return const [];

    final sorted = List<Corrida>.from(corridas)
      ..sort((a, b) => a.horaRegistrada.compareTo(b.horaRegistrada));

    final gaps = <WeightedValue>[];
    for (var i = 1; i < sorted.length; i++) {
      final minutes = PredictionMath.minutesBetween(
        sorted[i - 1].horaRegistrada,
        sorted[i].horaRegistrada,
      );
      if (minutes > 0 && minutes <= 24 * 60) {
        gaps.add(
          WeightedValue(
            value: minutes,
            weight: PredictionMath.sampleWeight(sorted[i], reference),
          ),
        );
      }
    }
    return gaps;
  }
}
