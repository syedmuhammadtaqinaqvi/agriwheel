import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import 'app_button.dart';

/// Shared AgriWheel bottom sheet chrome (handle, padding, rounded top).
class AppBottomSheetShell extends StatelessWidget {
  const AppBottomSheetShell({
    super.key,
    required this.child,
    this.title,
    this.showClose = true,
  });

  final Widget child;
  final String? title;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            if (title != null || showClose)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.margin, AppSpacing.md, AppSpacing.margin, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: title != null
                          ? Text(title!, style: Theme.of(context).textTheme.titleMedium)
                          : const SizedBox.shrink(),
                    ),
                    if (showClose)
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        color: AppColors.textSecondary,
                      ),
                  ],
                ),
              ),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.margin,
                AppSpacing.sm,
                AppSpacing.margin,
                AppSpacing.lg,
              ),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => builder(ctx),
  );
}

enum AppSheetMessageKind { info, error, success }

Future<void> showAppMessageSheet(
  BuildContext context, {
  required String message,
  String? title,
  AppSheetMessageKind kind = AppSheetMessageKind.info,
  String actionLabel = 'OK',
  VoidCallback? onDismiss,
}) {
  final resolvedTitle = title ?? switch (kind) {
        AppSheetMessageKind.error => 'Something went wrong',
        AppSheetMessageKind.success => 'Done',
        AppSheetMessageKind.info => 'Notice',
      };

  final icon = switch (kind) {
    AppSheetMessageKind.error => Icons.error_outline,
    AppSheetMessageKind.success => Icons.check_circle_outline,
    AppSheetMessageKind.info => Icons.info_outline,
  };

  final iconColor = switch (kind) {
    AppSheetMessageKind.error => AppColors.actionBlue,
    AppSheetMessageKind.success => AppColors.actionBlue,
    AppSheetMessageKind.info => AppColors.textSecondary,
  };

  return showAppBottomSheet<void>(
    context,
    builder: (ctx) => AppBottomSheetShell(
      title: resolvedTitle,
      showClose: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: iconColor),
          const SizedBox(height: AppSpacing.md),
          Text(message, textAlign: TextAlign.center, style: Theme.of(ctx).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: actionLabel,
            onPressed: () {
              Navigator.pop(ctx);
              onDismiss?.call();
            },
          ),
        ],
      ),
    ),
  );
}

/// Single-choice list (replaces dropdown menus).
Future<String?> showAppOptionPickerSheet(
  BuildContext context, {
  required String title,
  required List<String> options,
  String? selected,
}) {
  return showAppBottomSheet<String>(
    context,
    builder: (ctx) => AppBottomSheetShell(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: options.map((option) {
          final isSel = option == selected;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Material(
              color: isSel ? AppColors.actionBlue.withValues(alpha: 0.12) : AppColors.screenMuted,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                onTap: () => Navigator.pop(ctx, option),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option,
                          style: TextStyle(
                            fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                            color: isSel ? AppColors.actionBlue : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isSel) const Icon(Icons.check, color: AppColors.actionBlue, size: 22),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ),
  );
}