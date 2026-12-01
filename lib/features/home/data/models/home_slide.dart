import '../../../../core/constants/api_constants.dart';

/// Featured hero slide model parsed strictly from GET /api/v1/home.
class HomeSlide {
  final String id;
  final String title;
  final String subtitle;
  final String buttonText;
  final String imageUrl;
  final String link;

  const HomeSlide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.imageUrl,
    required this.link,
  });

  factory HomeSlide.fromJson(Map<String, dynamic> json) {
    final title = json['title']?.toString().trim() ?? '';
    final rawImage =
        json['image_url']?.toString() ?? json['image']?.toString() ?? '';

    return HomeSlide(
      id: json['id']?.toString() ?? title.toLowerCase(),
      title: title,
      subtitle: json['subtitle']?.toString().trim() ?? '',
      buttonText: json['button_text']?.toString().trim() ?? '',
      imageUrl: ApiConstants.normalizeImageUrl(rawImage),
      link: json['link']?.toString().trim() ?? '',
    );
  }
}
