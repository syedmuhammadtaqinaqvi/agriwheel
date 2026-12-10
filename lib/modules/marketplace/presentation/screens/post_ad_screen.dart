import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/machinery_categories.dart';
import '../../../../core/constants/pakistan_cities.dart';
import '../../../../core/providers/auth_session_provider.dart';
import '../../../../core/services/app_messenger.dart';
import '../../../../core/services/home_refresh_bus.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_picker_field.dart';
import '../../../../core/widgets/home_brand_header.dart';
import '../../../../core/widgets/responsive_body.dart';
import '../../../../features/listings/data/listing_media_repository.dart';
import '../../../../features/listings/data/seller_listings_repository.dart';

class PostAdScreen extends StatefulWidget {
  const PostAdScreen({
    super.key,
    this.initialListingType = 'sale',
    this.initialCategory = 'Tractors',
    this.initialRentPeriod = 'month',
  });

  final String initialListingType;
  final String initialCategory;
  final String? initialRentPeriod;

  @override
  State<PostAdScreen> createState() => _PostAdScreenState();
}

class _PostAdScreenState extends State<PostAdScreen> {
  late String _category;
  late String _listingType;
  late String _rentPeriod;
  final _price = TextEditingController();
  String _city = PakistanCities.defaultCity;
  final _description = TextEditingController();
  final _picker = ImagePicker();
  final _photos = <_PickedPhoto>[];
  bool _publishing = false;

