import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class MarketTabItem {
  const MarketTabItem({required this.label, this.count});
  final String label;
  final int? count;
}

/// PakWheels-style underline tabs.
class MarketUnderlineTabs extends StatelessWidget {
  const MarketUnderlineTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.navyBackground = true,
  });

  final List<MarketTabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool navyBackground;

  @override
  Widget build(BuildContext context) {
    final bg = navyBackground ? AppColors.headerNavy : AppColors.white;
    final selectedColor = navyBackground ? AppColors.white : AppColors.textPrimary;
    final unselectedColor = navyBackground ? AppColors.white.withValues(alpha: 0.65) : AppColors.textSecondary;

    return ColoredBox(
      color: bg,
      child: SizedBox(
        height: 44,
        child: Row(
          children: List.generate(tabs.length, (i) {
            final tab = tabs[i];
            final selected = i == selectedIndex;
            final label = tab.count != null ? '${tab.label} (${tab.count})' : tab.label;
            return Expanded(
              child: InkWell(
                onTap: () => onSelected(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected ? selectedColor : unselectedColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      height: 3,
                      width: selected ? 32 : 0,
                      decoration: BoxDecoration(
                        color: navyBackground ? AppColors.white : AppColors.actionBlue,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class MarketUnderlineTabsSliver extends StatelessWidget {
  const MarketUnderlineTabsSliver({super.key, required this.child});

  final MarketUnderlineTabs child;

  @override
  Widget build(BuildContext context) => child;
}