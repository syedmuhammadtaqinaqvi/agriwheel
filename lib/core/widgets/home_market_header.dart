import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import 'home_market_pills.dart';

/// Home top block: mode pills + search + location (PakWheels-style, responsive).
class HomeMarketHeader extends StatelessWidget {
  const HomeMarketHeader({
    super.key,
    required this.pillLabels,
    required this.selectedPillIndex,
    required this.onPillSelected,
    required this.onSearchTap,
    this.onLocationTap,
    this.searchHint,
    this.locationLabel = 'All Punjab',
  });

  final List<String> pillLabels;
  final int selectedPillIndex;
  final ValueChanged<int> onPillSelected;
  final VoidCallback onSearchTap;
  final VoidCallback? onLocationTap;
  final String? searchHint;
  final String locationLabel;

  String get _hint {
    if (searchHint != null) return searchHint!;
    return switch (selectedPillIndex) {
      1 => 'Search trucks & tractors for rent',
      0 => 'Search trucks, tractors, implements',
      _ => 'Search machinery to buy',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeMarketPills(
          labels: pillLabels,
          selectedIndex: selectedPillIndex,
          onSelected: onPillSelected,
        ),
        const SizedBox(height: AppSpacing.md),
        Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onSearchTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.search, color: AppColors.textSecondary, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: AppColors.textSecondary.withValues(alpha: 0.2)),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: onLocationTap ?? onSearchTap,
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: AppColors.actionBlue, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            locationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.actionBlue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(Icons.tune, size: 20, color: AppColors.textSecondary.withValues(alpha: 0.8)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}