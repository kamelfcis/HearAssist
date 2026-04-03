import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../core/services/unsplash_carousel_service.dart';

/// Horizontal carousel with peek, smooth paging, and timed auto-advance.
class HomeSpotlightCarousel extends StatefulWidget {
  const HomeSpotlightCarousel({
    required this.slides,
    this.autoPlaySeconds = 4,
    this.viewportFraction = 0.88,
    super.key,
  });

  final List<UnsplashSlide> slides;
  final int autoPlaySeconds;
  final double viewportFraction;

  @override
  State<HomeSpotlightCarousel> createState() => _HomeSpotlightCarouselState();
}

class _HomeSpotlightCarouselState extends State<HomeSpotlightCarousel> {
  late final PageController _pageController;
  Timer? _autoTimer;
  int _index = 0;
  bool _pausedByUser = false;

  static const _animDuration = Duration(milliseconds: 520);
  static const _animCurve = Curves.easeInOutCubic;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: widget.viewportFraction,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoPlay());
  }

  @override
  void didUpdateWidget(covariant HomeSpotlightCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slides.length != widget.slides.length) {
      _cancelTimer();
      _index = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      _startAutoPlay();
    }
  }

  void _cancelTimer() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  void _startAutoPlay() {
    _cancelTimer();
    if (!mounted || widget.slides.length <= 1) return;
    _autoTimer = Timer.periodic(
      Duration(seconds: widget.autoPlaySeconds),
      (_) => _advance(),
    );
  }

  void _advance() {
    if (!mounted || _pausedByUser || widget.slides.isEmpty) return;
    if (!_pageController.hasClients) return;
    final len = widget.slides.length;
    final next = _index + 1;
    if (next >= len) {
      _pageController.jumpToPage(0);
      setState(() => _index = 0);
    } else {
      _pageController.animateToPage(
        next,
        duration: _animDuration,
        curve: _animCurve,
      );
    }
  }

  void _onUserScrollStart() {
    _pausedByUser = true;
    _cancelTimer();
  }

  void _onUserScrollEnd() {
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() => _pausedByUser = false);
      _startAutoPlay();
    });
  }

  @override
  void dispose() {
    _cancelTimer();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    if (slides.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    const height = 210.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification) {
                if (notification.dragDetails != null) {
                  _onUserScrollStart();
                }
              } else if (notification is ScrollEndNotification) {
                _onUserScrollEnd();
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: slides.length,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                return AnimatedPadding(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.only(
                    left: i == 0 ? 0 : 5,
                    right: i == slides.length - 1 ? 0 : 5,
                    top: 4,
                    bottom: 12,
                  ),
                  child: _SpotlightCard(
                    slide: slides[i],
                    scheme: scheme,
                  ),
                );
              },
            ),
          ),
        ),
        if (slides.length > 1)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: SmoothPageIndicator(
                controller: _pageController,
                count: slides.length,
                effect: ExpandingDotsEffect(
                  dotHeight: 6,
                  dotWidth: 6,
                  expansionFactor: 3.2,
                  spacing: 6,
                  activeDotColor: scheme.primary,
                  dotColor: scheme.outlineVariant.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({
    required this.slide,
    required this.scheme,
  });

  final UnsplashSlide slide;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: 0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
                slide.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return ColoredBox(
                    color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: scheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.05),
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      slide.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            shadows: const [
                              Shadow(
                                blurRadius: 12,
                                color: Colors.black54,
                              ),
                            ],
                          ),
                    ),
                    if (slide.photographer != null &&
                        slide.photographer!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Photo · ${slide.photographer}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }
}
