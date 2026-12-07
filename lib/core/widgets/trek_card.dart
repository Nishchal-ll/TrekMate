import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../features/home/data/models/trek_item.dart';
import 'app_network_image.dart';

/// Shared trek card rendering live trek data from /api/v1/treks.
class TrekCard extends StatelessWidget {
  final TrekItem trek;
  final VoidCallback onTap;
  final String? actionLabel;
  final String? bottomLabel;

  const TrekCard({
    super.key,
    required this.trek,
    required this.onTap,
    this.actionLabel,
    this.bottomLabel,
  });

  @override
  Widget build(BuildContext context) {
    final badgeText = trek.destinationName.isNotEmpty
        ? trek.destinationName.toUpperCase()
        : trek.slug.toUpperCase();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: AppTextStyles.cardShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (trek.imageUrl.isNotEmpty)
                    AppNetworkImage(imageUrl: trek.imageUrl)
                  else
                    Container(
                      color: AppColors.navy,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.terrain_rounded,
                        color: AppColors.white,
                        size: 40,
                      ),
                    ),
                  if (badgeText.isNotEmpty)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badgeText,
                          style: const TextStyle(
                            color: AppColors.darkText,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trek.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardTitle,
                        ),
                        if (trek.descriptionExcerpt.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            trek.descriptionExcerpt,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.subtitle,
                          ),
                        ] else if (trek.departuresCount > 0) ...[
                          const SizedBox(height: 5),
                          Text(
                            '${trek.departuresCount} upcoming departure(s)',
                            style: AppTextStyles.subtitle,
                          ),
                        ],
                        if (bottomLabel != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            bottomLabel!,
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (actionLabel != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      actionLabel!,
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
