import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/machinery_categories.dart';
import '../../../../core/constants/pakistan_cities.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../features/listings/data/listings_repository.dart';

class MachineryFilterSheet extends StatefulWidget {
  const MachineryFilterSheet({
    super.key,
    required this.initial,
    this.profileCity,
  });

  final ListingsFilter initial;
  final String? profileCity;

  static Future<ListingsFilter?> show(
    BuildContext context, {
    required ListingsFilter initial,
    String? profileCity,
  }) {
    return showAppBottomSheet<ListingsFilter>(
      context,
      isScrollControlled: true,
      builder: (_) => MachineryFilterSheet(
        initial: initial,
        profileCity: profileCity,
      ),
    );
  }

  @override
  State<MachineryFilterSheet> createState() => _MachineryFilterSheetState();
}

class _MachineryFilterSheetState extends State<MachineryFilterSheet> {
  String? _category;
  late String _locationMode;
  String? _pickCity;
  String? _nearbyCity;

  @override
  void initState() {
    super.initState();
    _category = widget.initial.category;
    _locationMode = widget.initial.locationMode;
    _pickCity = widget.initial.city;
    _nearbyCity = widget.initial.nearbyCity ?? widget.profileCity;
  }

  ListingsFilter _buildFilter() {
    return widget.initial.copyWith(
      clearCategory: _category == null,
      category: _category,
      locationMode: _locationMode,
      nearbyCity: _nearbyCity,
      clearCity: _locationMode != 'city',
      city: _locationMode == 'city' ? _pickCity : null,
    );
  }

  void _apply() {
    Navigator.pop(context, _buildFilter());
  }

  void _clearAll() {
    setState(() {
      _category = null;
      _locationMode = 'all';
      _pickCity = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetShell(
      title: 'Filter machinery',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Category',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              TextButton(onPressed: _clearAll, child: const Text('Clear all')),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: const Text(MachineryCategories.allLabel),
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
                selectedColor: AppColors.actionBlue.withValues(alpha: 0.15),
                checkmarkColor: AppColors.actionBlue,
              ),
              ...MachineryCategories.all.map((c) {
                final on = _category == c.label;
                return FilterChip(
                  label: Text(c.label),
                  selected: on,
                  onSelected: (_) => setState(() => _category = c.label),
                  selectedColor: AppColors.actionBlue.withValues(alpha: 0.15),
                  checkmarkColor: AppColors.actionBlue,
                );
              }),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Location', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(
            'Nearby shows listings in your city first, then the rest of Pakistan.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          RadioListTile<String>(
            value: 'all',
            groupValue: _locationMode,
            onChanged: (v) => setState(() => _locationMode = v!),
            title: const Text('All Pakistan'),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
          RadioListTile<String>(
            value: 'nearby',
            groupValue: _locationMode,
            onChanged: _nearbyCity == null || _nearbyCity!.isEmpty
                ? null
                : (v) => setState(() => _locationMode = v!),
            title: Text(
              _nearbyCity != null && _nearbyCity!.isNotEmpty
                  ? 'Nearby — $_nearbyCity first'
                  : 'Nearby (set city in profile)',
            ),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
          RadioListTile<String>(
            value: 'city',
            groupValue: _locationMode,
            onChanged: (v) => setState(() => _locationMode = v!),
            title: const Text('Same city only'),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
          if (_locationMode == 'city') ...[
            const SizedBox(height: 8),
            _CityPickerRow(
              city: _pickCity ?? PakistanCities.defaultCity,
              onPick: (c) => setState(() => _pickCity = c),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Apply filters',
            onPressed: _apply,
          ),
        ],
      ),
    );
  }
}

class _CityPickerRow extends StatelessWidget {
  const _CityPickerRow({required this.city, required this.onPick});

  final String city;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        final picked = await showAppOptionPickerSheet(
          context,
          title: 'City',
          options: PakistanCities.all,
          selected: city,
        );
        if (picked != null) onPick(picked);
      },
      icon: const Icon(Icons.location_on_outlined),
      label: Text(city),
    );
  }
}