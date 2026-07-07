import '../../models/corrida.dart';
import '../../models/fuente_registro.dart';
import 'prediction_config.dart';
import 'prediction_math.dart';

class PredictionBucketResult {
  const PredictionBucketResult({
    required this.samples,
    required this.label,
    required this.botonOnly,
    required this.botonCount,
  });

  final List<Corrida> samples;
  final String label;
  final bool botonOnly;
  final int botonCount;
}

class PredictionBucket {
  const PredictionBucket();

  PredictionBucketResult select(List<Corrida> recientes, DateTime reference) {
    final currentBlock = PredictionMath.blockForHour(reference.hour);

    if (PredictionMath.isWeekday(reference)) {
      return _selectWeekday(
        recientes: recientes,
        reference: reference,
        currentBlock: currentBlock,
      );
    }

    return _selectWeekend(
      recientes: recientes,
      reference: reference,
      currentBlock: currentBlock,
    );
  }

  PredictionBucketResult _selectWeekday({
    required List<Corrida> recientes,
    required DateTime reference,
    required String currentBlock,
  }) {
    final weekdayBlock = recientes.where((corrida) {
      return corrida.diaSemana == reference.weekday &&
          PredictionMath.blockForHour(corrida.horaRegistrada.hour) ==
              currentBlock;
    }).toList();

    if (weekdayBlock.length >= PredictionConfig.minBucketSamples) {
      return _buildResult(
        samples: weekdayBlock,
        label:
            '${PredictionMath.labelForWeekday(reference.weekday)} por la ${PredictionMath.labelForBlock(currentBlock)}',
      );
    }

    final weekdayOnly = recientes
        .where((corrida) => corrida.diaSemana == reference.weekday)
        .toList();
    if (weekdayOnly.length >= PredictionConfig.minBucketSamples) {
      return _buildResult(
        samples: weekdayOnly,
        label: PredictionMath.labelForWeekday(reference.weekday),
      );
    }

    final laboralBlock = recientes.where((corrida) {
      return PredictionMath.isWeekdayNumber(corrida.diaSemana) &&
          PredictionMath.blockForHour(corrida.horaRegistrada.hour) ==
              currentBlock;
    }).toList();

    return _buildResult(
      samples: laboralBlock.isNotEmpty ? laboralBlock : recientes,
      label: laboralBlock.isNotEmpty
          ? 'dias laborales por la ${PredictionMath.labelForBlock(currentBlock)}'
          : 'historial reciente',
    );
  }

  PredictionBucketResult _selectWeekend({
    required List<Corrida> recientes,
    required DateTime reference,
    required String currentBlock,
  }) {
    final weekendBlock = recientes.where((corrida) {
      return !PredictionMath.isWeekdayNumber(corrida.diaSemana) &&
          PredictionMath.blockForHour(corrida.horaRegistrada.hour) ==
              currentBlock;
    }).toList();

    if (weekendBlock.length >= PredictionConfig.minBucketSamples) {
      return _buildResult(
        samples: weekendBlock,
        label: 'fin de semana por la ${PredictionMath.labelForBlock(currentBlock)}',
      );
    }

    final weekendOnly = recientes
        .where((corrida) => !PredictionMath.isWeekdayNumber(corrida.diaSemana))
        .toList();

    return _buildResult(
      samples: weekendOnly.isNotEmpty ? weekendOnly : recientes,
      label: weekendOnly.isNotEmpty ? 'fin de semana' : 'historial reciente',
    );
  }

  PredictionBucketResult _buildResult({
    required List<Corrida> samples,
    required String label,
  }) {
    final botonCount = PredictionMath.countFuente(samples, FuenteRegistro.boton);
    final useBotonOnly =
        botonCount >= PredictionConfig.minBotonSamplesForBotonOnly;
    final filtered = useBotonOnly
        ? samples.where((item) => item.fuente == FuenteRegistro.boton).toList()
        : samples;

    return PredictionBucketResult(
      samples: filtered.isNotEmpty ? filtered : samples,
      label: label,
      botonOnly: useBotonOnly && filtered.isNotEmpty,
      botonCount: botonCount,
    );
  }
}
