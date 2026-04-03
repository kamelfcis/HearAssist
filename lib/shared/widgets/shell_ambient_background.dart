import 'dart:math';

import 'package:flutter/material.dart';

/// Full-screen animated mesh, orbs, and waves (splash / login aesthetic) for
/// shell routes behind transparent scaffolds.
class ShellAmbientBackground extends StatelessWidget {
  const ShellAmbientBackground({
    required this.animation,
    super.key,
  });

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return RepaintBoundary(
          child: CustomPaint(
            painter: _ShellAmbientPainter(
              progress: animation.value,
              primary: scheme.primary,
              secondary: scheme.tertiary,
              surface: scheme.surface,
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

class _ShellAmbientPainter extends CustomPainter {
  _ShellAmbientPainter({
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
    final rect = Offset.zero & size;
    final base = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(surface, primary, 0.06)!,
          surface,
          Color.lerp(surface, secondary, 0.05)!,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, base);

    final t = progress * pi * 2;

    // Large drifting ellipses
    for (var i = 0; i < 3; i++) {
      final phase = (progress + i * 0.31) % 1.0;
      final cx = size.width * (0.15 + 0.35 * sin(t * 0.4 + i) + i * 0.2);
      final cy = size.height * (0.2 + 0.15 * cos(t * 0.35 + i * 1.2));
      final rx = 90 + phase * 80;
      final ry = 120 + phase * 60;
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = Color.lerp(primary, secondary, phase)!
            .withValues(alpha: 0.08 - i * 0.015);
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(t * 0.08 + i * 0.5);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: rx, height: ry), paint);
      canvas.restore();
    }

    // Concentric rings (splash-style)
    final ringCenter = Offset(size.width * 0.82, size.height * 0.14);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var i = 0; i < 5; i++) {
      final phase = (progress + i * 0.18) % 1.0;
      ringPaint.color = Color.lerp(primary, secondary, phase)!
          .withValues(alpha: 0.2 - i * 0.028);
      canvas.drawCircle(ringCenter, 36 + phase * 200, ringPaint);
    }

    // Soft orbs
    for (var i = 0; i < 2; i++) {
      final orb = Paint()
        ..shader = RadialGradient(
          colors: [
            (i == 0 ? primary : secondary).withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(
          center: Offset.zero,
          radius: size.longestSide * 0.45,
        ));
      final ox = size.width * (0.08 + 0.15 * i) + 30 * sin(t * 0.5 + i);
      final oy = size.height * (0.55 + 0.08 * i) + 20 * cos(t * 0.45);
      canvas.save();
      canvas.translate(ox, oy);
      canvas.drawCircle(Offset.zero, 100 + i * 40, orb);
      canvas.restore();
    }

    // Bottom waves
    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final path = Path();
      final yBase = size.height * (0.68 + i * 0.045);
      path.moveTo(0, yBase);
      for (double x = 0; x <= size.width; x += 8) {
        final y = yBase +
            sin((x / 72) + t + i * 0.7) * (6.0 + i * 1.8) +
            sin((x / 31) + t * 1.3) * 3;
        path.lineTo(x, y);
      }
      wavePaint
        ..strokeWidth = 1.2 + i * 0.35
        ..color = Color.lerp(primary, surface, i / 4)!
            .withValues(alpha: 0.28 - i * 0.045);
      canvas.drawPath(path, wavePaint);
    }

    // Sparkle dots
    final dotPaint = Paint();
    for (var i = 0; i < 28; i++) {
      final dx = (i * 37.0 % size.width) + 8 * sin(t + i * 0.4);
      final dy = (i * 53.0 % (size.height * 0.55)) + 40;
      final r = 1.0 + (i % 4) * 0.45;
      dotPaint.color = secondary.withValues(alpha: 0.12 + 0.06 * sin(t + i));
      canvas.drawCircle(Offset(dx, dy), r, dotPaint);
    }

    // Subtle top vignette for app bar legibility
    final vignette = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [
          surface.withValues(alpha: 0.35),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.35));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.35), vignette);
  }

  @override
  bool shouldRepaint(covariant _ShellAmbientPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary ||
        oldDelegate.surface != surface;
  }
}
