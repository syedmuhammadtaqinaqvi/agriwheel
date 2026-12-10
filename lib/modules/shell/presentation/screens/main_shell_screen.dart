import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/home_refresh_bus.dart';
import '../../../../core/services/listing_flow_intent.dart';
import '../../../../core/widgets/chats_filter_scope.dart';
import '../../../../core/widgets/sell_category_sheet.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/shell_navy_app_bar.dart';

/// One [Scaffold] for all bottom tabs — tab routes render body only (no nested scaffolds).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  bool _chatsUnreadOnly = false;

  int get _index => widget.navigationShell.currentIndex;

  PreferredSizeWidget? _appBarFor(int index) {
    return switch (index) {
      0 => null,
      1 => const ShellNavyAppBar(title: 'My Ads'),
      2 => ShellNavyAppBar(title: 'Chats', onFilterTap: _openChatsFilter),
      3 => const ShellMoreAppBar(),
      _ => null,
    };
  }

  void _openChatsFilter() {
    showAppBottomSheet<void>(
      context,
      builder: (ctx) => AppBottomSheetShell(
        title: 'Chat filters',
        child: SwitchListTile(
          title: const Text('Unread only'),
          value: _chatsUnreadOnly,
          onChanged: (v) {
            setState(() => _chatsUnreadOnly = v);
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final index = _index;

    return ChatsFilterScope(
      unreadOnly: _chatsUnreadOnly,
      onUnreadOnlyChanged: (v) => setState(() => _chatsUnreadOnly = v),
      child: Scaffold(
        backgroundColor: index == 0 || index == 3 ? AppColors.screenMuted : AppColors.white,
        appBar: _appBarFor(index),
        body: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.25),
          ),
          child: widget.navigationShell,
        ),
        floatingActionButton: SizedBox(
          width: 56,
          height: 56,
          child: FloatingActionButton(
            onPressed: () {
              final pill = ListingFlowIntent.instance.homePillIndex;
              final mode = pill == 1 ? SellSheetMode.rent : SellSheetMode.sell;
              showSellCategorySheet(context, initialMode: mode);
            },
            backgroundColor: AppColors.actionBlue,
            foregroundColor: AppColors.white,
            elevation: 4,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, size: 28),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: SafeArea(
          top: false,
          child: BottomAppBar(
            color: AppColors.surface,
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            notchMargin: 6,
            shape: const CircularNotchedRectangle(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, label: 'Home', selected: index == 0, onTap: () => _goBranch(0)),
                _NavItem(icon: Icons.campaign_outlined, label: 'My Ads', selected: index == 1, onTap: () => _goBranch(1)),
                const SizedBox(width: 48),
                _NavItem(icon: Icons.chat_bubble_outline, label: 'Chats', selected: index == 2, onTap: () => _goBranch(2)),
                _NavItem(icon: Icons.apps, label: 'More', selected: index == 3, onTap: () => _goBranch(3)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goBranch(int index) {
    final alreadyOnTab = index == widget.navigationShell.currentIndex;
    if (alreadyOnTab && (index == 0 || index == 1)) {
      HomeRefreshBus.instance.bump();
    }
    widget.navigationShell.goBranch(index, initialLocation: alreadyOnTab);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.actionBlue : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}