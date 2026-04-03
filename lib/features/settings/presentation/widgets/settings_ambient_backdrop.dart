import 'package:flutter/material.dart';

import '../../../../shared/widgets/premium_audio_background.dart';
import '../../../../shared/widgets/shell_ambient_background.dart';

/// Splash-style motion: mesh field + audio-wave rings (same ingredients as login).
class SettingsAmbientBackdrop extends StatefulWidget {
  const SettingsAmbientBackdrop({required this.child, super.key});

  final Widget child;

  @override
  State<SettingsAmbientBackdrop> createState() => _SettingsAmbientBackdropState();
}

class _SettingsAmbientBackdropState extends State<SettingsAmbientBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: ShellAmbientBackground(animation: _controller),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.48,
              child: PremiumAudioBackground(animation: _controller),
            ),
          ),
        ),
        Positioned.fill(child: widget.child),
      ],
    );
  }
}
