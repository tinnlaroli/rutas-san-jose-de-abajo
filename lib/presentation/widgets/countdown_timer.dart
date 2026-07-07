import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants.dart';

class CountdownTimer extends StatefulWidget {
  const CountdownTimer({
    super.key,
    required this.target,
  });

  final DateTime target;

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer>
    with SingleTickerProviderStateMixin {
  late Timer _timer;
  late Duration _remaining;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _remaining = widget.target.difference(DateTime.now());
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remaining = widget.target.difference(DateTime.now());
      });
    });
  }

  @override
  void didUpdateWidget(covariant CountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _remaining = widget.target.difference(DateTime.now());
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining.inSeconds <= 0) {
      return Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: colorAccent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Pasando ahora',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorAccent,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      );
    }

    final hours = _remaining.inHours;
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);

    final display = [
      if (hours > 0) _pad(hours),
      _pad(minutes),
      _pad(seconds),
    ].join(':');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FALTA',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 4),
        FadeTransition(
          opacity: Tween<double>(begin: 0.85, end: 1).animate(_pulse),
          child: Text(
            display,
            style: GoogleFonts.dmMono(
              fontSize: 44,
              fontWeight: FontWeight.w500,
              letterSpacing: -2,
              color: colorTextPrimary,
              height: 1,
            ),
          ),
        ),
      ],
    );
  }

  String _pad(int value) => value.toString().padLeft(2, '0');
}
