import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/utils/aura_validators.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/product.dart';
import '../../../view_models/aura_app_state.dart';

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key, this.existingProduct});

  final Product? existingProduct;

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _embroideryCtrl;

  late String _category;
  late String _fabric;
  late ProductAvailability _availability;
  late bool _isFeatured;
  late List<String> _selectedSizes;
  late List<ProductColorOption> _selectedColors;
  late List<String> _imagePaths;

  static const _categories = [
    'Bridal',
    'Luxury Formal',
    'Luxury Pret',
    'Casual',
    'Unstitched',
  ];

  static const _fabrics = [
    'Pure Raw Silk',
    'Crinkled Chiffon',
    'Silk Organza',
    'Combed Lawn',
    'Micro Velvet',
  ];

  static const _allSizes = ['XS', 'S', 'M', 'L', 'XL'];

  static const _allColors = [
    ProductColorOption(name: 'Deep Burgundy', hexValue: 0xFF633C40),
    ProductColorOption(name: 'Warm Ivory', hexValue: 0xFFF8F4EE),
    ProductColorOption(name: 'Champagne Beige', hexValue: 0xFFE9DED2),
    ProductColorOption(name: 'Muted Taupe', hexValue: 0xFFA88B78),
    ProductColorOption(name: 'Espresso Charcoal', hexValue: 0xFF282522),
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.existingProduct;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _priceCtrl = TextEditingController(
      text: p != null ? p.pricePkr.toStringAsFixed(0) : '',
    );
    _stockCtrl = TextEditingController(text: p?.stock.toString() ?? '6');
    _embroideryCtrl = TextEditingController(text: p?.embroidery ?? '');
    _category = p?.category ?? 'Luxury Formal';
    _fabric = p?.fabric ?? 'Pure Raw Silk';
    _availability = p?.availability ?? ProductAvailability.inStock;
    _isFeatured = p?.isFeatured ?? false;
    _selectedSizes = List<String>.from(p?.sizes ?? const ['S', 'M', 'L']);
    _selectedColors = List<ProductColorOption>.from(
      p?.colors ?? [_allColors.first, _allColors[1]],
    );
    _imagePaths = List<String>.from(p?.imageUrls ?? const []);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _embroideryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final picker = ImagePicker();
      final files = await picker.pickMultiImage(
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (files.isNotEmpty && mounted) {
        setState(() {
          for (final f in files) {
            if (_imagePaths.length < 6) {
              _imagePaths.add(f.path);
            }
          }
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open photo library.')),
      );
    }
  }

  Future<void> _save({required ProductStatus status}) async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final existing = widget.existingProduct;
    final stock = int.parse(_stockCtrl.text.trim());
    final resolvedStatus = (status == ProductStatus.published && stock == 0)
        ? ProductStatus.soldOut
        : status;

    final product = Product(
      id: existing?.id ?? 'prod_${now.millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      pricePkr: double.parse(_priceCtrl.text.trim()),
      category: _category,
      fabric: _fabric,
      embroidery: _embroideryCtrl.text.trim(),
      sizes: _selectedSizes.isNotEmpty ? _selectedSizes : const ['M'],
      colors: _selectedColors.isNotEmpty
          ? _selectedColors
          : [_allColors.first],
      stock: stock,
      imageUrls: _imagePaths,
      isFeatured: _isFeatured,
      status: resolvedStatus,
      availability: _availability,
      soldCount: existing?.soldCount ?? 0,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await context
        .read<AuraAppState>()
        .saveProduct(product, isNew: existing == null);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resolvedStatus == ProductStatus.draft
              ? '${product.name} saved as draft'
              : '${product.name} published to Customer Shop',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AuraResponsive.isDesktop(context);
    final isEditing = widget.existingProduct != null;

    final formColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Dress Photography
        _sectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Dress Photography', style: AuraTheme.headlineMd()),
                  const Spacer(),
                  Text(
                    '${_imagePaths.length} / 6 Photos',
                    style: AuraTheme.monoMd(color: AuraColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(AuraRadii.card),
                onTap: _pickImages,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AuraColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AuraRadii.card),
                    border: Border.all(
                      color: AuraColors.champagneGold,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AuraColors.champagneBeige,
                        child: Icon(
                          Icons.add_a_photo_outlined,
                          color: AuraColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Upload Dress Photos', style: AuraTheme.titleMd()),
                      const SizedBox(height: 2),
                      Text(
                        'Tap to choose from phone gallery for live Customer Shop display.',
                        textAlign: TextAlign.center,
                        style: AuraTheme.bodyMd(),
                      ),
                    ],
                  ),
                ),
              ),
              if (_imagePaths.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 108,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _imagePaths.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      return Stack(
                        children: [
                          SizedBox(
                            width: 82,
                            height: 108,
                            child: AuraImage(
                              imageUrl: _imagePaths[i],
                              borderRadius:
                                  BorderRadius.circular(AuraRadii.sm),
                            ),
                          ),
                          if (i == 0)
                            Positioned(
                              left: 4,
                              bottom: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AuraColors.espressoCharcoal,
                                  borderRadius:
                                      BorderRadius.circular(AuraRadii.pill),
                                ),
                                child: Text(
                                  'Cover',
                                  style: AuraTheme.labelSm(
                                    color: AuraColors.warmIvory,
                                  ).copyWith(fontSize: 9),
                                ),
                              ),
                            ),
                          Positioned(
                            right: 2,
                            top: 2,
                            child: InkWell(
                              onTap: () =>
                                  setState(() => _imagePaths.removeAt(i)),
                              child: const CircleAvatar(
                                radius: 11,
                                backgroundColor: AuraColors.espressoCharcoal,
                                child: Icon(
                                  Icons.close,
                                  size: 13,
                                  color: AuraColors.warmIvory,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AuraSpacing.md),

        // 2. Couture Details
        _sectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Couture Details', style: AuraTheme.headlineMd()),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameCtrl,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    AuraValidators.requiredField(v, 'product name'),
                decoration: const InputDecoration(
                  labelText: 'PRODUCT NAME',
                  hintText: 'Royal Burgundy Embroidered Suit',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    AuraValidators.requiredField(v, 'product description'),
                decoration: const InputDecoration(
                  labelText: 'PRODUCT DESCRIPTION',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      style: AuraTheme.monoMd(size: 14),
                      onChanged: (_) => setState(() {}),
                      validator: (v) =>
                          AuraValidators.positiveNumber(v, 'price'),
                      decoration: const InputDecoration(
                        labelText: 'PRICE IN PKR',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _categories.contains(_category)
                          ? _category
                          : _categories.first,
                      decoration: const InputDecoration(labelText: 'CATEGORY'),
                      items: _categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AuraSpacing.md),

        // 3. Variants & Craftsmanship
        _sectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Variants & Craftsmanship', style: AuraTheme.headlineMd()),
              const SizedBox(height: 14),
              Text(
                'AVAILABLE SIZES',
                style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _allSizes.map((s) {
                  final active = _selectedSizes.contains(s);
                  return FilterChip(
                    label: Text(s),
                    selected: active,
                    selectedColor: AuraColors.primary,
                    checkmarkColor: AuraColors.warmIvory,
                    labelStyle: AuraTheme.labelLg(
                      color: active
                          ? AuraColors.warmIvory
                          : AuraColors.onSurface,
                    ).copyWith(fontSize: 12),
                    onSelected: (val) => setState(() {
                      if (val) {
                        _selectedSizes.add(s);
                      } else if (_selectedSizes.length > 1) {
                        _selectedSizes.remove(s);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                'AVAILABLE COLORS',
                style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: _allColors.map((c) {
                  final active =
                      _selectedColors.any((item) => item.name == c.name);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (active && _selectedColors.length > 1) {
                        _selectedColors.removeWhere((i) => i.name == c.name);
                      } else if (!active) {
                        _selectedColors.add(c);
                      }
                    }),
                    child: Tooltip(
                      message: c.name,
                      child: Container(
                        width: 34,
                        height: 34,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active
                                ? AuraColors.primary
                                : AuraColors.outlineVariant,
                            width: active ? 2 : 1,
                          ),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(c.hexValue),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue:
                          _fabrics.contains(_fabric) ? _fabric : _fabrics.first,
                      decoration:
                          const InputDecoration(labelText: 'FABRIC TYPE'),
                      items: _fabrics
                          .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _fabric = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      style: AuraTheme.monoMd(size: 14),
                      validator: (v) =>
                          AuraValidators.nonNegativeInt(v, 'stock quantity'),
                      decoration:
                          const InputDecoration(labelText: 'STOCK QUANTITY'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _embroideryCtrl,
                decoration: const InputDecoration(
                  labelText: 'EMBROIDERY DETAILS',
                  hintText: 'Hand-knotted Champagne Zardozi & Pearl Tilla',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ProductAvailability>(
                initialValue: _availability,
                decoration: const InputDecoration(labelText: 'AVAILABILITY'),
                items: ProductAvailability.values
                    .map((a) => DropdownMenuItem(value: a, child: Text(a.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _availability = v);
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Featured Product', style: AuraTheme.titleMd()),
                subtitle: Text(
                  'Highlight on Customer Home & Shop',
                  style: AuraTheme.bodyMd(),
                ),
                value: _isFeatured,
                activeThumbColor: AuraColors.warmIvory,
                activeTrackColor: AuraColors.primary,
                onChanged: (v) => setState(() => _isFeatured = v),
              ),
            ],
          ),
        ),
      ],
    );

    final previewCard = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AuraColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AuraRadii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.visibility_outlined,
                  size: 18, color: AuraColors.primary),
              const SizedBox(width: 8),
              Text(
                'LIVE SHOP PREVIEW',
                style: AuraTheme.labelSm(color: AuraColors.primary)
                    .copyWith(letterSpacing: 1.2),
              ),
              const Spacer(),
              Text('Customer View', style: AuraTheme.bodyMd()),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AuraColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AuraRadii.lg),
              boxShadow: AuraShadows.silkCardDepth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 0.85,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AuraImage(
                        imageUrl:
                            _imagePaths.isNotEmpty ? _imagePaths.first : null,
                        archTop: true,
                      ),
                      if (_isFeatured)
                        Positioned(
                          left: 10,
                          top: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AuraColors.espressoCharcoal,
                              borderRadius:
                                  BorderRadius.circular(AuraRadii.pill),
                            ),
                            child: Text(
                              'FEATURED',
                              style: AuraTheme.labelSm(
                                color: AuraColors.warmIvory,
                              ).copyWith(fontSize: 9),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${_category.toUpperCase()} • ${_fabric.toUpperCase()}',
                  style: AuraTheme.labelSm(color: AuraColors.mutedTaupe),
                ),
                const SizedBox(height: 4),
                Text(
                  _nameCtrl.text.trim().isEmpty
                      ? 'Couture Dress Name'
                      : _nameCtrl.text.trim(),
                  style: AuraTheme.headlineMd().copyWith(fontSize: 19),
                ),
                const SizedBox(height: 4),
                Text(
                  _descCtrl.text.trim().isEmpty
                      ? 'Your description will preview here as customers browse.'
                      : _descCtrl.text.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AuraTheme.bodyMd(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      AuraFormatters.pkr(
                        double.tryParse(_priceCtrl.text.trim()) ?? 0,
                      ),
                      style: AuraTheme.monoMd(
                        color: AuraColors.primary,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    const AuraStatusBadge(
                      label: 'ADD',
                      tone: AuraBadgeTone.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Couture Piece' : 'Publish New Couture Piece',
          style: AuraTheme.headlineMd(),
        ),
        actions: [
          TextButton(
            onPressed: () => _save(status: ProductStatus.draft),
            child: const Text('SAVE DRAFT'),
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: () => _save(status: ProductStatus.published),
              child: const Text('PUBLISH'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AuraSpacing.pageMargin),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: formColumn),
                    const SizedBox(width: 20),
                    Expanded(flex: 5, child: previewCard),
                  ],
                )
              : Column(
                  children: [
                    formColumn,
                    const SizedBox(height: AuraSpacing.lg),
                    previewCard,
                    const SizedBox(height: AuraSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _save(status: ProductStatus.draft),
                            child: const Text('SAVE DRAFT'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () =>
                                _save(status: ProductStatus.published),
                            child: const Text('PUBLISH PRODUCT'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AuraColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AuraRadii.xl),
        boxShadow: AuraShadows.silkCardDepth,
      ),
      child: child,
    );
  }
}
