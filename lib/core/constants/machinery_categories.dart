import 'package:flutter/material.dart';

/// Canonical marketplace machinery categories (filters, post ad, admin).
class MachineryCategory {
  const MachineryCategory({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

abstract final class MachineryCategories {
  static const List<MachineryCategory> all = [
    MachineryCategory(label: 'Tractors', icon: Icons.agriculture_outlined),
    MachineryCategory(label: 'Harvesters', icon: Icons.grass_outlined),
    MachineryCategory(label: 'Tillage', icon: Icons.landscape_outlined),
    MachineryCategory(label: 'Planters', icon: Icons.grid_on_outlined),
    MachineryCategory(
      label: 'Fertilizer sprayers',
      icon: Icons.water_drop_outlined,
    ),
    MachineryCategory(
      label: 'Transport vehicles',
      icon: Icons.local_shipping_outlined,
    ),
    MachineryCategory(label: 'Feeding systems', icon: Icons.pets_outlined),
    MachineryCategory(
      label: 'Municipal vehicle',
      icon: Icons.fire_truck_outlined,
    ),
  ];

  static List<String> get labels => all.map((e) => e.label).toList();

  static const String allLabel = 'All categories';

  static MachineryCategory? byLabel(String? label) {
    if (label == null || label.isEmpty) return null;
    final key = label.trim().toLowerCase();
    for (final c in all) {
      if (c.label.toLowerCase() == key) return c;
    }
    return null;
  }

  /// Maps legacy listing categories to the new set where possible.
  static String normalize(String? raw) {
    if (raw == null || raw.trim().isEmpty) return all.first.label;
    final direct = byLabel(raw);
    if (direct != null) return direct.label;
    final lower = raw.toLowerCase();
    if (lower.contains('tractor')) return 'Tractors';
    if (lower.contains('harvest')) return 'Harvesters';
    if (lower.contains('truck') || lower.contains('trolley') || lower.contains('transport')) {
      return 'Transport vehicles';
    }
    if (lower.contains('implement') || lower.contains('tillage')) return 'Tillage';
    if (lower.contains('planter')) return 'Planters';
    if (lower.contains('spray') || lower.contains('fertil')) return 'Fertilizer sprayers';
    if (lower.contains('feed')) return 'Feeding systems';
    if (lower.contains('municipal') || lower.contains('commercial')) {
      return 'Municipal vehicle';
    }
    return raw.trim();
  }
}