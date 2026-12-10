import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import '../utils/price_format.dart';
import 'agri_network_image.dart';

/// Strict design-system listing card (Phase 1+); legacy modules use [ListingCard].
class AppListingCard extends StatelessWidget {
  const AppListingCard({
    super.key,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.subtitle,
    this.priceLabel,
    this.featured = false,
    this.listingTypeLabel,
    this.onTap,
  });

  final String title;
  final num price;
  final String? priceLabel;
  final String imageUrl;
  final String subtitle;
  final bool featured;
  final String? listingTypeLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final displayPrice = priceLabel ?? formatPakistanPrice(price);
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusXl)),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: AgriNetworkImage(imageUrl: imageUrl),
                ),
                if (featured)
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentYellow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Featured', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    ),
                  ),
                if (listingTypeLabel != null)
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.actionBlue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(listingTypeLabel!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.white)),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    displayPrice,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.actionBlue,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}