  @override
  void initState() {
    super.initState();
    _category = MachineryCategories.normalize(widget.initialCategory);
    _listingType = widget.initialListingType;
    _rentPeriod = widget.initialRentPeriod ?? 'month';
    _price.text = _listingType == 'rent' ? '30,000' : '3,450,000';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileCity = context.read<AuthSessionProvider>().profile?.city;
      if (profileCity != null && profileCity.isNotEmpty) {
        setState(() => _city = profileCity);
      }
    });
  }

  @override
  void dispose() {
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    if (_photos.length >= ListingMediaRepository.maxPhotos) {
      AppMessenger.info(context, 'Maximum ${ListingMediaRepository.maxPhotos} photos per listing.');
      return;
    }
    final batch = await _picker.pickMultiImage(imageQuality: 90);
    if (batch.isEmpty) return;
    final room = ListingMediaRepository.maxPhotos - _photos.length;
    for (final file in batch.take(room)) {
      final preview = await file.readAsBytes();
      setState(() => _photos.add(_PickedPhoto(file: file, preview: preview)));
    }
  }

  void _removePhoto(int index) {
    setState(() => _photos.removeAt(index));
  }

  Future<void> _publish() async {
    final auth = context.read<AuthSessionProvider>();
    final profile = auth.profile;
    if (profile == null || !profile.isSeller) {
      AppMessenger.info(context, 'Only seller accounts can post listings.', title: 'Seller only');
      return;
    }
    if (_photos.isEmpty) {
      AppMessenger.info(context, 'Add at least one photo of your machinery.');
      return;
    }
  final price = num.tryParse(_price.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (price <= 0) {
      AppMessenger.info(context, 'Enter a valid price.');
      return;
    }

    setState(() => _publishing = true);
    try {
      final media = const ListingMediaRepository();
      final urls = await media.uploadFromXFiles(_photos.map((p) => p.file).toList());
      final titlePrefix = _listingType == 'rent' ? 'Rent: ' : '';
      final desc = _description.text.trim();
      await const SellerListingsRepository().insertListing({
        'title': '$titlePrefix$_category listing',
        'category': _category,
        'price': price,
        'city': _city,
        'description': desc.isEmpty ? 'Posted on AgriWheel' : desc,
        'image_urls': urls,
        'listing_type': _listingType,
        if (_listingType == 'rent') 'rent_period': _rentPeriod,
      });
      if (!mounted) return;
      HomeRefreshBus.instance.bump();
      await AppMessenger.success(
        context,
        'Listing published with photos.',
        onDismiss: () {
          if (mounted) context.go(RouteNames.home);
        },
      );
    } catch (e) {
      if (!mounted) return;
      AppMessenger.error(context, e.toString());
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRent = _listingType == 'rent';
    final title = isRent ? 'Rent listing' : 'Post ad';

    return Scaffold(
      backgroundColor: AppColors.screenMuted,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnnotatedRegion(
            value: AgriAppBarOverlay.style,
            child: Material(
              color: AppColors.headerNavy,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: ResponsiveBody(
              safeTop: false,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32, top: AppSpacing.md),
                children: [
                  Text(
                    'Machine details',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.actionBlue),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isRent
                        ? 'List equipment for rent — photos help renters trust your ad.'
                        : 'Add clear photos and price — buyers contact you on WhatsApp or phone.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Photos', style: Theme.of(context).textTheme.labelLarge),
                      Text(
                        '${_photos.length} / ${ListingMediaRepository.maxPhotos}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      ..._photos.asMap().entries.map((e) => _PhotoThumb(
                            bytes: e.value.preview,
                            cover: e.key == 0,
                            onRemove: () => _removePhoto(e.key),
                          )),
                      if (_photos.length < ListingMediaRepository.maxPhotos)
                        _AddPhotoTile(onTap: _publishing ? null : _pickPhotos),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Listing type', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  _ChoiceRow(
                    options: const ['sale', 'rent'],
                    labels: const {'sale': 'For sale', 'rent': 'For rent'},
                    selected: _listingType,
                    onSelected: (v) {
                      setState(() {
                        _listingType = v;
                        if (v == 'rent' && _price.text.replaceAll(RegExp(r'[^0-9]'), '').length > 6) {
                          _price.text = '30,000';
                        } else if (v == 'sale' && _price.text.replaceAll(RegExp(r'[^0-9]'), '').length < 7) {
                          _price.text = '3,450,000';
                        }
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (isRent) ...[
                    Text('Rent period', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    _ChoiceRow(
                      options: const ['day', 'week', 'month'],
                      selected: _rentPeriod,
                      onSelected: (v) => setState(() => _rentPeriod = v),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  AppPickerField(
                    label: 'Category',
                    value: _category,
                    options: MachineryCategories.labels,
                    sheetTitle: 'Machinery category',
                    prefixIcon: Icons.category_outlined,
                    onChanged: (v) => setState(() => _category = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isRent ? 'Rent (PKR)' : 'Price (PKR)',
                      prefixText: 'Rs ',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppPickerField(
                    label: 'City',
                    value: _city,
                    options: PakistanCities.all,
                    prefixIcon: Icons.location_on_outlined,
                    onChanged: (v) => setState(() => _city = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _description,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    height: AppSpacing.fieldHeight,
                    child: FilledButton(
                      onPressed: _publishing ? null : _publish,
                      child: Text(_publishing ? 'Uploading photos…' : 'Publish listing'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickedPhoto {
  const _PickedPhoto({required this.file, required this.preview});
  final XFile file;
  final Uint8List preview;
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.labels,
  });

  final List<String> options;
  final Map<String, String>? labels;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final sel = selected == o;
        final label = labels?[o] ?? o;
        return FilterChip(
          label: Text(label),
          selected: sel,
          onSelected: (_) => onSelected(o),
          selectedColor: AppColors.actionBlue,
          checkmarkColor: AppColors.white,
          labelStyle: TextStyle(
            color: sel ? AppColors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          side: BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.35)),
        );
      }).toList(),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.bytes, required this.cover, required this.onRemove});

  final Uint8List bytes;
  final bool cover;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(bytes, fit: BoxFit.cover),
        ),
        if (cover)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accentYellow,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('Cover', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w500)),
            ),
          ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18, color: AppColors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black45,
            ),
          ),
        ),
      ],
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, color: AppColors.actionBlue),
            SizedBox(height: 4),
            Text('Add photos', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}