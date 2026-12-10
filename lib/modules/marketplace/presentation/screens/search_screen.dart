import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/machinery_categories.dart';
import '../../../../core/providers/auth_session_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/agri_primary_app_bar.dart';
import '../../../../core/widgets/app_listing_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/responsive_body.dart';
import '../../../../features/listings/data/listings_repository.dart';
import '../../../../features/listings/domain/listing.dart';
import '../widgets/machinery_filter_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialFilter = const ListingsFilter()});

  final ListingsFilter initialFilter;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _repo = const ListingsRepository();
  final _query = TextEditingController();
  late ListingsFilter _filter;
  List<Listing> _results = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String? get _profileCity => context.read<AuthSessionProvider>().profile?.city;

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _repo.search(
        _filter.copyWith(search: _query.text),
      );
      if (!mounted) return;
      setState(() {
        _results = rows;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openFilters() async {
    final next = await MachineryFilterSheet.show(
      context,
      initial: _filter.copyWith(nearbyCity: _filter.nearbyCity ?? _profileCity),
      profileCity: _profileCity,
    );
    if (next == null || !mounted) return;
    setState(() => _filter = next);
    await _search();
  }

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    if (widget.initialFilter.search != null) {
      _query.text = widget.initialFilter.search!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileCity = context.read<AuthSessionProvider>().profile?.city;
      if (_filter.nearbyCity == null && profileCity != null && profileCity.isNotEmpty) {
        setState(() => _filter = _filter.copyWith(nearbyCity: profileCity));
      }
      _search();
    });
  }

  String get _screenTitle {
    if (_filter.listingType == 'rent') return 'Rent machinery';
    if (_filter.listingType == 'sale') return 'Buy machinery';
    return 'Search';
  }

  String get _searchHint {
    if (_filter.listingType == 'rent') return 'Search rentals, city…';
    return 'Search machinery, city…';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AgriPrimaryAppBar(
        showBack: true,
        onBack: () => context.pop(),
        trailingTitle: _screenTitle,
      ),
      body: ResponsiveBody(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.margin),
          child: Column(
            children: [
              TextField(
                controller: _query,
                decoration: InputDecoration(
                  hintText: _searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.tune),
                    onPressed: _openFilters,
                  ),
                ),
                onSubmitted: (_) => _search(),
              ),
              const SizedBox(height: 8),
              _FilterChips(
                filter: _filter,
                profileCity: _profileCity,
                onClearCategory: () {
                  setState(() => _filter = _filter.copyWith(clearCategory: true));
                  _search();
                },
                onClearLocation: () {
                  setState(
                    () => _filter = _filter.copyWith(
                      locationMode: 'all',
                      clearCity: true,
                    ),
                  );
                  _search();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: _loading
                    ? const LoadingView(message: 'Searching…')
                    : _error != null
                        ? EmptyState(message: _error!)
                        : _results.isEmpty
                            ? EmptyState(
                                message: _filter.listingType == 'rent'
                                    ? 'No rentals found. Try another category or location.'
                                    : 'No listings found. Adjust filters or search.',
                              )
                            : ListView.separated(
                                itemCount: _results.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: AppSpacing.md),
                                itemBuilder: (_, i) {
                                  final e = _results[i];
                                  return AppListingCard(
                                    title: e.title,
                                    price: e.price,
                                    priceLabel: e.priceLabel,
                                    imageUrl: e.primaryImage,
                                    subtitle: e.subtitle,
                                    featured: e.isFeatured,
                                    listingTypeLabel: e.typeBadge,
                                    onTap: () => context.push(
                                      RouteNames.listingDetail,
                                      extra: e.id,
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.filter,
    required this.profileCity,
    required this.onClearCategory,
    required this.onClearLocation,
  });

  final ListingsFilter filter;
  final String? profileCity;
  final VoidCallback onClearCategory;
  final VoidCallback onClearLocation;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    if (filter.listingType == 'rent') {
      chips.add(const Chip(label: Text('Rentals')));
    } else if (filter.listingType == 'sale') {
      chips.add(const Chip(label: Text('For sale')));
    }
    if (filter.category != null && filter.category!.isNotEmpty) {
      chips.add(
        Chip(
          label: Text(MachineryCategories.normalize(filter.category)),
          onDeleted: onClearCategory,
          deleteIconColor: AppColors.textSecondary,
          backgroundColor: AppColors.screenMuted,
        ),
      );
    }
    if (filter.locationMode == 'city' && filter.city != null) {
      chips.add(
        Chip(
          label: Text('City: ${filter.city}'),
          onDeleted: onClearLocation,
          backgroundColor: AppColors.screenMuted,
        ),
      );
    } else if (filter.locationMode == 'nearby') {
      final city = filter.nearbyCity ?? profileCity;
      chips.add(
        Chip(
          label: Text(city != null ? 'Nearby: $city' : 'Nearby'),
          onDeleted: onClearLocation,
          backgroundColor: AppColors.screenMuted,
        ),
      );
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(spacing: 8, runSpacing: 4, children: chips),
    );
  }
}