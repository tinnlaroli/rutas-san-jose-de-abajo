import 'ruta.dart';

class Prediccion {
  const Prediccion({
    required this.ruta,
    required this.horaEstimada,
    required this.margenMinutos,
    required this.confianzaPorcentaje,
    required this.mensajeContexto,
    required this.muestras,
  });

  final Ruta ruta;
  final DateTime horaEstimada;
  final int margenMinutos;
  final int confianzaPorcentaje;
  final String mensajeContexto;
  final int muestras;
}
