import 'dart:math';

import 'package:flutter/material.dart';

class PremiumAudioBackground extends StatelessWidget {
  const PremiumAudioBackground({
    required this.animation,
    super.key,
    this.child,
  });

  final Animation<double> animation;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _AudioFlowPainter(
            progress: animation.value,
            primary: scheme.primary,
            secondary: scheme.tertiary,
            surface: scheme.surface,
          ),
          child: child ?? const SizedBox.expand(),
        );
      },
    );
  }
}

class _AudioFlowPainter extends CustomPainter {
  _AudioFlowPainter({
    required this.progress,
    required this.primary,
    required this.secondary,
    required this.surface,
  });

  final double progress;
  final Color primary;
  final Color secondary;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.78, size.height * 0.2);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    for (var i = 0; i < 4; i++) {
      final phase = (progress + (i * 0.23)) % 1;
      ringPaint.color = Color.lerp(
        primary,
        secondary,
        phase,
      )!.withValues(alpha: 0.24 - (i * 0.04));
      canvas.drawCircle(center, 42 + (phase * 170), ringPaint);
    }

    final orbPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [primary.withValues(alpha: 0.28), Colors.transparent],
          ).createShader(
            Rect.fromCircle(
              center: const Offset(0, 0),
              radius: size.longestSide,
            ),
          );

    canvas.save();
    canvas.translate(size.width * 0.7, size.height * 0.1);
    canvas.drawCircle(
      Offset(22 * sin(progress * pi * 2), 14 * cos(progress * pi * 2)),
      120,
      orbPaint,
    );
    canvas.restore();

    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final path = Path();
      final yBase = size.height * (0.72 + (i * 0.06));
      path.moveTo(0, yBase);
      for (double x = 0; x <= size.width; x += 10) {
        final y = yBase + sin((x / 85) + (progress * pi * 2) + i) * (8 + i * 2);
        path.lineTo(x, y);
      }
      wavePaint
        ..strokeWidth = 1.5 + i
        ..color = Color.lerp(
          primary,
          surface,
          i / 3,
        )!.withValues(alpha: 0.35 - (i * 0.07));
      canvas.drawPath(path, wavePaint);
    }

    final dotPaint = Paint()..color = secondary.withValues(alpha: 0.32);
    for (var i = 0; i < 18; i++) {
      final dx = (i * size.width / 18) + (10 * sin(progress * pi * 2 + i));
      final dy = size.height * 0.35 + (26 * sin((i / 3) + progress * pi * 2));
      canvas.drawCircle(Offset(dx, dy), 1.5 + (i % 3), dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AudioFlowPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary ||
        oldDelegate.surface != surface;
  }
}
