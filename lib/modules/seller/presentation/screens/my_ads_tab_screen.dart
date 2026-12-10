import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/services/home_refresh_bus.dart';
import '../../../../core/providers/auth_session_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/market_underline_tabs.dart';
import '../../../../core/widgets/sell_category_sheet.dart';
import '../../../../features/listings/data/seller_listings_repository.dart';
import '../../../../core/widgets/agri_network_image.dart';
import '../../../../features/listings/domain/listing.dart';

/// My Ads tab body (shell provides navy app bar + underline tabs header slot).
class MyAdsTabScreen extends StatefulWidget {
  const MyAdsTabScreen({super.key});

  @override
  State<MyAdsTabScreen> createState() => _MyAdsTabScreenState();
}

class _MyAdsTabScreenState extends State<MyAdsTabScreen> {
  int _tabIndex = 0;
  final _repo = const SellerListingsRepository();
  List<Listing> _active = [];
  List<Listing> _sold = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    HomeRefreshBus.instance.tick.addListener(_onExternalRefresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    HomeRefreshBus.instance.tick.removeListener(_onExternalRefresh);
    super.dispose();
  }

  void _onExternalRefresh() => _load();

  Future<void> _load() async {
    final auth = context.read<AuthSessionProvider>();
    if (!auth.isLoggedIn) {
      setState(() {
        _active = [];
        _sold = [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final active = await _repo.myListings(status: 'active');
      final sold = await _repo.myListings(status: 'sold');
      if (!mounted) return;
      setState(() {
        _active = active;
        _sold = sold;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthSessionProvider>();
    final loggedIn = auth.isLoggedIn;

    Widget body;
    if (!loggedIn) {
      body = _GuestEmpty(
        onSell: () => showSellCategorySheet(context, initialMode: SellSheetMode.sell),
        onRent: () => showSellCategorySheet(context, initialMode: SellSheetMode.rent),
      );
    } else if (_loading) {
      body = const LoadingView(message: 'Loading your ads…');
    } else {
      body = _buildListBody();
    }

    return SafeArea(
      top: false,
      bottom: false,
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MarketUnderlineTabs(
          navyBackground: true,
          selectedIndex: _tabIndex,
          onSelected: (i) => setState(() => _tabIndex = i),
          tabs: [
            MarketTabItem(label: 'Active', count: _active.length),
            const MarketTabItem(label: 'Pending', count: 0),
            MarketTabItem(label: 'Removed', count: _sold.length),
          ],
        ),
        Expanded(child: body),
      ],
    ),
    );
  }

  Widget _buildListBody() {
    final list = switch (_tabIndex) {
      0 => _active,
      1 => <Listing>[],
      _ => _sold,
    };

    if (list.isEmpty) {
      final msg = switch (_tabIndex) {
        0 => 'No Active Ads',
        1 => 'No Pending Ads',
        _ => 'No Removed Ads',
      };
      return _EmptyAds(
        title: msg,
        subtitle: _tabIndex == 0
            ? 'You haven’t posted anything yet. Would you like to sell or rent something?'
            : 'Nothing here yet.',
        onSell: () => showSellCategorySheet(context, initialMode: SellSheetMode.sell),
        onRent: () => showSellCategorySheet(context, initialMode: SellSheetMode.rent),
      );
    }

    if (_tabIndex == 2) {
      return ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.shellBottomInset),
        children: list
            .map(
              (listing) => _SoldCard(
                title: listing.title,
                price: listing.priceLabel,
                imageUrl: listing.primaryImage,
                typeBadge: listing.typeBadge,
              ),
            )
            .toList(),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.shellBottomInset),
      children: list
          .map(
            (listing) => _AdCard(
              title: listing.title,
              price: listing.priceLabel,
              imageUrl: listing.primaryImage,
              typeBadge: listing.typeBadge,
              isRent: listing.isRent,
              onMarkSold: () async {
                await _repo.markSold(listing.id);
                await _load();
              },
            ),
          )
          .toList(),
    );
  }
}

class _GuestEmpty extends StatelessWidget {
  const _GuestEmpty({required this.onSell, required this.onRent});
  final VoidCallback onSell;
  final VoidCallback onRent;

  @override
  Widget build(BuildContext context) {
    return _EmptyAds(
      title: 'No Active Ads',
      subtitle: 'Sign in to manage your truck and machinery listings.',
      onSell: onSell,
      onRent: onRent,
      secondaryLabel: 'Sign in',
      onSecondary: () => context.push(RouteNames.login),
    );
  }
}

class _AdCard extends StatelessWidget {
  const _AdCard({
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.typeBadge,
    required this.isRent,
    required this.onMarkSold,
  });
  final String title;
  final String price;
  final String imageUrl;
  final String typeBadge;
  final bool isRent;
  final VoidCallback onMarkSold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.margin, 0, AppSpacing.margin, AppSpacing.md),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 176,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AgriNetworkImage(imageUrl: imageUrl),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Chip(
                      label: Text(isRent ? 'RENT · LIVE' : 'SALE · LIVE'),
                      backgroundColor: isRent ? AppColors.actionBlue : null,
                      labelStyle: TextStyle(color: isRent ? AppColors.white : null, fontSize: 11),
                    ),
                  ),
                  Positioned(top: 8, right: 8, child: Chip(label: Text(typeBadge), labelStyle: const TextStyle(fontSize: 10))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(price, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.actionBlue)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: FilledButton(
                      onPressed: onMarkSold,
                      child: Text(isRent ? 'Mark as rented out' : 'Mark as sold'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoldCard extends StatelessWidget {
  const _SoldCard({
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.typeBadge,
  });
  final String title;
  final String price;
  final String imageUrl;
  final String typeBadge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.margin),
      child: Card(
        child: ListTile(
          leading: SizedBox(width: 56, height: 56, child: AgriNetworkImage(imageUrl: imageUrl)),
          title: Text(title),
          subtitle: Text(typeBadge, style: const TextStyle(fontSize: 12)),
          trailing: Text(price, style: const TextStyle(decoration: TextDecoration.lineThrough)),
        ),
      ),
    );
  }
}

class _EmptyAds extends StatelessWidget {
  const _EmptyAds({
    required this.title,
    required this.subtitle,
    required this.onSell,
    required this.onRent,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String subtitle;
  final VoidCallback onSell;
  final VoidCallback onRent;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.margin),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.manage_search, size: 120, color: AppColors.actionBlue.withValues(alpha: 0.35)),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Sell machinery', onPressed: onSell),
            const SizedBox(height: AppSpacing.sm),
            AppButton(label: 'List for rent', variant: AppButtonVariant.secondary, onPressed: onRent),
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(label: secondaryLabel!, variant: AppButtonVariant.secondary, onPressed: onSecondary),
            ],
          ],
        ),
      ),
    );
  }
}