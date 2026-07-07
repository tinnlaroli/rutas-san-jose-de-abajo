import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/constants.dart';
import '../../../domain/models/corrida.dart';
import '../../../domain/models/ruta.dart';
import '../../providers/corrida_providers.dart';
import '../../widgets/heatmap_chart.dart';
import '../../widgets/minimal_app_bar.dart';
import '../../widgets/pressable_scale.dart';
import '../../widgets/rutas_card.dart';
import '../../widgets/staggered_fade_in.dart';

class HistorialScreen extends ConsumerStatefulWidget {
  const HistorialScreen({super.key});

  @override
  ConsumerState<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends ConsumerState<HistorialScreen> {
  bool _showChart = false;
  bool _selectionMode = false;
  final Set<String> _selectedIds = {};

  void _exitSelectionMode() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  void _enterSelectionMode(String id) {
    setState(() {
      _selectionMode = true;
      _selectedIds
        ..clear()
        ..add(id);
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) {
          _selectionMode = false;
        }
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final count = _selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar $count corrida${count > 1 ? 's' : ''}?'),
        content: const Text('Esta accion no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final repo = ref.read(corridaRepositoryProvider);
    for (final id in _selectedIds) {
      await repo.eliminar(id);
    }
    _exitSelectionMode();
  }

  void _editSelected() {
    if (_selectedIds.length != 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una sola corrida para editar'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final id = _selectedIds.first;
    _exitSelectionMode();
    context.push('/historial/$id/editar');
  }

  @override
  Widget build(BuildContext context) {
    final corridasAsync = ref.watch(corridasStreamProvider);
    final formatter = DateFormat('EEE dd MMM HH:mm', 'es');

    return Scaffold(
      appBar: MinimalAppBar(
        leading: _selectionMode
            ? IconButton(
                onPressed: _exitSelectionMode,
                icon: const Icon(PhosphorIconsRegular.x),
              )
            : null,
        actions: [
          if (_selectionMode) ...[
            if (_selectedIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Center(
                  child: Text(
                    '${_selectedIds.length}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            IconButton(
              onPressed: _selectedIds.isEmpty ? null : _editSelected,
              icon: const Icon(PhosphorIconsRegular.pencilSimple),
              tooltip: 'Editar',
            ),
            IconButton(
              onPressed: _selectedIds.isEmpty ? null : _deleteSelected,
              icon: const Icon(PhosphorIconsRegular.trash),
              tooltip: 'Eliminar',
            ),
          ] else
            PressableScale(
              onTap: () => setState(() => _showChart = !_showChart),
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  _showChart
                      ? PhosphorIconsRegular.listBullets
                      : PhosphorIconsRegular.squaresFour,
                  size: 22,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: _selectionMode
          ? null
          : FloatingActionButton(
              onPressed: () => context.push('/historial/nueva'),
              child: const Icon(PhosphorIconsRegular.plus, size: 24),
            ),
      body: corridasAsync.when(
        data: (corridas) {
          if (corridas.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      PhosphorIconsRegular.bus,
                      size: 48,
                      color: colorTextMuted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Sin corridas aun',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Usa los botones de la pantalla principal o agrega una manualmente.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          if (_showChart) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'MAPA DE CALOR',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 12),
                RutasCard(
                  child: HeatmapChart(
                    corridas: corridas,
                    ruta: null,
                    onCellTap: (weekday, hour) => context.push(
                      '/historial/nueva',
                      extra: {'weekday': weekday, 'hour': hour},
                    ),
                  ),
                ),
              ],
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            itemCount: corridas.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final corrida = corridas[index];
              return StaggeredFadeIn(
                index: index.clamp(0, 8),
                child: _CorridaListItem(
                  corrida: corrida,
                  formatter: formatter,
                  selectionMode: _selectionMode,
                  selected: _selectedIds.contains(corrida.id),
                  showEditIcon: _selectionMode &&
                      _selectedIds.length == 1 &&
                      _selectedIds.contains(corrida.id),
                  onLongPress: () => _enterSelectionMode(corrida.id),
                  onTap: _selectionMode
                      ? () => _toggleSelection(corrida.id)
                      : null,
                  onDelete: () async {
                    await ref
                        .read(corridaRepositoryProvider)
                        .eliminar(corrida.id);
                  },
                ),
              );
            },
          );
        },
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _CorridaListItem extends StatelessWidget {
  const _CorridaListItem({
    required this.corrida,
    required this.formatter,
    required this.selectionMode,
    required this.selected,
    required this.showEditIcon,
    required this.onLongPress,
    required this.onDelete,
    this.onTap,
  });

  final Corrida corrida;
  final DateFormat formatter;
  final bool selectionMode;
  final bool selected;
  final bool showEditIcon;
  final VoidCallback onLongPress;
  final VoidCallback? onTap;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final routeColor =
        corrida.ruta == Ruta.barreal ? colorBarreal : colorSantaElena;
    final routeSoft = corrida.ruta == Ruta.barreal
        ? colorBarrealSoft
        : colorSantaElenaSoft;

    final content = GestureDetector(
      onLongPress: onLongPress,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? colorAccentSoft.withValues(alpha: 0.5) : null,
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        child: Row(
          children: [
            if (selectionMode) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: selected ? colorAccent : colorSurface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: selected ? colorAccent : colorBorder,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(
                        PhosphorIconsRegular.check,
                        size: 14,
                        color: colorTextPrimary,
                      )
                    : null,
              ),
            ],
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: routeColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: routeSoft,
                      borderRadius: BorderRadius.circular(radiusSm),
                    ),
                    child: Text(
                      corrida.ruta.etiqueta,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: routeColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatter.format(corrida.horaRegistrada),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorTextPrimary,
                        ),
                  ),
                  Text(
                    'Fuente: ${corrida.fuente.name}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (showEditIcon)
              Icon(
                PhosphorIconsRegular.pencilSimple,
                size: 20,
                color: colorTextSecondary,
              ),
          ],
        ),
      ),
    );

    if (selectionMode) return content;

    return Dismissible(
      key: ValueKey(corrida.id),
      direction: DismissDirection.horizontal,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: colorAccentSoft,
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        child: const Icon(
          PhosphorIconsRegular.pencilSimple,
          color: colorTextPrimary,
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFDEBEC),
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        child: const Icon(
          PhosphorIconsRegular.trash,
          color: Color(0xFF9F2F2D),
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          context.push('/historial/${corrida.id}/editar');
          return false;
        }
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Eliminar corrida?'),
            content: const Text('Esta accion no se puede deshacer.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: content,
    );
  }
}
