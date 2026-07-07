import 'package:flutter/material.dart';
import 'package:full_svg_flutter/full_svg_flutter.dart';

import '../../../core/constants.dart';
import '../../widgets/bus_animated_loader.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onComplete,
    this.bootstrap,
  });

  final VoidCallback onComplete;
  final Future<void>? bootstrap;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _minDisplayDuration = Duration(milliseconds: 4200);

  late final AnimationController _fadeController;
  late final Animation<double> _fade;
  late final AnimatedSvgController _busController;

  @override
  void initState() {
    super.initState();
    _busController = AnimatedSvgController();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fade = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _fadeController.forward();
    _runSplash();
  }

  Future<void> _runSplash() async {
    final bootstrap = (widget.bootstrap ?? Future<void>.value())
        .timeout(const Duration(seconds: 12), onTimeout: () {});
    await Future.wait<void>([
      Future<void>.delayed(_minDisplayDuration),
      bootstrap,
    ]);
    if (!mounted) return;
    await _fadeController.reverse();
    if (mounted) widget.onComplete();
  }

  @override
  void dispose() {
    _busController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final loaderSize = (width * 0.9).clamp(280.0, 380.0);

    return Scaffold(
      backgroundColor: colorCanvas,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: BusAnimatedLoader(
            size: loaderSize,
            controller: _busController,
          ),
        ),
      ),
    );
  }
}
