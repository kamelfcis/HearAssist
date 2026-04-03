import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/premium_audio_background.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const _heroTag = 'hearAssistBrandLogoHero';
  late final AnimationController _backgroundController;
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnboardingData(
      title: 'Record full lectures with one tap',
      subtitle: 'Capture 30-60 minute sessions without losing context.',
      asset: 'assets/lottie/onboarding_record.json',
    ),
    _OnboardingData(
      title: 'AI-powered transcript and summary',
      subtitle: 'Get structured notes, bullet points, and key concepts.',
      asset: 'assets/lottie/onboarding_ai.json',
    ),
    _OnboardingData(
      title: 'Export and share as Word document',
      subtitle: 'Keep everything secure inside your own account.',
      asset: 'assets/lottie/onboarding_export.json',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: PremiumAudioBackground(animation: _backgroundController),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    theme.colorScheme.surface.withValues(alpha: 0.4),
                    theme.colorScheme.surface.withValues(alpha: 0.18),
                    theme.colorScheme.surface.withValues(alpha: 0.45),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _backgroundController,
                    builder: (context, child) {
                      final t = _backgroundController.value;
                      final floatY = sin(t * 2 * pi) * 4.0;
                      final scale = 1 + (sin(t * 2 * pi) * 0.03);
                      final tilt = sin(t * 2 * pi) * 0.015;
                      return Transform.translate(
                        offset: Offset(0, floatY),
                        child: Transform.rotate(
                          angle: tilt,
                          child: Transform.scale(scale: scale, child: child),
                        ),
                      );
                    },
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Hero(
                        tag: _heroTag,
                        flightShuttleBuilder:
                            (
                              flightContext,
                              animation,
                              flightDirection,
                              fromHeroContext,
                              toHeroContext,
                            ) {
                              return ScaleTransition(
                                scale: CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                ),
                                child: const AppLogo(
                                  size: 86,
                                  showFrame: false,
                                  paddingFactor: 0.0,
                                ),
                              );
                            },
                        child: const AppLogo(
                          size: 86,
                          showFrame: false,
                          paddingFactor: 0.0,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _pages.length,
                      onPageChanged: (value) => setState(() => _index = value),
                      itemBuilder: (_, i) {
                        final page = _pages[i];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 240,
                              child: RepaintBoundary(
                                child: Lottie.asset(
                                  page.asset,
                                  repeat: true,
                                  options: LottieOptions(
                                    enableMergePaths: true,
                                  ),
                                  frameBuilder: (context, child, composition) {
                                    if (composition == null) {
                                      return Center(
                                        child: SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      );
                                    }
                                    return child;
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Text(
                              page.title,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              page.subtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  SmoothPageIndicator(
                    controller: _controller,
                    count: _pages.length,
                    effect: WormEffect(
                      dotHeight: 9,
                      dotWidth: 9,
                      activeDotColor: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () async {
                      if (_index < _pages.length - 1) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                        );
                        return;
                      }
                      HapticFeedback.lightImpact();
                      if (context.mounted) {
                        context.go(
                          user == null ? AppRoutes.login : AppRoutes.home,
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _index == _pages.length - 1 ? 'Start Now' : 'Next',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingData {
  const _OnboardingData({
    required this.title,
    required this.subtitle,
    required this.asset,
  });

  final String title;
  final String subtitle;
  final String asset;
}
