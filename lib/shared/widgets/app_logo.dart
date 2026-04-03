import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 56,
    this.showFrame = true,
    this.paddingFactor = 0.08,
  });
  final double size;
  final bool showFrame;
  final double paddingFactor;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(18);
    final logoImage = Padding(
      padding: EdgeInsets.all(size * paddingFactor),
      child: Image.asset(
        'logo.png',
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.hearing_rounded, color: Color(0xFF325EA8)),
      ),
    );

    if (!showFrame) {
      return SizedBox(width: size, height: size, child: logoImage);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: borderRadius, child: logoImage),
    );
  }
}
