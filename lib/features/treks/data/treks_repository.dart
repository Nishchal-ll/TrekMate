import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session.dart';
import '../../home/data/models/trek_item.dart';
import 'models/trek_detail.dart';

/// Repository fetching filtered treks and full trek/circuit details.
class TreksRepository {
  final ApiClient _client;

  TreksRepository({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<TrekItem>> fetchTreks({
    String? search,
    String? destinationSlug,
    bool hasDeparturesOnly = false,
    int perPage = 20,
  }) async {
    final locale = AppSession().locale;
    final params = <String, String>{
      'per_page': '$perPage',
      'locale': locale,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (destinationSlug != null && destinationSlug.isNotEmpty)
        'destination_slug': destinationSlug,
      if (hasDeparturesOnly) 'has_departures': '1',
    };

    final decoded = await _client.getJson(
      ApiConstants.treks,
      queryParams: params,
    );
    if (decoded == null || decoded['data'] is! List) {
      throw Exception('Failed to load treks.');
    }

    return (decoded['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(TrekItem.fromJson)
        .toList();
  }

  Future<TrekDetail> fetchTrekDetail(String slugOrId) async {
    final locale = AppSession().locale;
    final decoded = await _client.getJson(
      '${ApiConstants.treks}/$slugOrId',
      queryParams: {'locale': locale},
    );
    if (decoded == null || decoded['data'] is! Map<String, dynamic>) {
      throw Exception('Failed to load trek detail.');
    }
    return TrekDetail.fromJson(decoded['data'] as Map<String, dynamic>);
  }
}
