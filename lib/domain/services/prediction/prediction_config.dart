import '../../models/fuente_registro.dart';

/// Umbrales y pesos del modelo hibrido v2.
class PredictionConfig {
  const PredictionConfig._();

  static const int historyDays = 90;

  static const double weightBoton = 1.0;
  static const double weightManual = 0.7;
  static const double weightReferido = 0.4;

  static const int recencyHalfLifeDays = 21;

  static const int weekdayMarginMin = 8;
  static const int weekendMarginMin = 18;
  static const int weekendMarginBonus = 5;

  static const double intradayStableStdMax = 6;
  static const int recentTodayHours = 2;
  static const int recentRouteHours = 3;

  static const int agreementBonusMinutes = 8;
  static const int minBucketSamples = 3;
  static const int minBotonSamplesForBotonOnly = 2;

  static const int confidenceMin = 20;
  static const int confidenceMax = 90;
  static const int marginMin = 5;
  static const int marginMax = 25;

  static const int weekendConfidencePenalty = 10;

  static const int morningStart = 6;
  static const int middayStart = 11;
  static const int afternoonStart = 14;
  static const int nightStart = 18;
  static const int nightEnd = 22;

  static double weightForFuente(FuenteRegistro fuente) {
    return switch (fuente) {
      FuenteRegistro.boton => weightBoton,
      FuenteRegistro.manual => weightManual,
      FuenteRegistro.referido => weightReferido,
    };
  }
}
