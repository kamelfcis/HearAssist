import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// One slide in the home spotlight carousel.
class UnsplashSlide {
  const UnsplashSlide({
    required this.imageUrl,
    required this.title,
    this.photographer,
  });

  final String imageUrl;
  final String title;
  final String? photographer;
}

/// Fetches themed images from the Unsplash API when [UNSPLASH_ACCESS_KEY] is set;
/// otherwise returns [fallbackSlides] (still Unsplash CDN, no API quota).
class UnsplashCarouselService {
  static const _apiBase = 'https://api.unsplash.com';

  /// Curated landscape images: learning, health tech, collaboration, services.
  static List<UnsplashSlide> get fallbackSlides => const [
        UnsplashSlide(
          imageUrl:
              'https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=1200&q=80&auto=format&fit=crop',
          title: 'Learn together',
          photographer: 'Unsplash',
        ),
        UnsplashSlide(
          imageUrl:
              'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=1200&q=80&auto=format&fit=crop',
          title: 'Care that connects',
          photographer: 'Unsplash',
        ),
        UnsplashSlide(
          imageUrl:
              'https://images.unsplash.com/photo-1581092160562-40aa08a7880a?w=1200&q=80&auto=format&fit=crop',
          title: 'Innovation in motion',
          photographer: 'Unsplash',
        ),
        UnsplashSlide(
          imageUrl:
              'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=1200&q=80&auto=format&fit=crop',
          title: 'Ideas that scale',
          photographer: 'Unsplash',
        ),
        UnsplashSlide(
          imageUrl:
              'https://images.unsplash.com/photo-1531482615713-afdafd603352?w=1200&q=80&auto=format&fit=crop',
          title: 'Teams in sync',
          photographer: 'Unsplash',
        ),
        UnsplashSlide(
          imageUrl:
              'https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=1200&q=80&auto=format&fit=crop',
          title: 'Focus and clarity',
          photographer: 'Unsplash',
        ),
        UnsplashSlide(
          imageUrl:
              'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=1200&q=80&auto=format&fit=crop',
          title: 'Built for progress',
          photographer: 'Unsplash',
        ),
        UnsplashSlide(
          imageUrl:
              'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=1200&q=80&auto=format&fit=crop',
          title: 'Human-centered tech',
          photographer: 'Unsplash',
        ),
      ];

  Future<List<UnsplashSlide>> loadSlides() async {
    final key = dotenv.env['UNSPLASH_ACCESS_KEY']?.trim();
    if (key == null || key.isEmpty) {
      return List<UnsplashSlide>.from(fallbackSlides);
    }

    try {
      final uri = Uri.parse('$_apiBase/search/photos').replace(
        queryParameters: {
          'query':
              'education technology healthcare students learning collaboration',
          'per_page': '10',
          'orientation': 'landscape',
        },
      );
      final res = await http.get(
        uri,
        headers: {'Authorization': 'Client-ID $key'},
      );
      if (res.statusCode != 200) {
        return List<UnsplashSlide>.from(fallbackSlides);
      }
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      final results = map['results'] as List<dynamic>? ?? [];
      final out = <UnsplashSlide>[];
      for (final raw in results) {
        final m = raw as Map<String, dynamic>;
        final urls = m['urls'] as Map<String, dynamic>?;
        final url = (urls?['regular'] ?? urls?['small']) as String?;
        if (url == null || url.isEmpty) continue;
        final desc = (m['description'] as String?) ??
            (m['alt_description'] as String?);
        final user = m['user'] as Map<String, dynamic>?;
        final name = user?['name'] as String?;
        out.add(
          UnsplashSlide(
            imageUrl: url,
            title: _shortTitle(desc),
            photographer: name,
          ),
        );
      }
      return out.isEmpty ? List<UnsplashSlide>.from(fallbackSlides) : out;
    } catch (_) {
      return List<UnsplashSlide>.from(fallbackSlides);
    }
  }

  String _shortTitle(String? description) {
    if (description != null && description.trim().isNotEmpty) {
      final t = description.trim();
      if (t.length <= 42) return t;
      return '${t.substring(0, 39)}…';
    }
    return 'Discover';
  }
}
