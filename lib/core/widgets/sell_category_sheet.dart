import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/router/route_names.dart';
import '../constants/app_spacing.dart';
import '../constants/machinery_categories.dart';
import '../providers/auth_session_provider.dart';
import '../services/app_messenger.dart';
import '../theme/app_colors.dart';
import 'app_bottom_sheet.dart';

class SellCategoryOption {
  const SellCategoryOption({
    required this.icon,
    required this.label,
    required this.listingType,
    required this.category,
  });

  final IconData icon;
  final String label;
  final String listingType;
  final String category;
}

enum _ListFlowMode { buy, sell, rent }

/// Which tab to show first on the Buy · Sell · Rent sheet.
enum SellSheetMode { buy, sell, rent }

void showSellCategorySheet(BuildContext context, {SellSheetMode initialMode = SellSheetMode.sell}) {
  showAppBottomSheet<void>(
    context,
    builder: (ctx) => AppBottomSheetShell(
      title: 'Buy · Sell · Rent',
      showClose: false,
      child: _ListFlowSheet(initialMode: initialMode),
    ),
  );
}

_ListFlowMode _toInternal(SellSheetMode mode) => switch (mode) {
      SellSheetMode.buy => _ListFlowMode.buy,
      SellSheetMode.rent => _ListFlowMode.rent,
      SellSheetMode.sell => _ListFlowMode.sell,
    };

class _ListFlowSheet extends StatefulWidget {
  const _ListFlowSheet({required this.initialMode});

  final SellSheetMode initialMode;

  @override
  State<_ListFlowSheet> createState() => _ListFlowSheetState();
}

class _ListFlowSheetState extends State<_ListFlowSheet> {
  late _ListFlowMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = _toInternal(widget.initialMode);
  }

  static List<SellCategoryOption> _options(String listingType) {
    return MachineryCategories.all
        .map(
          (c) => SellCategoryOption(
            icon: c.icon,
            label: c.label,
            listingType: listingType,
            category: c.label,
          ),
        )
        .toList(growable: false);
  }

  void _openPost(SellCategoryOption option) {
    final auth = context.read<AuthSessionProvider>();
    if (!auth.isLoggedIn) {
      Navigator.pop(context);
      context.push(RouteNames.login);
      return;
    }
    if (auth.profile?.isBuyer == true) {
      AppMessenger.info(
        context,
        'Seller account required to list. Sign up as a seller to post ads.',
        title: 'Seller only',
      );
      return;
    }
    if (auth.needsProfileSetup) {
      AppMessenger.info(context, 'Complete your seller profile first.', title: 'Profile needed');
      return;
    }
    Navigator.pop(context);
    context.push(
      RouteNames.postAd,
      extra: {
        'listingType': option.listingType,
        'category': option.category,
      },
    );
  }

  void _openBrowse({required String listingType, required String category}) {
    Navigator.pop(context);
    context.push(RouteNames.search, extra: {
      'listingType': listingType,
      'category': category,
    });
  }

  void _openBrowseAll(String listingType) {
    Navigator.pop(context);
    context.push(RouteNames.search, extra: {'listingType': listingType});
  }

  @override
  Widget build(BuildContext context) {
    final listingType = _mode == _ListFlowMode.rent ? 'rent' : 'sale';
    final categories = _options(listingType);
    final headline = switch (_mode) {
      _ListFlowMode.buy => 'Choose machinery to buy',
      _ListFlowMode.sell => 'What are you selling?',
      _ListFlowMode.rent => 'What are you renting out?',
    };
    final browseHeadline = _mode == _ListFlowMode.buy
        ? 'Or browse all for sale'
        : _mode == _ListFlowMode.rent
            ? 'Browse rentals by type'
            : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
          ],
        ),
        Row(
          children: [
            _ModeChip(
              label: 'Buy',
              selected: _mode == _ListFlowMode.buy,
              onTap: () => setState(() => _mode = _ListFlowMode.buy),
            ),
            const SizedBox(width: 8),
            _ModeChip(
              label: 'Sell',
              selected: _mode == _ListFlowMode.sell,
              onTap: () => setState(() => _mode = _ListFlowMode.sell),
            ),
            const SizedBox(width: 8),
            _ModeChip(
              label: 'Rent',
              selected: _mode == _ListFlowMode.rent,
              onTap: () => setState(() => _mode = _ListFlowMode.rent),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(headline, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: AppSpacing.md),
        if (_mode == _ListFlowMode.buy || _mode == _ListFlowMode.rent) ...[
          AppButtonFull(
            label: _mode == _ListFlowMode.buy ? 'Browse all for sale' : 'Browse all rentals',
            onPressed: () => _openBrowseAll(listingType),
          ),
          if (browseHeadline != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(browseHeadline, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
          const SizedBox(height: AppSpacing.md),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: categories.map((o) {
            return SizedBox(
              width: 88,
              child: InkWell(
                onTap: () {
                  if (_mode == _ListFlowMode.sell || _mode == _ListFlowMode.rent) {
                    _openPost(o);
                  } else {
                    _openBrowse(listingType: listingType, category: o.category);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.25)),
                      ),
                      child: Icon(o.icon, color: AppColors.textSecondary, size: 28),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      o.label,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, height: 1.15),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

enum _SheetButtonVariant { primary, secondary }

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.actionBlue : AppColors.screenMuted,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: selected ? AppColors.white : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppButtonFull extends StatelessWidget {
  const AppButtonFull({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = _SheetButtonVariant.primary,
  });

  final String label;
  final VoidCallback onPressed;
  final _SheetButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == _SheetButtonVariant.primary;
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.fieldHeight,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: isPrimary ? AppColors.actionBlue : AppColors.white,
          foregroundColor: isPrimary ? AppColors.white : AppColors.actionBlue,
          side: isPrimary ? null : const BorderSide(color: AppColors.actionBlue, width: 2),
        ),
        child: Text(label),
      ),
    );
  }
}