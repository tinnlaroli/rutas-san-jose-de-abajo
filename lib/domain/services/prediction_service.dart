import 'dart:math';

import '../models/corrida.dart';
import '../models/fuente_registro.dart';
import '../models/prediccion.dart';
import '../models/ruta.dart';

class PredictionService {
  const PredictionService();

  static const _morningStart = 6;
  static const _middayStart = 11;
  static const _afternoonStart = 14;
  static const _nightStart = 18;
  static const _nightEnd = 22;

  Prediccion? predecirRuta(Ruta ruta, List<Corrida> corridas, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final recientes = corridas
        .where((corrida) => corrida.ruta == ruta)
        .where((corrida) => corrida.horaRegistrada.isAfter(reference.subtract(const Duration(days: 90))))
        .toList()
      ..sort((a, b) => a.horaRegistrada.compareTo(b.horaRegistrada));

    if (recientes.isEmpty) {
      return null;
    }

    final blockFiltered = recientes.where((corrida) {
      final hour = corrida.horaRegistrada.hour;
      return _blockForHour(hour) == _blockForHour(reference.hour);
    }).toList();

    final dayFiltered = blockFiltered.where((corrida) => corrida.diaSemana == reference.weekday).toList();
    final usable = dayFiltered.length >= 2
        ? dayFiltered
        : blockFiltered.length >= 2
            ? blockFiltered
            : recientes;

    final intervals = _intervalsInMinutes(usable);
    final nextTime = intervals.isNotEmpty
        ? recientes.last.horaRegistrada.add(Duration(minutes: _median(intervals).round()))
        : _fallbackFromTypicalHour(usable, reference);

    final confidence = _confidenceFor(usable, intervals, recientes, reference);
    final margin = _marginFor(usable, intervals);
    final context = 'Basado en ${usable.length} registros del bloque ${_labelForBlock(_blockForHour(reference.hour))}';

    return Prediccion(
      ruta: ruta,
      horaEstimada: nextTime.isBefore(reference)
          ? nextTime.add(const Duration(days: 1))
          : nextTime,
      margenMinutos: margin,
      confianzaPorcentaje: confidence,
      mensajeContexto: context,
      muestras: usable.length,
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

  DateTime _fallbackFromTypicalHour(List<Corrida> corridas, DateTime reference) {
    final minuteOfDay = corridas
        .map((corrida) => corrida.horaRegistrada.hour * 60 + corrida.horaRegistrada.minute)
        .toList();
    final target = _median(minuteOfDay).round();
    final base = DateTime(reference.year, reference.month, reference.day);
    return base.add(Duration(minutes: target));
  }

  List<double> _intervalsInMinutes(List<Corrida> corridas) {
    final values = <double>[];
    for (var i = 1; i < corridas.length; i++) {
      final minutes = corridas[i].horaRegistrada
          .difference(corridas[i - 1].horaRegistrada)
          .inMinutes
          .toDouble();
      if (minutes > 0 && minutes <= 24 * 60) {
        values.add(minutes * _weightForFuente(corridas[i].fuente));
      }
    }
    return values;
  }

  double _weightForFuente(FuenteRegistro fuente) {
    return switch (fuente) {
      FuenteRegistro.boton => 1.0,
      FuenteRegistro.manual => 0.9,
      FuenteRegistro.referido => 0.75,
    };
  }

  int _confidenceFor(
    List<Corrida> usable,
    List<double> intervals,
    List<Corrida> recientes,
    DateTime reference,
  ) {
    var base = min(80, 30 + usable.length * 5);
    if (intervals.length >= 2 && _stdDev(intervals) > 25) {
      base -= 15;
    }
    if (recientes.last.horaRegistrada.isBefore(reference.subtract(const Duration(days: 7)))) {
      base -= 10;
    }
    final referred = usable.where((item) => item.fuente == FuenteRegistro.referido).length;
    if (referred > usable.length / 2) {
      base -= 5;
    }
    return base.clamp(20, 85);
  }

  int _marginFor(List<Corrida> usable, List<double> intervals) {
    final values = intervals.isNotEmpty
        ? intervals
        : usable
            .map((item) => (item.horaRegistrada.hour * 60 + item.horaRegistrada.minute).toDouble())
            .toList();
    return _stdDev(values).round().clamp(5, 25);
  }

  double _median(List<num> values) {
    if (values.isEmpty) return 0;
    final sorted = values.map((v) => v.toDouble()).toList()..sort();
    final middle = sorted.length ~/ 2;
    if (sorted.length.isOdd) {
      return sorted[middle];
    }
    return (sorted[middle - 1] + sorted[middle]) / 2;
  }

  double _stdDev(List<num> values) {
    if (values.length < 2) {
      return 5;
    }
    final mean = values.map((v) => v.toDouble()).reduce((a, b) => a + b) / values.length;
    final variance = values
            .map((v) => pow(v.toDouble() - mean, 2))
            .reduce((a, b) => a + b) /
        values.length;
    return sqrt(variance);
  }

  String _blockForHour(int hour) {
    if (hour >= _morningStart && hour < _middayStart) return 'morning';
    if (hour >= _middayStart && hour < _afternoonStart) return 'midday';
    if (hour >= _afternoonStart && hour < _nightStart) return 'afternoon';
    if (hour >= _nightStart && hour < _nightEnd) return 'night';
    return 'other';
  }

  String _labelForBlock(String block) {
    return switch (block) {
      'morning' => 'mañana',
      'midday' => 'mediodia',
      'afternoon' => 'tarde',
      'night' => 'noche',
      _ => 'general',
    };
  }
}
