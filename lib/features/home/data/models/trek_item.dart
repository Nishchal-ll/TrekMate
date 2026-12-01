import '../../../../core/constants/api_constants.dart';

/// Trek item model parsed strictly from /api/v1/treks.
class TrekItem {
  final int id;
  final String name;
  final String slug;
  final String destinationName;
  final String descriptionExcerpt;
  final String imageUrl;
  final int departuresCount;

  const TrekItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.destinationName,
    required this.descriptionExcerpt,
    required this.imageUrl,
    required this.departuresCount,
  });

  factory TrekItem.fromJson(Map<String, dynamic> json) {
    final destination = json['destination'] as Map<String, dynamic>?;
    final destName = destination?['name']?.toString().trim() ?? '';
    final departures = (json['departures'] as List<dynamic>?) ?? const [];

    String rawImage =
        json['image_url']?.toString() ?? json['image']?.toString() ?? '';
    if (rawImage.isEmpty &&
        json['gallery'] is List &&
        (json['gallery'] as List).isNotEmpty) {
      rawImage = (json['gallery'] as List).first.toString();
    }
    if (rawImage.isEmpty && destination != null) {
      rawImage = destination['image_url']?.toString() ??
          destination['image']?.toString() ??
          '';
    }

    final rawDescription = json['description']?.toString() ?? '';
    final cleanDescription = _stripHtml(rawDescription);

    return TrekItem(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString().trim() ?? '',
      slug: json['slug']?.toString().trim() ?? '',
      destinationName: destName,
      descriptionExcerpt: cleanDescription,
      imageUrl: ApiConstants.normalizeImageUrl(rawImage),
      departuresCount: departures.length,
    );
  }

  static String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
