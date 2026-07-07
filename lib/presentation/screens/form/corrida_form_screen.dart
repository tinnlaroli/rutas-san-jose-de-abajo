import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/constants.dart';
import '../../../domain/models/fuente_registro.dart';
import '../../../domain/models/ruta.dart';
import '../../providers/corrida_providers.dart';
import '../../widgets/minimal_app_bar.dart';
import '../../widgets/pressable_scale.dart';
import '../../widgets/rutas_card.dart';

class CorridaFormScreen extends ConsumerStatefulWidget {
  const CorridaFormScreen({
    super.key,
    this.corridaId,
  });

  final String? corridaId;

  @override
  ConsumerState<CorridaFormScreen> createState() => _CorridaFormScreenState();
}

class _CorridaFormScreenState extends ConsumerState<CorridaFormScreen> {
  Ruta _ruta = Ruta.barreal;
  FuenteRegistro _fuente = FuenteRegistro.manual;
  late DateTime _selectedDateTime;
  bool _initialized = false;
  bool _saving = false;
  String? _activeShortcut;

  @override
  void initState() {
    super.initState();
    _selectedDateTime = DateTime.now();
  }

  Color get _routeColor =>
      _ruta == Ruta.barreal ? colorBarreal : colorSantaElena;

  Color get _routeSoft =>
      _ruta == Ruta.barreal ? colorBarrealSoft : colorSantaElenaSoft;

