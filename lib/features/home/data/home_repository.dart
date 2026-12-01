import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session.dart';
import 'models/destination_item.dart';
import 'models/home_slide.dart';
import 'models/trek_item.dart';

class HomeTestimonial {
  final int id;
  final String authorName;
  final String content;
  final int rating;

  const HomeTestimonial({
    required this.id,
    required this.authorName,
    required this.content,
    required this.rating,
  });

  factory HomeTestimonial.fromJson(Map<String, dynamic> json) {
    return HomeTestimonial(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      authorName: json['name']?.toString().trim() ?? '',
      content: json['content']?.toString().trim() ?? '',
      rating: (int.tryParse(json['rating']?.toString() ?? '5') ?? 5).clamp(1, 5),
    );
  }
}

class HomePayload {
  final List<HomeSlide> slides;
  final List<DestinationItem> destinations;
  final List<HomeTestimonial> featuredTestimonials;
  final List<String> popularTreks;

  const HomePayload({
    required this.slides,
    required this.destinations,
    required this.featuredTestimonials,
    required this.popularTreks,
  });
}

/// Repository fetching live Home, Destinations, and Treks data from the API.
class HomeRepository {
  final ApiClient _client;

  HomeRepository({ApiClient? client}) : _client = client ?? ApiClient();

  Future<HomePayload> fetchHome() async {
    final locale = AppSession().locale;
    final decoded = await _client.getJson(
      ApiConstants.home,
      queryParams: {'locale': locale},
    );

    if (decoded == null || decoded['data'] is! Map<String, dynamic>) {
      throw Exception('Failed to load home feed from server.');
    }

    final data = decoded['data'] as Map<String, dynamic>;
    final rawSlides = data['slides'];
    final rawDestinations = data['destinations'];
    final rawTestimonials = data['featured_testimonials'];
    final rawPopular = data['popular_treks'];

    final slides = rawSlides is List
        ? rawSlides
            .whereType<Map<String, dynamic>>()
            .map(HomeSlide.fromJson)
            .toList()
        : <HomeSlide>[];

    final destinations = rawDestinations is List
        ? rawDestinations
            .whereType<Map<String, dynamic>>()
            .map(DestinationItem.fromJson)
            .toList()
        : <DestinationItem>[];

    final testimonials = rawTestimonials is List
        ? rawTestimonials
            .whereType<Map<String, dynamic>>()
            .map(HomeTestimonial.fromJson)
            .toList()
        : <HomeTestimonial>[];

    final popularTreks = rawPopular is List
        ? rawPopular.map((e) => e.toString()).toList()
        : <String>[];

    return HomePayload(
      slides: slides,
      destinations: destinations,
      featuredTestimonials: testimonials,
      popularTreks: popularTreks,
    );
  }

  Future<List<DestinationItem>> fetchDestinations() async {
    final locale = AppSession().locale;
    final decoded = await _client.getJson(
      ApiConstants.destinations,
      queryParams: {'all': '1', 'locale': locale},
    );
    if (decoded == null || decoded['data'] is! List) {
      throw Exception('Failed to load destinations from server.');
    }
    return (decoded['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(DestinationItem.fromJson)
        .toList();
  }

  Future<List<TrekItem>> fetchTreks({int perPage = 10}) async {
    final locale = AppSession().locale;
    final decoded = await _client.getJson(
      ApiConstants.treks,
      queryParams: {'per_page': '$perPage', 'locale': locale},
    );
    if (decoded == null || decoded['data'] is! List) {
      throw Exception('Failed to load treks from server.');
    }
    return (decoded['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(TrekItem.fromJson)
        .toList();
  }
}
