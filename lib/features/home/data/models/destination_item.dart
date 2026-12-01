import '../../../../core/constants/api_constants.dart';

/// Destination item model parsed strictly from /api/v1/home and /api/v1/destinations.
class DestinationItem {
  final String id;
  final String name;
  final String slug;
  final int treksCount;
  final int circuitsCount;
  final String imageUrl;

  const DestinationItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.treksCount,
    required this.circuitsCount,
    required this.imageUrl,
  });

  factory DestinationItem.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString().trim() ?? '';
    final slug = json['slug']?.toString().trim() ?? '';
    final rawImage =
        json['image_url']?.toString() ?? json['image']?.toString() ?? '';

    return DestinationItem(
      id: json['id']?.toString() ?? slug,
      name: name,
      slug: slug,
      treksCount: int.tryParse(json['treks_count']?.toString() ?? '0') ?? 0,
      circuitsCount:
          int.tryParse(json['circuits_count']?.toString() ?? '0') ?? 0,
      imageUrl: ApiConstants.normalizeImageUrl(rawImage),
    );
  }
}
