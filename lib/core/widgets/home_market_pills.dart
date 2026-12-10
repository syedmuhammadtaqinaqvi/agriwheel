import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Buy / Rent / Sell — equal-width pills for all phone sizes.
class HomeMarketPills extends StatelessWidget {
  const HomeMarketPills({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(labels.length, (i) {
        final selected = selectedIndex == i;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 4, right: i == labels.length - 1 ? 0 : 4),
            child: Material(
              color: selected ? AppColors.actionBlue : AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(
                  color: selected ? AppColors.actionBlue : AppColors.textSecondary.withValues(alpha: 0.35),
                ),
              ),
              child: InkWell(
                onTap: () => onSelected(i),
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 40,
                  child: Center(
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: selected ? AppColors.white : AppColors.actionBlue,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}