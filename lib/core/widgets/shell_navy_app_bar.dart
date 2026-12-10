import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import 'agri_brand_header.dart';

/// Centered navy title for shell tabs (Chats, My Ads).
class ShellNavyAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ShellNavyAppBar({
    super.key,
    required this.title,
    this.onFilterTap,
    this.filterIcon = Icons.filter_list,
  });

  final String title;
  final VoidCallback? onFilterTap;
  final IconData filterIcon;

  static const SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
    statusBarColor: AppColors.headerNavy,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  @override
  Size get preferredSize => const Size.fromHeight(kAgriToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      key: key,
      toolbarHeight: kAgriToolbarHeight,
      backgroundColor: AppColors.headerNavy,
      foregroundColor: AppColors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: overlayStyle,
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      actions: [
        if (onFilterTap != null)
          IconButton(onPressed: onFilterTap, icon: Icon(filterIcon, color: AppColors.white)),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }
}

/// White title bar for More tab.
class ShellMoreAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ShellMoreAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kAgriToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: kAgriToolbarHeight,
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      automaticallyImplyLeading: false,
      centerTitle: false,
      title: const Text(
        'More',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
      ),
    );
  }
}