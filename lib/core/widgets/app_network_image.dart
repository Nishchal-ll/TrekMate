import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../constants/api_constants.dart';

/// Disk- and memory-cached network image widget with smooth fade-in and fallback.
class AppNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final int? memCacheWidth;
  final Widget? errorWidget;

  static const Map<String, String> _imageHeaders = {
    'Accept': 'image/*,*/*;q=0.8',
  };

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.memCacheWidth,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ApiConstants.normalizeImageUrl(imageUrl);
    if (resolvedUrl.isEmpty) {
      return errorWidget ?? _defaultFallback();
    }

    return CachedNetworkImage(
      imageUrl: resolvedUrl,
      httpHeaders: _imageHeaders,
      fit: fit,
      memCacheWidth: memCacheWidth,
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 150),
      placeholder: (_, _) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF102447), Color(0xFF1A3A70)],
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.landscape_rounded,
          color: AppColors.white.withValues(alpha: 0.25),
          size: 28,
        ),
      ),
      errorWidget: (_, _, _) => Image.network(
        resolvedUrl,
        fit: fit,
        headers: _imageHeaders,
        errorBuilder: (_, _, _) => errorWidget ?? _defaultFallback(),
      ),
    );
  }

  Widget _defaultFallback() {
    return Container(
      color: AppColors.navy,
      alignment: Alignment.center,
      child: Icon(
        Icons.terrain_rounded,
        color: AppColors.white.withValues(alpha: 0.5),
        size: 32,
      ),
    );
  }
}
