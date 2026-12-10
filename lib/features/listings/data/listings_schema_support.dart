import '../../../core/supabase/supabase_client.dart';

/// Detects whether `listing_type` / `rent_period` exist on live Supabase (migration may not be applied yet).
abstract final class ListingsSchemaSupport {
  static bool? _hasListingTypeColumn;

  static bool isMissingColumnError(Object error, String column) {
    final message = error.toString().toLowerCase();
    return message.contains('42703') ||
        message.contains('does not exist') && message.contains(column.toLowerCase());
  }

  /// Returns true when the DB has `listings.listing_type`.
  static Future<bool> hasListingTypeColumn() async {
    if (_hasListingTypeColumn != null) return _hasListingTypeColumn!;
    try {
      await supabase.from('listings').select('listing_type').limit(1);
      _hasListingTypeColumn = true;
    } catch (e) {
      if (isMissingColumnError(e, 'listing_type')) {
        _hasListingTypeColumn = false;
      } else {
        rethrow;
      }
    }
    return _hasListingTypeColumn!;
  }

  static void resetForTests() => _hasListingTypeColumn = null;

  static Map<String, dynamic> rowForInsert(Map<String, dynamic> row, {required bool hasListingTypeColumn}) {
    if (hasListingTypeColumn) return row;
    final copy = Map<String, dynamic>.from(row);
    final type = copy.remove('listing_type') as String? ?? 'sale';
    copy.remove('rent_period');
    if (type == 'rent') {
      final title = copy['title'] as String? ?? 'listing';
      if (!title.toLowerCase().startsWith('rent:')) {
        copy['title'] = 'Rent: $title';
      }
    }
    return copy;
  }

  static List<T> filterByListingType<T>({
    required List<T> items,
    required String? listingType,
    required String Function(T) readType,
  }) {
    if (listingType == null || listingType.isEmpty) return items;
    return items.where((e) => readType(e) == listingType).toList();
  }
}