  @override
  Widget build(BuildContext context) {
    final existingAsync = widget.corridaId == null
        ? const AsyncValue.data(null)
        : ref.watch(_corridaByIdProvider(widget.corridaId!));

    return Scaffold(
      appBar: const MinimalAppBar(),
      body: existingAsync.when(
        data: (corrida) {
          if (!_initialized && corrida != null) {
            _ruta = corrida.ruta;
            _fuente = corrida.fuente;
            _selectedDateTime = corrida.horaRegistrada;
            _initialized = true;
          }

          final previewFormatter = DateFormat('EEE dd MMM yyyy, HH:mm', 'es');

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _routeSoft,
                  borderRadius: BorderRadius.circular(radiusMd),
                  border: Border.all(color: _routeColor.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.corridaId == null
                          ? 'VAS A REGISTRAR'
                          : 'VAS A ACTUALIZAR',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _ruta.etiqueta,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: _routeColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      previewFormatter.format(_selectedDateTime),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorTextPrimary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fuente: ${_fuente.name}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (_activeShortcut != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorAccentSoft,
                          borderRadius: BorderRadius.circular(radiusSm),
                        ),
                        child: Text(
                          'Atajo: $_activeShortcut',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorTextPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              RutasCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RUTA',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _RouteOption(
                            label: 'Barreal',
                            color: colorBarreal,
                            soft: colorBarrealSoft,
                            selected: _ruta == Ruta.barreal,
                            onTap: () => setState(() {
                              _ruta = Ruta.barreal;
                              _activeShortcut = null;
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _RouteOption(
                            label: 'Santa Elena',
                            color: colorSantaElena,
                            soft: colorSantaElenaSoft,
                            selected: _ruta == Ruta.santaElena,
                            onTap: () => setState(() {
                              _ruta = Ruta.santaElena;
                              _activeShortcut = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<FuenteRegistro>(
                      initialValue: _fuente,
                      decoration: const InputDecoration(labelText: 'Fuente'),
                      items: FuenteRegistro.values
                          .map(
                            (fuente) => DropdownMenuItem(
                              value: fuente,
                              child: Text(fuente.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _fuente = value;
                            _activeShortcut = null;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              RutasCard(
                child: Column(
                  children: [
                    _DateTimeRow(
                      icon: PhosphorIconsRegular.calendarBlank,
                      title: 'Fecha',
                      value: DateFormat('EEE dd MMM yyyy', 'es')
                          .format(_selectedDateTime),
                      onTap: _pickDate,
                    ),
                    const Divider(height: 24),
                    _DateTimeRow(
                      icon: PhosphorIconsRegular.clock,
                      title: 'Hora',
                      value: DateFormat('HH:mm').format(_selectedDateTime),
                      onTap: _pickTime,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'ATAJOS',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ShortcutChip(
                    label: 'En este momento',
                    active: _activeShortcut == 'En este momento',
                    onTap: () => setState(() {
                      _selectedDateTime = DateTime.now();
                      _activeShortcut = 'En este momento';
                    }),
                  ),
                  _ShortcutChip(
                    label: 'Hace 5 min',
                    active: _activeShortcut == 'Hace 5 min',
                    onTap: () => setState(() {
                      _selectedDateTime =
                          DateTime.now().subtract(const Duration(minutes: 5));
                      _activeShortcut = 'Hace 5 min';
                    }),
                  ),
                  _ShortcutChip(
                    label: 'Hace 15 min',
                    active: _activeShortcut == 'Hace 15 min',
                    onTap: () => setState(() {
                      _selectedDateTime =
                          DateTime.now().subtract(const Duration(minutes: 15));
                      _activeShortcut = 'Hace 15 min';
                    }),
                  ),
                  _ShortcutChip(
                    label: 'Ayer',
                    active: _activeShortcut == 'Ayer',
                    onTap: () => setState(() {
                      _selectedDateTime =
                          _selectedDateTime.subtract(const Duration(days: 1));
                      _activeShortcut = 'Ayer';
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              PressableScale(
                onTap: _saving ? null : () => _submit(corridaId: widget.corridaId),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: colorTextPrimary,
                    borderRadius: BorderRadius.circular(radiusSm),
                  ),
                  alignment: Alignment.center,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorSurface,
                          ),
                        )
                      : Text(
                          'Guardar',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: colorSurface,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                ),
              ),
            ],
          );
        },
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: colorAccent,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
        _activeShortcut = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: colorAccent,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          picked.hour,
          picked.minute,
        );
        _activeShortcut = null;
      });
    }
  }

  Future<void> _submit({String? corridaId}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final formatter = DateFormat('EEE dd MMM, HH:mm', 'es');
        return AlertDialog(
          title: Text(corridaId == null ? 'Confirmar registro' : 'Confirmar cambios'),
          content: Text(
            'Registrar ${_ruta.etiqueta} el ${formatter.format(_selectedDateTime)}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);
    try {
      final repo = ref.read(corridaRepositoryProvider);
      if (corridaId == null) {
        await repo.crearManual(
          ruta: _ruta,
          fechaHora: _selectedDateTime,
          fuente: _fuente,
        );
      } else {
        final current = await repo.obtenerPorId(corridaId);
        if (current != null) {
          await repo.actualizar(
            current.copyWith(
              ruta: _ruta,
              fuente: _fuente,
              horaRegistrada: _selectedDateTime,
              fecha: DateTime(
                _selectedDateTime.year,
                _selectedDateTime.month,
                _selectedDateTime.day,
              ),
              diaSemana: _selectedDateTime.weekday,
            ),
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              corridaId == null
                  ? 'Corrida registrada correctamente'
                  : 'Corrida actualizada correctamente',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _RouteOption extends StatelessWidget {
  const _RouteOption({
    required this.label,
    required this.color,
    required this.soft,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Color soft;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? soft : colorSurface,
          borderRadius: BorderRadius.circular(radiusSm),
          border: Border.all(
            color: selected ? color : colorBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: selected ? color : colorTextSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}

class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorAccentSoft,
              borderRadius: BorderRadius.circular(radiusSm),
            ),
            child: Icon(icon, size: 20, color: colorTextPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colorTextPrimary,
                      ),
                ),
              ],
            ),
          ),
          Icon(
            PhosphorIconsRegular.caretRight,
            size: 16,
            color: colorTextMuted,
          ),
        ],
      ),
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  const _ShortcutChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? colorAccentSoft : colorSurface,
          borderRadius: BorderRadius.circular(radiusSm),
          border: Border.all(
            color: active ? colorAccent : colorBorder,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active) ...[
              const Icon(
                PhosphorIconsRegular.check,
                size: 14,
                color: colorTextPrimary,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorTextPrimary,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

final _corridaByIdProvider = FutureProvider.family((ref, String id) {
  return ref.watch(corridaRepositoryProvider).obtenerPorId(id);
});
