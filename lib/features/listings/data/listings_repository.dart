import '../../../core/supabase/supabase_client.dart';
import '../domain/listing.dart';
import 'listings_schema_support.dart';

/// Location: [locationMode] `all` | `nearby` (same city first) | `city` (only [city]).
class ListingsFilter {
  const ListingsFilter({
    this.search,
    this.category,
    this.city,
    this.locationMode = 'all',
    this.nearbyCity,
    this.brand,
    this.minPrice,
    this.maxPrice,
    this.year,
    this.condition,
    this.listingType,
    this.featuredOnly,
  });

  final String? search;
  final String? category;
  final String? city;
  final String locationMode;
  final String? nearbyCity;
  final String? brand;
  final num? minPrice;
  final num? maxPrice;
  final int? year;
  final String? condition;
  final String? listingType;
  final bool? featuredOnly;

  ListingsFilter copyWith({
    String? search,
    String? category,
    String? city,
    String? locationMode,
    String? nearbyCity,
    String? brand,
    num? minPrice,
    num? maxPrice,
    int? year,
    String? condition,
    String? listingType,
    bool? featuredOnly,
    bool clearCategory = false,
    bool clearCity = false,
  }) {
    return ListingsFilter(
      search: search ?? this.search,
      category: clearCategory ? null : (category ?? this.category),
      city: clearCity ? null : (city ?? this.city),
      locationMode: locationMode ?? this.locationMode,
      nearbyCity: nearbyCity ?? this.nearbyCity,
      brand: brand ?? this.brand,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      year: year ?? this.year,
      condition: condition ?? this.condition,
      listingType: listingType ?? this.listingType,
      featuredOnly: featuredOnly ?? this.featuredOnly,
    );
  }
}

class ListingsRepository {
  const ListingsRepository();

  Future<void> pingListings() async {
    await supabase.from('listings').select('id').limit(1);
  }

  Future<List<Listing>> fetchFeatured({int limit = 10, String? listingType}) async {
    final hasTypeCol = await ListingsSchemaSupport.hasListingTypeColumn();
    var query = supabase.from('listings').select().eq('status', 'active').eq('is_featured', true);
    if (hasTypeCol && listingType != null && listingType.isNotEmpty) {
      query = query.eq('listing_type', listingType);
    }
    final data = await query.order('created_at', ascending: false).limit(limit);
    var list = _mapList(data);
    if (!hasTypeCol) {
      list = ListingsSchemaSupport.filterByListingType(
        items: list,
        listingType: listingType,
        readType: (e) => e.listingType,
      );
    }
    return list;
  }

  Future<List<Listing>> fetchRecent({int limit = 20, int offset = 0, String? listingType}) async {
    final hasTypeCol = await ListingsSchemaSupport.hasListingTypeColumn();
    var query = supabase.from('listings').select().eq('status', 'active');
    if (hasTypeCol && listingType != null && listingType.isNotEmpty) {
      query = query.eq('listing_type', listingType);
    }
    final data = await query.order('created_at', ascending: false).range(offset, offset + limit - 1);
    var list = _mapList(data);
    if (!hasTypeCol) {
      list = ListingsSchemaSupport.filterByListingType(
        items: list,
        listingType: listingType,
        readType: (e) => e.listingType,
      );
    }
    return list;
  }

  Future<Listing?> fetchById(String id) async {
    final row = await supabase.from('listings').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    final seller = await supabase
        .from('profiles')
        .select('full_name, phone, city, is_verified')
        .eq('id', row['seller_id'])
        .maybeSingle();
    return Listing.fromMap(Map<String, dynamic>.from(row), seller: seller != null ? Map<String, dynamic>.from(seller) : null);
  }

  Future<List<Listing>> search(ListingsFilter filter, {int limit = 20, int offset = 0}) async {
    final hasTypeCol = await ListingsSchemaSupport.hasListingTypeColumn();
    var query = supabase.from('listings').select().eq('status', 'active');
    if (filter.category != null && filter.category!.isNotEmpty && filter.category != 'All categories') {
      query = query.ilike('category', '%${filter.category}%');
    }
    final cityOnly = filter.locationMode == 'city' &&
        filter.city != null &&
        filter.city!.trim().isNotEmpty;
    if (cityOnly) {
      query = query.ilike('city', '%${filter.city!.trim()}%');
    }
    if (filter.brand != null && filter.brand!.isNotEmpty) {
      query = query.ilike('brand', '%${filter.brand}%');
    }
    if (filter.condition != null && filter.condition!.isNotEmpty) {
      query = query.eq('condition', filter.condition!);
    }
    if (filter.year != null) query = query.eq('year', filter.year!);
    if (filter.minPrice != null) query = query.gte('price', filter.minPrice!);
    if (filter.maxPrice != null) query = query.lte('price', filter.maxPrice!);
    if (filter.search != null && filter.search!.trim().isNotEmpty) {
      query = query.ilike('title', '%${filter.search!.trim()}%');
    }
    if (hasTypeCol && filter.listingType != null && filter.listingType!.isNotEmpty) {
      query = query.eq('listing_type', filter.listingType!);
    }
    if (filter.featuredOnly == true) {
      query = query.eq('is_featured', true);
    }
    final data = await query.order('created_at', ascending: false).range(offset, offset + limit - 1);
    var list = _mapList(data);
    if (!hasTypeCol) {
      list = ListingsSchemaSupport.filterByListingType(
        items: list,
        listingType: filter.listingType,
        readType: (e) => e.listingType,
      );
    }
    if (filter.locationMode == 'nearby') {
      final anchor = (filter.nearbyCity ?? filter.city)?.trim();
      if (anchor != null && anchor.isNotEmpty) {
        final needle = anchor.toLowerCase();
        list = [...list]..sort((a, b) {
            int rank(String? c) {
              if (c == null || c.isEmpty) return 2;
              return c.toLowerCase().contains(needle) ? 0 : 1;
            }
            return rank(a.city).compareTo(rank(b.city));
          });
      }
    }
    return list;
  }

  List<Listing> _mapList(List<dynamic> data) {
    return data.map((e) => Listing.fromMap(Map<String, dynamic>.from(e as Map))).toList();
  }
}