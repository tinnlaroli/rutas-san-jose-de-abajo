import 'package:flutter/material.dart';
import 'package:full_svg_flutter/full_svg_flutter.dart';

/// Reproduce la animacion SMIL de [assets/Bus.svg] (autobus en movimiento).
class BusAnimatedLoader extends StatelessWidget {
  const BusAnimatedLoader({
    super.key,
    this.size = 320,
    this.controller,
  });

  final double size;
  final AnimatedSvgController? controller;

  @override
  Widget build(BuildContext context) {
    if (controller != null) {
      return AnimatedSvgPicture.asset(
        'assets/Bus.svg',
        controller: controller,
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    }

    return FSvgPicture.asset(
      'assets/Bus.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
