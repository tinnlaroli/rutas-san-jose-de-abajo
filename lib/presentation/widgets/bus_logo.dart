import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BusLogo extends StatelessWidget {
  const BusLogo({
    super.key,
    this.size = 96,
    this.animated = false,
  });

  final double size;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final logo = SvgPicture.asset(
      'assets/bus_icon.svg',
      width: size,
      height: size,
    );

    if (!animated) return logo;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeInOut,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      onEnd: () {},
      child: logo,
    );
  }
}
