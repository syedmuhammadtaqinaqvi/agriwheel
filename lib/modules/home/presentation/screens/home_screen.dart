import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/services/home_refresh_bus.dart';
import '../../../../core/services/listing_flow_intent.dart';
import '../../../../core/widgets/sell_category_sheet.dart' show showSellCategorySheet, SellSheetMode;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_listing_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/home_brand_header.dart';
import '../../../../core/widgets/home_market_header.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/responsive_body.dart';
import '../../../../features/listings/data/listings_repository.dart';
import '../../../../features/listings/domain/listing.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = const ListingsRepository();
  List<Listing> _featured = [];
  List<Listing> _recent = [];
  String? _error;
  bool _loading = true;
  int _pillIndex = 0;

  static const _pills = ['Buy', 'Rent', 'Sell'];
  static const _categories = [
    ('Trucks', Icons.local_shipping_outlined),
    ('Tractors', Icons.agriculture_outlined),
    ('Harvesters', Icons.grass_outlined),
    ('Trolleys', Icons.rv_hookup_outlined),
    ('Implements', Icons.build_outlined),
    ('Attachments', Icons.handyman_outlined),
    ('Commercial', Icons.fire_truck_outlined),
    ('Electric', Icons.ev_station_outlined),
  ];

  String? get _listingTypeFilter => switch (_pillIndex) {
        0 => 'sale',
        1 => 'rent',
        _ => null,
      };

  String get _recentSectionTitle => switch (_pillIndex) {
        1 => 'Recent rentals',
        0 => 'Recent listings',
        _ => 'Recent for sale',
      };

  @override
  void initState() {
    super.initState();
    ListingFlowIntent.instance.homePillIndex = _pillIndex;
    HomeRefreshBus.instance.tick.addListener(_onRefreshTick);
    _load();
  }

  @override
  void dispose() {
    HomeRefreshBus.instance.tick.removeListener(_onRefreshTick);
    super.dispose();
  }

  void _onRefreshTick() => _load();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final type = _listingTypeFilter;
      final featured = await _repo.fetchFeatured(listingType: type, limit: 12);
      final recent = await _repo.fetchRecent(listingType: type, limit: 30);
      if (!mounted) return;
      setState(() {
        _featured = featured;
        _recent = recent;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load listings. Pull to retry.';
        _loading = false;
      });
    }
  }

  void _openListing(Listing listing) {
    context.push(RouteNames.listingDetail, extra: listing.id);
  }

  void _openSearch({String? category}) {
    context.push(RouteNames.search, extra: {
      'listingType': _listingTypeFilter ?? 'sale',
      'category': category,
    });
  }

  void _onPillSelected(int i) {
    ListingFlowIntent.instance.homePillIndex = i;
    if (i == 2) {
      showSellCategorySheet(context, initialMode: SellSheetMode.sell);
      return;
    }
    setState(() => _pillIndex = i);
    _load();
  }

  Widget _scrollableContent(List<Widget> body) {
    final inset = ResponsiveBody.horizontalInset(context);
    final maxW = ResponsiveBody.maxContentWidthFor(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.shellBottomInset),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const HomeBrandHeader(),
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: inset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  HomeMarketHeader(
                    pillLabels: _pills,
                    selectedPillIndex: _pillIndex,
                    onPillSelected: _onPillSelected,
                    onSearchTap: () => _openSearch(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...body,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.actionBlue,
      onRefresh: _load,
      child: _loading
          ? _scrollableContent([
              const LoadingView(message: 'Loading listings…'),
            ])
          : _error != null
              ? _scrollableContent([
                  EmptyState(message: _error!),
                  TextButton(onPressed: _load, child: const Text('Retry')),
                ])
              : _scrollableContent([
                  _CategoryGrid(categories: _categories, onCategory: (name) => _openSearch(category: name)),
                  const SizedBox(height: AppSpacing.lg),
                  if (_featured.isNotEmpty) ...[
                    _SectionHeader(title: 'Featured machinery', onViewAll: () => _openSearch()),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 256,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cardWidth = (constraints.maxWidth * 0.78).clamp(248.0, 304.0);
                          return ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _featured.length,
                            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                            itemBuilder: (_, i) {
                              final e = _featured[i];
                              return SizedBox(
                                width: cardWidth,
                                child: AppListingCard(
                                  title: e.title,
                                  price: e.price,
                                  priceLabel: e.priceLabel,
                                  imageUrl: e.primaryImage,
                                  subtitle: e.subtitle,
                                  featured: true,
                                  listingTypeLabel: e.typeBadge,
                                  onTap: () => _openListing(e),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  _SectionHeader(title: _recentSectionTitle, onViewAll: () => _openSearch()),
                  const SizedBox(height: AppSpacing.sm),
                  if (_recent.isEmpty)
                    EmptyState(
                      message: _pillIndex == 1
                          ? 'No rental listings yet. Tap + then choose Rent to list equipment.'
                          : 'No listings yet. Tap + to sell or rent machinery.',
                      icon: Icons.local_shipping_outlined,
                    )
                  else
                    ..._recent.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: AppListingCard(
                          title: e.title,
                          price: e.price,
                          priceLabel: e.priceLabel,
                          imageUrl: e.primaryImage,
                          subtitle: e.subtitle,
                          featured: e.isFeatured,
                          listingTypeLabel: e.typeBadge,
                          onTap: () => _openListing(e),
                        ),
                      ),
                    ),
                ]),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.onCategory});
  final List<(String, IconData)> categories;
  final ValueChanged<String> onCategory;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width < 340 ? 3 : 4;
        final aspectRatio = width >= 360 ? 0.92 : 0.96;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 8,
          childAspectRatio: aspectRatio,
          children: categories.map((c) {
            return Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => onCategory(c.$1),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(c.$2, size: 24, color: AppColors.textPrimary),
                      const SizedBox(height: 4),
                      Text(
                        c.$1,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, height: 1.12, fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onViewAll});
  final String title;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
          ),
        ),
        TextButton(onPressed: onViewAll, child: const Text('View all')),
      ],
    );
  }
}