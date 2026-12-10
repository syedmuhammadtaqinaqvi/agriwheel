import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/agri_primary_app_bar.dart';
import '../../../../core/widgets/app_listing_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/responsive_body.dart';
import '../../../../features/listings/data/listings_repository.dart';
import '../../../../features/listings/domain/listing.dart';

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

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _repo.search(_filter.copyWith(search: _query.text));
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

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _search();
  }

  String get _screenTitle {
    if (_filter.listingType == 'rent') return 'Rent machinery';
    if (_filter.listingType == 'sale') return 'Buy machinery';
    return 'Search';
  }

  String get _searchHint {
    if (_filter.listingType == 'rent') return 'Search trucks, tractors, city… (rentals)';
    return 'Search trucks, tractors, city…';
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
                  suffixIcon: IconButton(icon: const Icon(Icons.tune), onPressed: _search),
                ),
                onSubmitted: (_) => _search(),
              ),
              if (_filter.listingType != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      label: Text(_filter.listingType == 'rent' ? 'Rentals' : 'For sale'),
                      backgroundColor: AppColors.screenMuted,
                    ),
                  ),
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
                                    ? 'No rentals found. Try another city or category.'
                                    : 'No listings found.',
                              )
                            : ListView.separated(
                                itemCount: _results.length,
                                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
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
                                    onTap: () => context.push(RouteNames.listingDetail, extra: e.id),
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

extension on ListingsFilter {
  ListingsFilter copyWith({String? search}) {
    return ListingsFilter(
      search: search ?? this.search,
      category: category,
      city: city,
      brand: brand,
      minPrice: minPrice,
      maxPrice: maxPrice,
      year: year,
      condition: condition,
      listingType: listingType,
      featuredOnly: featuredOnly,
    );
  }
}