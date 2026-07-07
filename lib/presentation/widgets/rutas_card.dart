import 'package:flutter/material.dart';

import '../../core/constants.dart';

class RutasCard extends StatelessWidget {
  const RutasCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.accentBorder = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool accentBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: colorSurface,
        borderRadius: BorderRadius.circular(radiusMd),
        border: Border.all(
          color: accentBorder ? colorAccent.withValues(alpha: 0.4) : colorBorder,
        ),
      ),
      child: child,
    );
  }
}
