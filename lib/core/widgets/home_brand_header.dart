import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_assets.dart';
import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import 'agri_emblem.dart';

/// Navy brand strip at top of Home (logo + name), PakWheels-style.
class HomeBrandHeader extends StatelessWidget {
  const HomeBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 360;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AgriAppBarOverlay.style,
      child: Container(
        width: double.infinity,
        color: AppColors.headerNavy,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.margin,
          MediaQuery.paddingOf(context).top + 10,
          AppSpacing.margin,
          14,
        ),
        child: Row(
          children: [
            AgriEmblem(size: compact ? 34 : 38),
            SizedBox(width: compact ? 8 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AgriWheel',
                    style: TextStyle(
                      fontSize: compact ? 19 : 21,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Farm machinery · Buy · Rent · Sell',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 11 : 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                AppAssets.appIcon,
                width: compact ? 32 : 36,
                height: compact ? 32 : 36,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.agriculture, color: AppColors.white, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared with shell app bars.
abstract final class AgriAppBarOverlay {
  static const SystemUiOverlayStyle style = SystemUiOverlayStyle(
    statusBarColor: AppColors.headerNavy,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );
}