import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/constants.dart';
import '../../domain/models/ruta.dart';
import 'pressable_scale.dart';

class RutaButtons extends StatefulWidget {
  const RutaButtons({
    super.key,
    required this.onRutaTap,
  });

  final Future<void> Function(Ruta ruta) onRutaTap;

  @override
  State<RutaButtons> createState() => _RutaButtonsState();
}

class _RutaButtonsState extends State<RutaButtons> {
  Ruta? _loading;

  Future<void> _handleTap(Ruta ruta) async {
    if (_loading != null) return;
    setState(() => _loading = ruta);
    try {
      await widget.onRutaTap(ruta);
    } finally {
      if (mounted) setState(() => _loading = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'REGISTRAR AHORA',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _RutaButton(
                label: 'Barreal',
                icon: PhosphorIconsRegular.bus,
                background: colorBarrealSoft,
                foreground: colorBarreal,
                loading: _loading == Ruta.barreal,
                onTap: () => _handleTap(Ruta.barreal),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _RutaButton(
                label: 'Santa Elena',
                icon: PhosphorIconsRegular.bus,
                background: colorSantaElenaSoft,
                foreground: colorSantaElena,
                loading: _loading == Ruta.santaElena,
                onTap: () => _handleTap(Ruta.santaElena),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RutaButton extends StatelessWidget {
  const _RutaButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.loading,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(radiusMd),
          border: Border.all(
            color: foreground.withValues(alpha: loading ? 0.5 : 0.25),
          ),
        ),
        child: Column(
          children: [
            if (loading)
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            else
              Icon(icon, size: 24, color: foreground),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colorTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
