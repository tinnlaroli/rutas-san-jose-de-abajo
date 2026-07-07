import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/constants.dart';
import '../../domain/models/prediccion.dart';
import '../../domain/models/ruta.dart';
import 'countdown_timer.dart';
import 'pressable_scale.dart';
import 'rutas_card.dart';

class PrediccionCard extends StatelessWidget {
  const PrediccionCard({
    super.key,
    required this.prediccion,
    required this.secondaryPredictions,
    this.onShare,
  });

  final Prediccion? prediccion;
  final List<Prediccion> secondaryPredictions;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    if (prediccion == null) {
      return RutasCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sin prediccion aun',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Registra algunas corridas con los botones de abajo para ver la proxima estimacion.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    final formatter = DateFormat('HH:mm');
    final routeColor = _routeColor(prediccion!.ruta);

    return RutasCard(
      accentBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SIGUIENTE CORRIDA',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _routeSoftColor(prediccion!.ruta),
                        borderRadius: BorderRadius.circular(radiusSm),
                      ),
                      child: Text(
                        prediccion!.ruta.etiqueta,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: routeColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CountdownTimer(target: prediccion!.horaEstimada),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '~${formatter.format(prediccion!.horaEstimada)}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '+/-${prediccion!.margenMinutos} min',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _ConfidenceBar(value: prediccion!.confianzaPorcentaje / 100),
              const SizedBox(width: 12),
              Text(
                '${prediccion!.confianzaPorcentaje}%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(width: 4),
              Text(
                'confianza',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          if (prediccion!.mensajeContexto.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              prediccion!.mensajeContexto,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (secondaryPredictions.length > 1) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(),
            ),
            Text(
              'OTRAS RUTAS',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 8),
            ...secondaryPredictions
                .where((item) => item.ruta != prediccion!.ruta)
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _routeColor(item.ruta),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${item.ruta.etiqueta}: ~${formatter.format(item.horaEstimada)}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colorTextPrimary,
                              ),
                        ),
                        const Spacer(),
                        Text(
                          '${item.confianzaPorcentaje}%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
          ],
          if (onShare != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            PressableScale(
              onTap: onShare,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    PhosphorIconsRegular.shareNetwork,
                    size: 18,
                    color: colorTextSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Compartir prediccion',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorTextSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _routeColor(Ruta ruta) {
    return switch (ruta) {
      Ruta.barreal => colorBarreal,
      Ruta.santaElena => colorSantaElena,
    };
  }

  Color _routeSoftColor(Ruta ruta) {
    return switch (ruta) {
      Ruta.barreal => colorBarrealSoft,
      Ruta.santaElena => colorSantaElenaSoft,
    };
  }
}

class _ConfidenceBar extends StatelessWidget {
  const _ConfidenceBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 6,
          child: Stack(
            children: [
              Container(color: colorBorder),
              FractionallySizedBox(
                widthFactor: value.clamp(0, 1),
                child: Container(
                  decoration: const BoxDecoration(
                    color: colorAccent,
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
