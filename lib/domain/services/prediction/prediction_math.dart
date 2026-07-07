import 'dart:math';

import '../../models/corrida.dart';
import '../../models/fuente_registro.dart';
import 'prediction_config.dart';

class WeightedValue {
  const WeightedValue({required this.value, required this.weight});

  final double value;
  final double weight;
}

class PredictionMath {
  const PredictionMath._();

  static bool isWeekday(DateTime date) =>
      date.weekday >= DateTime.monday && date.weekday <= DateTime.friday;

  static bool isWeekdayNumber(int diaSemana) =>
      diaSemana >= DateTime.monday && diaSemana <= DateTime.friday;

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static int minuteOfDay(DateTime dateTime) =>
      dateTime.hour * 60 + dateTime.minute;

  static DateTime atMinuteOfDay(DateTime day, int minuteOfDay) {
    final base = DateTime(day.year, day.month, day.day);
    return base.add(Duration(minutes: minuteOfDay));
  }

  static double recencyWeight(DateTime event, DateTime reference) {
    final daysAgo =
        reference.difference(event).inMinutes / (24 * 60);
    if (daysAgo <= 0) return 1;
    return pow(0.5, daysAgo / PredictionConfig.recencyHalfLifeDays).toDouble();
  }

  static double sampleWeight(Corrida corrida, DateTime reference) {
    return PredictionConfig.weightForFuente(corrida.fuente) *
        recencyWeight(corrida.horaRegistrada, reference);
  }

  static List<WeightedValue> weightedMinutes(
    Iterable<Corrida> corridas,
    DateTime reference,
  ) {
    return corridas
        .map(
          (corrida) => WeightedValue(
            value: minuteOfDay(corrida.horaRegistrada).toDouble(),
            weight: sampleWeight(corrida, reference),
          ),
        )
        .where((item) => item.weight > 0)
        .toList();
  }

  static double weightedPercentile(
    List<WeightedValue> values,
    double percentile,
  ) {
    if (values.isEmpty) return 0;
    final sorted = List<WeightedValue>.from(values)
      ..sort((a, b) => a.value.compareTo(b.value));
    final totalWeight = sorted.fold<double>(0, (sum, item) => sum + item.weight);
    if (totalWeight <= 0) return sorted.first.value;

    final target = totalWeight * percentile;
    var accumulated = 0.0;
    for (final item in sorted) {
      accumulated += item.weight;
      if (accumulated >= target) {
        return item.value;
      }
    }
    return sorted.last.value;
  }

  static double weightedMedian(List<WeightedValue> values) =>
      weightedPercentile(values, 0.5);

  static double stdDev(List<double> values) {
    if (values.length < 2) return 0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance = values
            .map((value) => pow(value - mean, 2))
            .reduce((a, b) => a + b) /
        values.length;
    return sqrt(variance);
  }

  static double minutesBetween(DateTime earlier, DateTime later) =>
      later.difference(earlier).inMinutes.toDouble();

  static int differenceInMinutes(DateTime a, DateTime b) =>
      a.difference(b).inMinutes.abs();

  static DateTime fuseDateTimes({
    required DateTime? typical,
    required DateTime? interval,
    required double typicalWeight,
    required double intervalWeight,
    required DateTime reference,
  }) {
    if (typical == null && interval == null) {
      return reference;
    }
    if (typical == null) return _ensureFuture(interval!, reference);
    if (interval == null) return _ensureFuture(typical, reference);

    final diffMinutes = differenceInMinutes(typical, interval);
    if (diffMinutes > 12 * 60) {
      return _ensureFuture(
        intervalWeight >= typicalWeight ? interval : typical,
        reference,
      );
    }

    final totalWeight = typicalWeight + intervalWeight;
    if (totalWeight <= 0) {
      return _ensureFuture(typical, reference);
    }

    final fusedMillis = ((typical.millisecondsSinceEpoch * typicalWeight) +
            (interval.millisecondsSinceEpoch * intervalWeight)) /
        totalWeight;
    return _ensureFuture(
      DateTime.fromMillisecondsSinceEpoch(fusedMillis.round()),
      reference,
    );
  }

  static DateTime _ensureFuture(DateTime candidate, DateTime reference) {
    if (!candidate.isBefore(reference)) {
      return candidate;
    }
    return candidate.add(const Duration(days: 1));
  }

  static String blockForHour(int hour) {
    if (hour >= PredictionConfig.morningStart &&
        hour < PredictionConfig.middayStart) {
      return 'morning';
    }
    if (hour >= PredictionConfig.middayStart &&
        hour < PredictionConfig.afternoonStart) {
      return 'midday';
    }
    if (hour >= PredictionConfig.afternoonStart &&
        hour < PredictionConfig.nightStart) {
      return 'afternoon';
    }
    if (hour >= PredictionConfig.nightStart &&
        hour < PredictionConfig.nightEnd) {
      return 'night';
    }
    return 'other';
  }

  static String labelForBlock(String block) {
    return switch (block) {
      'morning' => 'manana',
      'midday' => 'mediodia',
      'afternoon' => 'tarde',
      'night' => 'noche',
      _ => 'general',
    };
  }

  static String labelForWeekday(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'lunes',
      DateTime.tuesday => 'martes',
      DateTime.wednesday => 'miercoles',
      DateTime.thursday => 'jueves',
      DateTime.friday => 'viernes',
      DateTime.saturday => 'sabado',
      DateTime.sunday => 'domingo',
      _ => 'dia',
    };
  }

  static int countFuente(Iterable<Corrida> corridas, FuenteRegistro fuente) =>
      corridas.where((item) => item.fuente == fuente).length;
}
