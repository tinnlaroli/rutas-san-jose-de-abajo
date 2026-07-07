import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rutas/domain/models/corrida.dart';
import 'package:rutas/domain/models/fuente_registro.dart';
import 'package:rutas/domain/models/ruta.dart';
import 'package:rutas/domain/services/prediction_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const service = PredictionService();

  Corrida corrida({
    required String id,
    required Ruta ruta,
    required DateTime horaRegistrada,
    FuenteRegistro fuente = FuenteRegistro.manual,
  }) {
    final fecha = DateTime(
      horaRegistrada.year,
      horaRegistrada.month,
      horaRegistrada.day,
    );
    return Corrida(
      id: id,
      ruta: ruta,
      fecha: fecha,
      horaRegistrada: horaRegistrada,
      diaSemana: horaRegistrada.weekday,
      fuente: fuente,
      creadoEn: horaRegistrada,
    );
  }

  int minuteDiff(DateTime a, DateTime b) => (a.difference(b).inMinutes).abs();

  group('PredictionService v2', () {
    test('separates routes when predicting intervals', () {
      final corridas = [
        corrida(
          id: 'b1',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 6, 24, 10, 0),
        ),
        corrida(
          id: 'b2',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 6, 24, 10, 30),
        ),
        corrida(
          id: 'b3',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 7, 7, 10, 0),
        ),
        corrida(
          id: 's1',
          ruta: Ruta.santaElena,
          horaRegistrada: DateTime(2026, 6, 24, 10, 0),
        ),
        corrida(
          id: 's2',
          ruta: Ruta.santaElena,
          horaRegistrada: DateTime(2026, 6, 24, 11, 0),
        ),
        corrida(
          id: 's3',
          ruta: Ruta.santaElena,
          horaRegistrada: DateTime(2026, 7, 7, 10, 0),
        ),
      ];

      final now = DateTime(2026, 7, 7, 10, 15);
      final barreal = service.predecirRuta(Ruta.barreal, corridas, now: now)!;
      final santaElena =
          service.predecirRuta(Ruta.santaElena, corridas, now: now)!;

      expect(
        minuteDiff(barreal.horaEstimada, DateTime(2026, 7, 7, 10, 30)),
        lessThan(10),
      );
      expect(
        minuteDiff(santaElena.horaEstimada, DateTime(2026, 7, 7, 11, 0)),
        lessThan(12),
      );
    });

    test('weekday typical time stays within tight margin', () {
      final tuesday = DateTime(2026, 7, 7, 10, 0);
      final corridas = [
        for (var i = 0; i < 4; i++)
          corrida(
            id: 't$i',
            ruta: Ruta.barreal,
            horaRegistrada: DateTime(2026, 6, 10 + i * 7, 10, 38 + i),
          ),
      ];

      final prediction =
          service.predecirRuta(Ruta.barreal, corridas, now: tuesday)!;

      expect(prediction.margenMinutos, lessThanOrEqualTo(10));
      expect(
        minuteDiff(prediction.horaEstimada, DateTime(2026, 7, 7, 10, 40)),
        lessThanOrEqualTo(12),
      );
    });

    test('weekend prediction uses wider margin than weekday', () {
      final samples = [
        for (var i = 0; i < 5; i++)
          corrida(
            id: 'w$i',
            ruta: Ruta.barreal,
            horaRegistrada: DateTime(2026, 6, 7 + i * 7, 10, 30 + i * 3),
          ),
      ];

      final weekday = service.predecirRuta(
        Ruta.barreal,
        samples,
        now: DateTime(2026, 7, 7, 10, 0),
      )!;
      final weekend = service.predecirRuta(
        Ruta.barreal,
        samples,
        now: DateTime(2026, 7, 11, 10, 0),
      )!;

      expect(weekend.margenMinutos, greaterThan(weekday.margenMinutos));
    });

    test('intraday stable interval predicts next gap', () {
      final now = DateTime(2026, 7, 7, 10, 45);
      final corridas = [
        corrida(
          id: 'i1',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 7, 7, 10, 0),
          fuente: FuenteRegistro.boton,
        ),
        corrida(
          id: 'i2',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 7, 7, 10, 20),
          fuente: FuenteRegistro.boton,
        ),
        corrida(
          id: 'i3',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 7, 7, 10, 40),
          fuente: FuenteRegistro.boton,
        ),
      ];

      final prediction =
          service.predecirRuta(Ruta.barreal, corridas, now: now)!;

      expect(
        minuteDiff(prediction.horaEstimada, DateTime(2026, 7, 7, 11, 0)),
        lessThanOrEqualTo(5),
      );
      expect(prediction.confianzaPorcentaje, greaterThanOrEqualTo(55));
      expect(prediction.mensajeContexto, contains('Intervalo estable hoy'));
    });

    test('button source has higher priority in typical time', () {
      final now = DateTime(2026, 7, 7, 9, 30);
      final corridas = [
        corrida(
          id: 'm1',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 6, 10, 11, 30),
          fuente: FuenteRegistro.referido,
        ),
        corrida(
          id: 'm2',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 6, 17, 11, 20),
          fuente: FuenteRegistro.manual,
        ),
        corrida(
          id: 'b1',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 6, 24, 10, 40),
          fuente: FuenteRegistro.boton,
        ),
        corrida(
          id: 'b2',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 7, 1, 10, 42),
          fuente: FuenteRegistro.boton,
        ),
      ];

      final prediction =
          service.predecirRuta(Ruta.barreal, corridas, now: now)!;

      expect(
        minuteDiff(prediction.horaEstimada, DateTime(2026, 7, 7, 10, 41)),
        lessThanOrEqualTo(10),
      );
      expect(prediction.mensajeContexto, contains('prioridad boton'));
    });

    test('fusion favors intraday interval when corrida happened today', () {
      final now = DateTime(2026, 7, 7, 10, 45);
      final corridas = [
        corrida(
          id: 'h1',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 6, 10, 14, 30),
        ),
        corrida(
          id: 'h2',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 6, 17, 14, 35),
        ),
        corrida(
          id: 'h3',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 6, 24, 14, 40),
        ),
        corrida(
          id: 'today1',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 7, 7, 10, 0),
          fuente: FuenteRegistro.boton,
        ),
        corrida(
          id: 'today2',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 7, 7, 10, 20),
          fuente: FuenteRegistro.boton,
        ),
        corrida(
          id: 'today3',
          ruta: Ruta.barreal,
          horaRegistrada: DateTime(2026, 7, 7, 10, 40),
          fuente: FuenteRegistro.boton,
        ),
      ];

      final prediction =
          service.predecirRuta(Ruta.barreal, corridas, now: now)!;

      expect(
        minuteDiff(prediction.horaEstimada, DateTime(2026, 7, 7, 11, 0)),
        lessThan(
          minuteDiff(prediction.horaEstimada, DateTime(2026, 7, 7, 14, 40)),
        ),
      );
    });

    test('seed json produces predictions for both routes', () async {
      final jsonStr = await rootBundle.loadString('assets/seed/corridas.json');
      final list = jsonDecode(jsonStr) as List<dynamic>;
      final corridas = <Corrida>[];

      for (final item in list) {
        final map = item as Map<String, dynamic>;
        final fecha = DateTime.parse(map['fecha'] as String);
        final horaParts = (map['hora_registrada'] as String).split(':');
        final horaRegistrada = DateTime(
          fecha.year,
          fecha.month,
          fecha.day,
          int.parse(horaParts[0]),
          int.parse(horaParts[1]),
          horaParts.length > 2 ? int.parse(horaParts[2]) : 0,
        );

        corridas.add(
          corrida(
            id: '${map['fecha']}${map['hora_registrada']}',
            ruta: Ruta.fromDb(map['ruta'] as String),
            horaRegistrada: horaRegistrada,
            fuente: FuenteRegistro.fromDb(map['fuente'] as String),
          ),
        );
      }

      final now = DateTime(2026, 7, 7, 9, 0);
      final barreal =
          service.predecirRuta(Ruta.barreal, corridas, now: now);
      final santaElena =
          service.predecirRuta(Ruta.santaElena, corridas, now: now);

      expect(barreal, isNotNull);
      expect(santaElena, isNotNull);
    });
  });
}
