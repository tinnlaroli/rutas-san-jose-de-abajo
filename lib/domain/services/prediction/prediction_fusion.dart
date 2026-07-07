import '../../models/corrida.dart';
import '../../models/fuente_registro.dart';
import '../../models/prediccion.dart';
import '../../models/ruta.dart';
import 'interval_predictor.dart';
import 'prediction_bucket.dart';
import 'prediction_config.dart';
import 'prediction_math.dart';
import 'typical_time_predictor.dart';

class PredictionFusion {
  const PredictionFusion({
    this.bucket = const PredictionBucket(),
    this.typicalPredictor = const TypicalTimePredictor(),
    this.intervalPredictor = const IntervalPredictor(),
  });

  final PredictionBucket bucket;
  final TypicalTimePredictor typicalPredictor;
  final IntervalPredictor intervalPredictor;

  Prediccion? fuse({
    required Ruta ruta,
    required List<Corrida> recientes,
    required DateTime reference,
  }) {
    if (recientes.isEmpty) return null;

    final bucketResult = bucket.select(recientes, reference);
    final typical = typicalPredictor.predict(
      samples: bucketResult.samples,
      reference: reference,
    );
    final interval = intervalPredictor.predict(
      recientes: recientes,
      bucketSamples: bucketResult.samples,
      reference: reference,
    );

    if (!typical.available && !interval.available) {
      return null;
    }

    final weights = _fusionWeights(interval: interval, reference: reference);
    final horaEstimada = PredictionMath.fuseDateTimes(
      typical: typical.horaEstimada,
      interval: interval.horaEstimada,
      typicalWeight: weights.typical,
      intervalWeight: weights.interval,
      reference: reference,
    );

    final agreementBonus = _agreementBonus(typical.horaEstimada, interval.horaEstimada);
    final margin = _marginFor(
      typical: typical,
      interval: interval,
      weights: weights,
      reference: reference,
    );
    final confidence = _confidenceFor(
      bucketResult: bucketResult,
      recientes: recientes,
      interval: interval,
      reference: reference,
      agreementBonus: agreementBonus,
    );
    final context = _buildContext(
      bucketResult: bucketResult,
      interval: interval,
    );

    return Prediccion(
      ruta: ruta,
      horaEstimada: horaEstimada,
      margenMinutos: margin,
      confianzaPorcentaje: confidence,
      mensajeContexto: context,
      muestras: bucketResult.samples.length,
    );
  }

  ({double typical, double interval}) _fusionWeights({
    required IntervalResult interval,
    required DateTime reference,
  }) {
    if (!interval.available) {
      return (typical: 1, interval: 0);
    }

    if (!interval.hasCorridaToday) {
      return (typical: 0.8, interval: 0.2);
    }

    final hoursSinceLast = interval.lastCorrida == null
        ? double.infinity
        : PredictionMath.minutesBetween(interval.lastCorrida!.horaRegistrada, reference) /
            60;

    if (hoursSinceLast <= PredictionConfig.recentTodayHours &&
        interval.intradayStable) {
      return (typical: 0.25, interval: 0.75);
    }

    if (interval.hasCorridaToday) {
      return (typical: 0.45, interval: 0.55);
    }

    return (typical: 0.8, interval: 0.2);
  }

  int _agreementBonus(DateTime? typical, DateTime? interval) {
    if (typical == null || interval == null) return 0;
    final diff = PredictionMath.differenceInMinutes(typical, interval);
    return diff <= PredictionConfig.agreementBonusMinutes ? 10 : 0;
  }

  int _marginFor({
    required TypicalTimeResult typical,
    required IntervalResult interval,
    required ({double typical, double interval}) weights,
    required DateTime reference,
  }) {
    final totalWeight = weights.typical + weights.interval;
    final typicalMargin = typical.available ? typical.marginMinutes : 0;
    final intervalMargin = interval.available ? interval.marginMinutes : 0;

    var margin = totalWeight <= 0
        ? PredictionConfig.weekdayMarginMin
        : ((typicalMargin * weights.typical) + (intervalMargin * weights.interval)) /
            totalWeight;

    if (!PredictionMath.isWeekday(reference)) {
      margin += PredictionConfig.weekendMarginBonus;
    }

    return margin.round().clamp(PredictionConfig.marginMin, PredictionConfig.marginMax);
  }

  int _confidenceFor({
    required PredictionBucketResult bucketResult,
    required List<Corrida> recientes,
    required IntervalResult interval,
    required DateTime reference,
    required int agreementBonus,
  }) {
    var confidence = 30 + bucketResult.samples.length * 5;

    if (bucketResult.samples.length >= 5) {
      confidence += 5;
    }
    if (bucketResult.botonCount >= 2) {
      confidence += 5;
    }
    if (interval.intradayStable) {
      confidence += 5;
    }
    if (PredictionMath.isWeekday(reference)) {
      confidence += 5;
    }
    confidence += agreementBonus;

    final referred = PredictionMath.countFuente(
      bucketResult.samples,
      FuenteRegistro.referido,
    );
    if (bucketResult.samples.isNotEmpty &&
        referred > bucketResult.samples.length / 2) {
      confidence -= 5;
    }

    if (bucketResult.samples.length < PredictionConfig.minBucketSamples) {
      confidence -= 10;
    }

    if (recientes.last.horaRegistrada
        .isBefore(reference.subtract(const Duration(days: 7)))) {
      confidence -= 10;
    }

    if (!PredictionMath.isWeekday(reference)) {
      confidence -= PredictionConfig.weekendConfidencePenalty;
    }

    final gaps = _gapValues(recientes);
    if (gaps.length >= 2 && PredictionMath.stdDev(gaps) > 25) {
      confidence -= 15;
    }

    return confidence.clamp(PredictionConfig.confidenceMin, PredictionConfig.confidenceMax);
  }

  List<double> _gapValues(List<Corrida> recientes) {
    final values = <double>[];
    for (var i = 1; i < recientes.length; i++) {
      final minutes = PredictionMath.minutesBetween(
        recientes[i - 1].horaRegistrada,
        recientes[i].horaRegistrada,
      );
      if (minutes > 0 && minutes <= 24 * 60) {
        values.add(minutes);
      }
    }
    return values;
  }

  String _buildContext({
    required PredictionBucketResult bucketResult,
    required IntervalResult interval,
  }) {
    final buffer = StringBuffer(
      'Basado en ${bucketResult.samples.length} registros de ${bucketResult.label}',
    );

    if (bucketResult.botonOnly) {
      buffer.write(' (prioridad boton)');
    } else if (bucketResult.botonCount > 0) {
      buffer.write(' (${bucketResult.botonCount} por boton)');
    }

    if (interval.intradayStable && interval.medianGapMinutes != null) {
      buffer.write(
        '. Intervalo estable hoy: ~${interval.medianGapMinutes!.round()} min',
      );
    }

    return buffer.toString();
  }
}
