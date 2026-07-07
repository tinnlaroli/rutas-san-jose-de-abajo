import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants.dart';

/// Splash loader con autobus visible en movimiento (animacion Flutter pura).
///
/// [assets/Bus.svg] usa SMIL y no se reproduce con flutter_svg; aqui usamos
/// [assets/bus_icon.svg] con trayectoria y rebote simulando el recorrido.
class BusAnimatedLoader extends StatefulWidget {
  const BusAnimatedLoader({
    super.key,
    this.size = 320,
  });

  final double size;

  @override
  State<BusAnimatedLoader> createState() => _BusAnimatedLoaderState();
}

class _BusAnimatedLoaderState extends State<BusAnimatedLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drive;

  @override
  void initState() {
    super.initState();
    _drive = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _drive.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final busSize = size * 0.62;

    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _drive,
        builder: (context, _) {
          final t = _drive.value;
          final phase = (math.sin(t * math.pi * 2) + 1) / 2;
          final eased = Curves.easeInOut.transform(phase);
          final busX = lerpDouble(-size * 0.22, size * 0.22, eased)!;
          final bounceY = math.sin(t * math.pi * 10) * 2.5;
          final tilt = math.sin(t * math.pi * 6) * 0.015;

          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: size * 0.82,
                height: size * 0.82,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorAccentSoft,
                ),
              ),
              Positioned(
                bottom: size * 0.24,
                left: size * 0.12,
                right: size * 0.12,
                child: Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: colorSantaElena.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(busX, bounceY - size * 0.04),
                child: Transform.rotate(
                  angle: tilt,
                  child: SvgPicture.asset(
                    'assets/bus_icon.svg',
                    width: busSize,
                    height: busSize,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
