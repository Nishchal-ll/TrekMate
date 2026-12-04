import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session.dart';
import 'models/review_item.dart';

/// Repository fetching public traveller stories and trekker's own reviews.
class ReviewsRepository {
  final ApiClient _client;

  ReviewsRepository({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<ReviewItem>> fetchPublicReviews({int perPage = 30}) async {
    final decoded = await _client.getJson(
      ApiConstants.reviews,
      queryParams: {'per_page': '$perPage', 'locale': AppSession().locale},
    );
    if (decoded == null || decoded['data'] is! List) {
      throw Exception('Failed to load reviews.');
    }
    return (decoded['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(ReviewItem.fromJson)
        .toList();
  }

  Future<List<ReviewItem>> fetchMyReviews() async {
    final response = await _client.getRaw(
      ApiConstants.trekkerReviews,
      queryParams: {'per_page': '50', 'locale': AppSession().locale},
    );
    if (response.statusCode == 401) {
      throw Exception('Unauthenticated');
    }
    if (response.statusCode != 200) {
      throw Exception('Failed to load your reviews.');
    }
    final decoded = _client.tryDecodeMap(response.body);
    final raw = decoded?['data'];
    if (raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ReviewItem.fromJson)
        .toList();
  }

  Future<ApiActionResult> submitReview({
    required String content,
    required int rating,
    String? name,
    String? email,
    String? location,
  }) async {
    try {
      final response = await _client.postJson(
        ApiConstants.reviews,
        {
          'content': content.trim(),
          'rating': rating,
          if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
          if (location != null && location.trim().isNotEmpty)
            'location': location.trim(),
        },
      );
      final decoded = _client.tryDecodeMap(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiActionResult(
          success: true,
          message: decoded?['message']?.toString() ??
              'Thank you! Your review is pending moderation.',
        );
      }
      return ApiActionResult(
        success: false,
        message:
            _client.extractErrorMessage(decoded) ?? 'Unable to submit review.',
      );
    } catch (_) {
      return const ApiActionResult(
        success: false,
        message: 'Network error while submitting review.',
      );
    }
  }
}
