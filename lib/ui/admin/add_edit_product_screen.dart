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
import 'dart:convert';
import 'package:http/http.dart' as http;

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
  final TextEditingController _customColorCtrl = TextEditingController();

  late String _category;
  late String _fabric;
  late ProductAvailability _availability;
  late bool _isFeatured;
  late bool _allowCustomStitching;
  late List<ProductColorOption> _selectedColors;
  late List<String> _imagePaths;

  static const _categories = [
    'Unstitched',
    'Bridal',
    'Luxury Formal',
    'Luxury Pret',
    'Casual',
  ];

  static const _fabrics = [
    'Pure Raw Silk',
    'Crinkled Chiffon',
    'Silk Organza',
    'Combed Lawn',
    'Micro Velvet',
  ];

  static const _presetPalette = [0xFF633C40, 0xFF9E111E, 0xFF1F4E3D, 0xFF1E293B, 0xFFD4AF37];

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
    _category = p?.category ?? 'Unstitched';
    _fabric = p?.fabric ?? 'Pure Raw Silk';
    _availability = p?.availability ?? ProductAvailability.inStock;
    _isFeatured = p?.isFeatured ?? false;
    _allowCustomStitching =
        p == null ? true : p.sizes.contains('Custom Stitching');
    _selectedColors = List<ProductColorOption>.from(
      p?.colors ??
          const [
            ProductColorOption(name: 'Royal Crimson', hexValue: 0xFF9E111E),
          ],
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
    _customColorCtrl.dispose();
    super.dispose();
  }

  void _addCustomColor() {
    final name = _customColorCtrl.text.trim();
    if (name.isEmpty) return;
    final hex = _presetPalette[_selectedColors.length % _presetPalette.length];
    setState(() {
      if (!_selectedColors.any((c) => c.name.toLowerCase() == name.toLowerCase())) {
        _selectedColors.add(ProductColorOption(name: name, hexValue: hex));
      }
      _customColorCtrl.clear();
    });
  }
  static const _imgbbKey = '96f9b530f6cb5741cee3b9de0ec9d603';

  Future<void> _pickImages() async {
    try {
      final picker = ImagePicker();
      final files = await picker.pickMultiImage(
        maxWidth: 1080,
        imageQuality: 80,
      );
      if (files.isEmpty || !mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Uploading dress photo to cloud...')),
      );

      var failed = 0;
      for (final f in files) {
        if (_imagePaths.length >= 6) break;
        try {
          final bytes = await f.readAsBytes();
          final response = await http
              .post(
                Uri.parse('https://api.imgbb.com/1/upload?key=$_imgbbKey'),
                body: {'image': base64Encode(bytes)},
              )
              .timeout(const Duration(seconds: 60));

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body)['data'];
            final imageUrl = (data['display_url'] ?? data['url']) as String;
            if (mounted) {
              setState(() => _imagePaths.add(imageUrl));
            }
          } else {
            failed++;
            debugPrint('imgbb upload failed: ${response.statusCode} ${response.body}');
          }
        } catch (e) {
          failed++;
          debugPrint('imgbb upload error: $e');
        }
      }

      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      if (failed > 0) {
        messenger.showSnackBar(
          SnackBar(content: Text('$failed photo(s) could not upload. Check internet and try again.')),
        );
      }
    } catch (e) {
      debugPrint('pick images error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload failed. Check internet connection.')),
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

    final tailoringOptions = <String>[
      'Unstitched',
      if (_allowCustomStitching) 'Custom Stitching',
    ];

    final product = Product(
      id: existing?.id ?? 'prod_${now.millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      pricePkr: double.parse(_priceCtrl.text.trim()),
      category: _category,
      fabric: _fabric,
      embroidery: _embroideryCtrl.text.trim(),
      sizes: tailoringOptions,
      colors: _selectedColors.isNotEmpty
          ? _selectedColors
          : const [ProductColorOption(name: 'Signature', hexValue: 0xFF633C40)],
      stock: stock,
      imageUrls: _imagePaths,
      isFeatured: _isFeatured,
      status: resolvedStatus,
      availability: _availability,
      soldCount: existing?.soldCount ?? 0,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      await context
          .read<AuraAppState>()
          .saveProduct(product, isNew: existing == null);
    } catch (e) {
      debugPrint('saveProduct error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save product: $e')),
      );
      return;
    }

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
                        'Tap to upload multiple dress photos from your gallery.',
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
                              borderRadius: BorderRadius.circular(AuraRadii.sm),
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
hintText: 'Royal Burgundy Embroidered 3-Pc',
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
TextFormField(
controller: _priceCtrl,
keyboardType: TextInputType.number,
style: AuraTheme.monoMd(size: 14),
onChanged: (_) => setState(() {}),
validator: (v) => AuraValidators.positiveNumber(v, 'price'),
decoration: const InputDecoration(
labelText: 'UNSTITCHED PRICE IN PKR',
),
),
const SizedBox(height: 12),
DropdownButtonFormField(
initialValue: _categories.contains(_category)
? _category
: _categories.first,
isExpanded: true,
decoration: const InputDecoration(labelText: 'CATEGORY'),
items: _categories
.map((c) => DropdownMenuItem(value: c, child: Text(c)))
.toList(),
onChanged: (v) {
if (v != null) setState(() => _category = v);
},
),
],
),
),
const SizedBox(height: AuraSpacing.md),
// 3. Tailoring Options & Custom Colors
_sectionCard(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('Tailoring & Custom Colors', style: AuraTheme.headlineMd()),
const SizedBox(height: 10),
SwitchListTile(
contentPadding: EdgeInsets.zero,
title: Text('Allow Custom Stitching (Optional)',
style: AuraTheme.titleMd()),
subtitle: Text(
_allowCustomStitching
? 'Customers can buy Unstitched OR add Custom Stitching'
: 'Sold as Unstitched Fabric Only',
style: AuraTheme.bodyMd(),
),
value: _allowCustomStitching,
activeThumbColor: AuraColors.warmIvory,
activeTrackColor: AuraColors.primary,
onChanged: (v) => setState(() => _allowCustomStitching = v),
),
const Divider(height: 20),
Text(
'AVAILABLE COLORS (TYPE & ADD)',
style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
),
const SizedBox(height: 8),
Row(
children: [
Expanded(
child: TextField(
controller: _customColorCtrl,
onSubmitted: (_) => _addCustomColor(),
decoration: const InputDecoration(
hintText: 'e.g. Emerald Green, Maroon, Ivory',
),
),
),
const SizedBox(width: 8),
FilledButton(
onPressed: _addCustomColor,
child: const Text('ADD'),
),
],
),
const SizedBox(height: 10),
Wrap(
spacing: 8,
runSpacing: 6,
children: _selectedColors.map((c) {
return Chip(
label: Text(c.name),
deleteIcon: const Icon(Icons.close, size: 16),
onDeleted: _selectedColors.length > 1
? () => setState(() => _selectedColors.remove(c))
: null,
);
}).toList(),
),
const SizedBox(height: 14),
DropdownButtonFormField(
initialValue:
_fabrics.contains(_fabric) ? _fabric : _fabrics.first,
isExpanded: true,
decoration: const InputDecoration(labelText: 'FABRIC TYPE'),
items: _fabrics
.map((f) => DropdownMenuItem(value: f, child: Text(f)))
.toList(),
onChanged: (v) {
if (v != null) setState(() => _fabric = v);
},
),
const SizedBox(height: 12),
TextFormField(
controller: _stockCtrl,
keyboardType: TextInputType.number,
style: AuraTheme.monoMd(size: 14),
validator: (v) =>
AuraValidators.nonNegativeInt(v, 'stock quantity'),
decoration: const InputDecoration(labelText: 'STOCK QUANTITY'),
),
const SizedBox(height: 12),
TextFormField(
controller: _embroideryCtrl,
decoration: const InputDecoration(
labelText: 'EMBROIDERY DETAILS',
hintText: 'Hand-knotted Champagne Zardozi & Pearl Tilla',
),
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
return Scaffold(
appBar: AppBar(
title: Text(
isEditing ? 'Edit Couture Piece' : 'Publish New Couture Piece',
style: AuraTheme.headlineMd(),
),
actions: [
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
child: Column(
children: [
formColumn,
const SizedBox(height: AuraSpacing.lg),
SizedBox(
width: double.infinity,
child: FilledButton(
onPressed: () => _save(status: ProductStatus.published),
child: const Text('PUBLISH TO STORE'),
),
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