import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../domain/models/corrida.dart';
import '../../domain/models/ruta.dart';
import 'pressable_scale.dart';

class HeatmapChart extends StatelessWidget {
  const HeatmapChart({
    super.key,
    required this.corridas,
    required this.ruta,
    this.onCellTap,
  });

  final List<Corrida> corridas;
  final Ruta? ruta;
  final void Function(int weekday, int hour)? onCellTap;

  static const int _startHour = 6;
  static const int _hourCount = 15;

  Color get _activeColor {
    if (ruta == Ruta.barreal) return colorBarreal;
    if (ruta == Ruta.santaElena) return colorSantaElena;
    return colorAccent;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = ruta == null
        ? corridas
        : corridas.where((item) => item.ruta == ruta).toList();
    final counts = <String, int>{};
    var maxCount = 1;

    for (final corrida in filtered) {
      final key = '${corrida.diaSemana}-${corrida.horaRegistrada.hour}';
      final count = (counts[key] ?? 0) + 1;
      counts[key] = count;
      if (count > maxCount) {
        maxCount = count;
      }
    }

    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorTextSecondary,
          fontSize: 10,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(width: 28),
                  ...List.generate(_hourCount, (hourOffset) {
                    final hour = _startHour + hourOffset;
                    final showLabel = hourOffset.isEven;
                    return SizedBox(
                      width: 24,
                      child: Text(
                        showLabel ? '${hour}h' : '',
                        style: labelStyle,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 4),
              ...List.generate(7, (weekdayIndex) {
                final weekday = weekdayIndex + 1;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          _weekdayLabel(weekday),
                          style: labelStyle,
                        ),
                      ),
                      ...List.generate(_hourCount, (hourOffset) {
                        final hour = _startHour + hourOffset;
                        final count = counts['$weekday-$hour'] ?? 0;
                        final intensity = count / maxCount;
                        final color = count == 0
                            ? colorBorder.withValues(alpha: 0.5)
                            : Color.lerp(
                                _activeColor.withValues(alpha: 0.15),
                                _activeColor,
                                intensity,
                              );

                        return PressableScale(
                          scale: 0.9,
                          onTap: onCellTap == null
                              ? null
                              : () => onCellTap!(weekday, hour),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                              border: count > 0
                                  ? null
                                  : Border.all(
                                      color: colorBorder.withValues(alpha: 0.6),
                                    ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Filas: dias de la semana (L-D). Columnas: hora del dia (6:00 a 20:00).',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _LegendDot(color: _activeColor.withValues(alpha: 0.2)),
            const SizedBox(width: 4),
            Text('Poco', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(width: 12),
            _LegendDot(color: _activeColor),
            const SizedBox(width: 4),
            Text('Frecuente', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    );
  }

  String _weekdayLabel(int weekday) {
    return const {
      1: 'L',
      2: 'M',
      3: 'X',
      4: 'J',
      5: 'V',
      6: 'S',
      7: 'D',
    }[weekday]!;
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
