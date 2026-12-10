import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';
import 'app_bottom_sheet.dart';

/// Tappable field that opens [showAppOptionPickerSheet] (no dropdown).
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.prefixIcon,
    this.sheetTitle,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final IconData? prefixIcon;
  final String? sheetTitle;

  Future<void> _open(BuildContext context) async {
    final picked = await showAppOptionPickerSheet(
      context,
      title: sheetTitle ?? label,
      options: options,
      selected: value,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: InkWell(
        onTap: () => _open(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
            suffixIcon: const Icon(Icons.expand_more, color: AppColors.textSecondary),
          ),
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
    );
  }
}