import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/constants.dart';
import '../../../presentation/providers/corrida_providers.dart';
import '../../../presentation/providers/prediction_providers.dart';
import '../../widgets/minimal_app_bar.dart';
import '../../widgets/nav_row.dart';
import '../../widgets/prediccion_card.dart';
import '../../widgets/pressable_scale.dart';
import '../../widgets/ruta_buttons.dart';
import '../../widgets/staggered_fade_in.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prediccion = ref.watch(proximaCorridaProvider);
    final corridasAsync = ref.watch(corridasStreamProvider);
    final whatsapp = ref.watch(whatsappServiceProvider);

    return Scaffold(
      appBar: const MinimalAppBar(automaticallyImplyLeading: false),
      body: SafeArea(
        child: corridasAsync.when(
          data: (corridas) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              StaggeredFadeIn(
                index: 0,
                child: PrediccionCard(
                  prediccion: prediccion,
                  secondaryPredictions: ref.watch(prediccionesPorRutaProvider),
                  onShare: prediccion == null
                      ? null
                      : () => whatsapp.compartirPrediccion(prediccion),
                ),
              ),
              const SizedBox(height: 24),
              StaggeredFadeIn(
                index: 1,
                child: RutaButtons(
                  onRutaTap: (ruta) async {
                    await ref.read(corridaRepositoryProvider).registrarDesdeBoton(ruta);
                  },
                ),
              ),
              const SizedBox(height: 20),
              StaggeredFadeIn(
                index: 2,
                child: Center(
                  child: PressableScale(
                    onTap: () => context.push('/historial/nueva'),
                    child: Text(
                      '¿Pasó y no lo registraste?\n\nAgregar manualmente',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorTextPrimary,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              StaggeredFadeIn(
                index: 3,
                child: NavRow(
                  title: 'Historial',
                  subtitle: '${corridas.length} corridas registradas',
                  icon: PhosphorIconsRegular.clockCounterClockwise,
                  onTap: () => context.push('/historial'),
                ),
              ),
              StaggeredFadeIn(
                index: 4,
                child: NavRow(
                  title: 'Patron semanal',
                  subtitle: 'Mapa de calor por dia y hora',
                  icon: PhosphorIconsRegular.chartBar,
                  onTap: () => context.push('/grafica'),
                ),
              ),
            ],
          ),
          error: (error, stackTrace) => Center(child: Text('Error: $error')),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
