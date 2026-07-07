import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../domain/models/ruta.dart';
import '../../providers/corrida_providers.dart';
import '../../widgets/heatmap_chart.dart';
import '../../widgets/minimal_app_bar.dart';
import '../../widgets/pressable_scale.dart';
import '../../widgets/rutas_card.dart';
import '../../widgets/staggered_fade_in.dart';

class GraficaScreen extends ConsumerStatefulWidget {
  const GraficaScreen({super.key});

  @override
  ConsumerState<GraficaScreen> createState() => _GraficaScreenState();
}

class _GraficaScreenState extends ConsumerState<GraficaScreen> {
  Ruta? _ruta;

  @override
  Widget build(BuildContext context) {
    final corridasAsync = ref.watch(corridasStreamProvider);
    return Scaffold(
      appBar: const MinimalAppBar(),
      body: corridasAsync.when(
        data: (corridas) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            StaggeredFadeIn(
              index: 0,
              child: Text(
                'FILTRAR RUTA',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            const SizedBox(height: 10),
            StaggeredFadeIn(
              index: 1,
              child: _RouteFilterBar(
                selected: _ruta,
                onChanged: (ruta) => setState(() => _ruta = ruta),
              ),
            ),
            const SizedBox(height: 24),
            StaggeredFadeIn(
              index: 2,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: const Cubic(0.16, 1, 0.3, 1),
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.04),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: RutasCard(
                  key: ValueKey(_ruta?.name ?? 'ambas'),
                  child: HeatmapChart(corridas: corridas, ruta: _ruta),
                ),
              ),
            ),
          ],
        ),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _RouteFilterBar extends StatelessWidget {
  const _RouteFilterBar({
    required this.selected,
    required this.onChanged,
  });

  final Ruta? selected;
  final ValueChanged<Ruta?> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tabWidth = (constraints.maxWidth - 16) / 3;
        final index = selected == null
            ? 0
            : selected == Ruta.barreal
                ? 1
                : 2;

        return Container(
          height: 44,
          decoration: BoxDecoration(
            color: colorBorder.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(radiusSm),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 320),
                curve: const Cubic(0.16, 1, 0.3, 1),
                left: 4 + index * (tabWidth + 4),
                top: 4,
                width: tabWidth,
                height: 36,
                child: Container(
                  decoration: BoxDecoration(
                    color: colorSurface,
                    borderRadius: BorderRadius.circular(radiusSm - 2),
                    border: Border.all(color: colorBorder),
                  ),
                ),
              ),
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        _Tab(
                          width: tabWidth,
                          label: 'Ambas',
                          color: colorAccent,
                          selected: selected == null,
                          onTap: () => onChanged(null),
                        ),
                        const SizedBox(width: 4),
                        _Tab(
                          width: tabWidth,
                          label: 'Barreal',
                          color: colorBarreal,
                          selected: selected == Ruta.barreal,
                          onTap: () => onChanged(Ruta.barreal),
                        ),
                        const SizedBox(width: 4),
                        _Tab(
                          width: tabWidth,
                          label: 'Santa Elena',
                          color: colorSantaElena,
                          selected: selected == Ruta.santaElena,
                          onTap: () => onChanged(Ruta.santaElena),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.width,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final double width;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: 44,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: selected ? color : colorTextSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
            child: Text(label, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
