import 'package:flutter/material.dart';
import '../constants/asset_paths.dart';

/// Displays the official Celtic Trekking logo image matched to surface brightness.
class BrandLogo extends StatelessWidget {
  final double height;
  final String assetPath;

  /// White-text logo for dark/photo backgrounds (Landing hero).
  const BrandLogo.onDark({
    super.key,
    this.height = 52,
  }) : assetPath = AssetPaths.logo;

  /// Blue-text logo for light backgrounds (Homepage header, Sign-in sheet).
  const BrandLogo.onLight({
    super.key,
    this.height = 36,
  }) : assetPath = AssetPaths.logoBlue;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
