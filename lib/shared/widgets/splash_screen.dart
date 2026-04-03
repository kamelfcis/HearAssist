import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../core/navigation/app_routes.dart';
import 'app_logo.dart';
import 'premium_audio_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _heroTag = 'hearAssistBrandLogoHero';
  late final AnimationController _controller;
  int _preloadedCount = 0;

  static const _onboardingLotties = [
    'assets/lottie/onboarding_record.json',
    'assets/lottie/onboarding_ai.json',
    'assets/lottie/onboarding_export.json',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    )..forward();
    _goNext();
    _staggerPreload();
  }

  void _staggerPreload() {
    for (var i = 0; i < _onboardingLotties.length; i++) {
      Future.delayed(Duration(milliseconds: 600 + i * 400), () {
        if (!mounted) return;
        setState(() => _preloadedCount = i + 1);
      });
    }
  }

  Future<void> _goNext() async {
    await Future<void>.delayed(const Duration(milliseconds: 5000));
    if (!mounted) return;
    context.pushReplacement(AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Preload Lottie compositions during splash (staggered) so onboarding pages load instantly
          if (_preloadedCount > 0)
            Visibility(
              visible: false,
              maintainState: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: _onboardingLotties
                    .take(_preloadedCount)
                    .map((a) => SizedBox(width: 1, height: 1, child: Lottie.asset(a)))
                    .toList(),
              ),
            ),
          Positioned.fill(
            child: PremiumAudioBackground(animation: _controller),
          ),
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                final reveal = CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(0.0, 0.38, curve: Curves.easeOutCubic),
                ).value;
                final ripple = CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(0.28, 0.78, curve: Curves.easeOutCubic),
                ).value;
                final fadeOut = CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(0.78, 1.0, curve: Curves.easeIn),
                ).value;

                return Transform.scale(
                  scale: 0.92 + (reveal * 0.08),
                  child: Opacity(
                    opacity: 1 - (fadeOut * 0.35),
                    child: Transform.rotate(
                      angle: 0.015 * (t - 0.5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 165,
                            height: 165,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 112 + (ripple * 72),
                                  height: 112 + (ripple * 72),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(
                                            alpha: 0.52 - (ripple * 0.42),
                                          ),
                                      width: 1.8,
                                    ),
                                  ),
                                ),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(30),
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    heightFactor: reveal,
                                    child: const Hero(
                                      tag: _heroTag,
                                      child: AppLogo(
                                        size: 120,
                                        showFrame: false,
                                        paddingFactor: 0.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Hear Assist',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Listen less. Learn more.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              value: (t * 0.85).clamp(0, 1),
                              valueColor: AlwaysStoppedAnimation(
                                Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
