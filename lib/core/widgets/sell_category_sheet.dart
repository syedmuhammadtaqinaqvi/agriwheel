import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/router/route_names.dart';
import '../constants/app_spacing.dart';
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

  static const _saleCategories = [
    SellCategoryOption(icon: Icons.local_shipping_outlined, label: 'Truck', listingType: 'sale', category: 'Truck'),
    SellCategoryOption(icon: Icons.agriculture_outlined, label: 'Tractor', listingType: 'sale', category: 'Tractor'),
    SellCategoryOption(icon: Icons.grass_outlined, label: 'Harvester', listingType: 'sale', category: 'Harvester'),
    SellCategoryOption(icon: Icons.build_outlined, label: 'Implement', listingType: 'sale', category: 'Implement'),
    SellCategoryOption(icon: Icons.rv_hookup_outlined, label: 'Trolley', listingType: 'sale', category: 'Trolley'),
    SellCategoryOption(icon: Icons.fire_truck_outlined, label: 'Commercial', listingType: 'sale', category: 'Commercial'),
  ];

  static const _rentCategories = [
    SellCategoryOption(icon: Icons.local_shipping_outlined, label: 'Truck', listingType: 'rent', category: 'Truck'),
    SellCategoryOption(icon: Icons.agriculture_outlined, label: 'Tractor', listingType: 'rent', category: 'Tractor'),
    SellCategoryOption(icon: Icons.grass_outlined, label: 'Harvester', listingType: 'rent', category: 'Harvester'),
    SellCategoryOption(icon: Icons.build_outlined, label: 'Implement', listingType: 'rent', category: 'Implement'),
    SellCategoryOption(icon: Icons.rv_hookup_outlined, label: 'Trolley', listingType: 'rent', category: 'Trolley'),
    SellCategoryOption(icon: Icons.fire_truck_outlined, label: 'Commercial', listingType: 'rent', category: 'Commercial'),
  ];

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

  void _openBuy() {
    Navigator.pop(context);
    context.push(RouteNames.search, extra: const {'listingType': 'sale'});
  }

  void _openRentBrowse() {
    Navigator.pop(context);
    context.push(RouteNames.search, extra: const {'listingType': 'rent'});
  }

  @override
  Widget build(BuildContext context) {
    final categories = _mode == _ListFlowMode.rent ? _rentCategories : _saleCategories;
    final headline = switch (_mode) {
      _ListFlowMode.buy => 'Find machinery to buy',
      _ListFlowMode.sell => 'What are you selling?',
      _ListFlowMode.rent => 'What do you want to rent out?',
    };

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
            if (_mode == _ListFlowMode.buy) ...[
              AppButtonFull(label: 'Browse trucks & tractors for sale', onPressed: _openBuy),
              const SizedBox(height: AppSpacing.sm),
              AppButtonFull(
                label: 'Browse rentals',
                variant: _SheetButtonVariant.secondary,
                onPressed: _openRentBrowse,
              ),
            ] else
              Wrap(
                spacing: 12,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: categories.map((o) {
                  return SizedBox(
                    width: 72,
                    child: InkWell(
                      onTap: () => _openPost(o),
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
                          Text(o.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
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