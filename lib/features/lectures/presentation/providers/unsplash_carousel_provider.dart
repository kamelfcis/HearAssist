import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/unsplash_carousel_service.dart';

final unsplashCarouselSlidesProvider =
    FutureProvider<List<UnsplashSlide>>((ref) async {
  return UnsplashCarouselService().loadSlides();
});
