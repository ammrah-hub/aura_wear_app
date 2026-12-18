import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/product.dart';
import '../../../view_models/aura_app_state.dart';
import 'bag_screen.dart';
import 'checkout_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final _pageController = PageController();
  int _galleryIndex = 0;
  int _selectedColorIndex = 0;
  int _quantity = 1;

  // Unstitched vs Optional Stitching State
  bool _includeStitching = false;
  static const int _stitchingFeePkr = 2500;

  final _shirtLenCtrl = TextEditingController(text: '38');
  final _chestCtrl = TextEditingController(text: '19');
  final _waistCtrl = TextEditingController(text: '17');
  final _shalwarLenCtrl = TextEditingController(text: '39');
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _shirtLenCtrl.dispose();
    _chestCtrl.dispose();
    _waistCtrl.dispose();
    _shalwarLenCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _buildSelectionLabel() {
    if (!_includeStitching) return 'Unstitched';
    final notes = _notesCtrl.text.trim();
    final meas =
        'Stitched (L:${_shirtLenCtrl.text}" C:${_chestCtrl.text}" W:${_waistCtrl.text}" S:${_shalwarLenCtrl.text}")';
    return notes.isEmpty ? meas : '$meas • $notes';
  }

   void _handleAddToBag(AuraAppState state, Product product, String colorName, int colorHex, {bool goToCheckout = false}) {
    final selectionLabel = _buildSelectionLabel();

    state.addToBag(
      product,
      size: selectionLabel,
      colorName: colorName,
      colorHex: colorHex,
      quantity: _quantity,
    );

    if (goToCheckout) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const CheckoutScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _includeStitching
                ? 'Added ${product.name} + Bespoke Stitching to Bag'
                : 'Added ${product.name} (Unstitched) to Bag',
          ),
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final product = state.allProducts.cast<Product?>().firstWhere(
          (p) => p?.id == widget.productId,
          orElse: () => null,
        );

    if (product == null) {
      return Scaffold(
        body: SafeArea(
          child: AuraEmptyState(
            icon: Icons.checkroom_outlined,
            title: 'Piece Unavailable',
            subtitle: 'This couture piece is no longer in the catalog.',
            actionLabel: 'Back to Shop',
            onAction: () => Navigator.pop(context),
          ),
        ),
      );
    }

    final colors = product.colors.isNotEmpty
        ? product.colors
        : const [
            ProductColorOption(name: 'Deep Burgundy', hexValue: 0xFF633C40),
          ];
    final activeColor = colors[_selectedColorIndex.clamp(0, colors.length - 1)];
    final gallery = product.imageUrls.isNotEmpty ? product.imageUrls : const [''];
    final wishlisted = state.isWishlisted(product.id);
    final maxQty = product.stock > 0 ? product.stock : 1;
    
    final double effectiveUnitPrice =
        product.pricePkr + (_includeStitching ? _stitchingFeePkr : 0);

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Swipeable Image Gallery
                AspectRatio(
                  aspectRatio: 0.85,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AuraRadii.xl),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          itemCount: gallery.length,
                          onPageChanged: (i) => setState(() => _galleryIndex = i),
                          itemBuilder: (_, i) => AuraImage(
                            imageUrl: gallery[i],
                            placeholderIcon: Icons.checkroom,
                          ),
                        ),
                        Positioned(
                          right: 18,
                          bottom: 18,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AuraColors.espressoCharcoal.withValues(alpha: 0.78),
                              borderRadius: BorderRadius.circular(AuraRadii.pill),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.photo_library_outlined, size: 14, color: AuraColors.warmIvory),
                                const SizedBox(width: 6),
                                Text(
                                  '${_galleryIndex + 1} / ${gallery.length}',
                                  style: AuraTheme.monoMd(color: AuraColors.warmIvory, size: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 18,
                          bottom: 16,
                          child: Material(
                            color: AuraColors.warmIvory.withValues(alpha: 0.92),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: wishlisted ? 'Remove from wishlist' : 'Add to wishlist',
                              icon: Icon(
                                wishlisted ? Icons.favorite : Icons.favorite_border,
                                color: wishlisted ? AuraColors.primary : AuraColors.espressoCharcoal,
                              ),
                              onPressed: () => state.toggleWishlist(product.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(AuraSpacing.pageMargin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AuraStatusBadge(label: product.category, tone: AuraBadgeTone.neutral),
                          const SizedBox(width: 8),
                          const AuraStatusBadge(label: 'UNSTITCHED 3-PC', tone: AuraBadgeTone.primary),
                          const SizedBox(width: 8),
                          AuraStatusBadge.fromStatus(
                            product.stock > 0
                                ? (product.isLowStock ? 'Low Stock (${product.stock})' : 'In Stock')
                                : 'Sold Out',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(product.name, style: AuraTheme.headlineLg()),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            AuraFormatters.pkr(effectiveUnitPrice),
                            style: AuraTheme.headlineMd(color: AuraColors.primary),
                          ),
                          if (_includeStitching) ...[
                            const SizedBox(width: 8),
                            Text(
                              '(Includes Rs. $_stitchingFeePkr Stitching)',
                              style: AuraTheme.labelSm(color: AuraColors.mutedTaupe),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(product.description, style: AuraTheme.bodyLg()),
                      const SizedBox(height: AuraSpacing.lg),

                      // 2. UNSTITCHED VS OPTIONAL STITCHING SELECTOR CARD
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
color: AuraColors.surfaceContainerLowest,
borderRadius: BorderRadius.circular(AuraRadii.xl),
border: Border.all(
color: AuraColors.champagneGold.withValues(alpha: 0.45),
),
boxShadow: AuraShadows.silkCardDepth,
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'TAILORING PREFERENCE',
style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant)
.copyWith(letterSpacing: 1.3),
),
const SizedBox(height: 12),
// Option A: Unstitched
_TailoringOptionTile(
selected: !_includeStitching,
icon: Icons.layers_outlined,
title: 'Buy Unstitched Fabric',
subtitle: 'Original 3-piece unstitched ensemble',
priceTag: AuraFormatters.pkr(product.pricePkr),
onTap: () => setState(() => _includeStitching = false),
),
const SizedBox(height: 10),
// Option B: Add Custom Stitching
_TailoringOptionTile(
selected: _includeStitching,
icon: Icons.design_services_outlined,
title: 'Add Custom Atelier Stitching',
subtitle: 'Tailored to your exact measurements',
priceTag: '+ ${AuraFormatters.pkr(_stitchingFeePkr)}',
onTap: () => setState(() => _includeStitching = true),
),
// Expandable Measurements Form when Stitching is ON
AnimatedCrossFade(
duration: const Duration(milliseconds: 240),
crossFadeState: _includeStitching
? CrossFadeState.showSecond
: CrossFadeState.showFirst,
firstChild: const SizedBox.shrink(),
secondChild: Container(
margin: const EdgeInsets.only(top: 14),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: AuraColors.champagneBeige.withValues(alpha: 0.35),
borderRadius: BorderRadius.circular(AuraRadii.lg),
border: Border.all(
color: AuraColors.champagneGold.withValues(alpha: 0.5),
),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
const Icon(Icons.straighten, size: 16, color: AuraColors.primary),
const SizedBox(width: 6),
Text(
'YOUR MEASUREMENTS (INCHES)',
style: AuraTheme.labelSm(color: AuraColors.primary),
),
],
),
const SizedBox(height: 12),
Row(
children: [
Expanded(
child: _MeasurementField(
controller: _shirtLenCtrl,
label: 'Shirt Length',
),
),
const SizedBox(width: 10),
Expanded(
child: _MeasurementField(
controller: _chestCtrl,
label: 'Chest',
),
),
],
),
const SizedBox(height: 10),
Row(
children: [
Expanded(
child: _MeasurementField(
controller: _waistCtrl,
label: 'Waist',
),
),
const SizedBox(width: 10),
Expanded(
child: _MeasurementField(
controller: _shalwarLenCtrl,
label: 'Shalwar Length',
),
),
],
),
const SizedBox(height: 10),
TextField(
controller: _notesCtrl,
decoration: const InputDecoration(
labelText: 'Neckline / Sleeve / Fitting Notes (Optional)',
hintText: 'e.g., Boat neck, lace on daman...',
filled: true,
fillColor: AuraColors.surfaceContainerLowest,
),
),
],
),
),
),
const Divider(height: 28),
// Shade Selector
Row(
children: [
Text(
'SELECT SHADE',
style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
),
const Spacer(),
Text(
activeColor.name,
style: AuraTheme.bodyMd(color: AuraColors.primary),
),
],
),
const SizedBox(height: 10),
Wrap(
spacing: 4,
runSpacing: 4,
children: List.generate(colors.length, (i) {
final c = colors[i];
final active = i == _selectedColorIndex;
return InkWell(
customBorder: const CircleBorder(),
onTap: () => setState(() => _selectedColorIndex = i),
child: SizedBox(
width: 44,
height: 44,
child: Center(
child: Container(
width: 34,
height: 34,
padding: const EdgeInsets.all(3),
decoration: BoxDecoration(
shape: BoxShape.circle,
border: Border.all(
color: active ? AuraColors.primary : AuraColors.outlineVariant,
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
),
);
}),
),
const SizedBox(height: 16),
// Quantity Row
Row(
children: [
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'QUANTITY',
style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
),
Text(
'${product.stock} pieces available',
style: AuraTheme.bodyMd(),
),
],
),
),
Container(
decoration: BoxDecoration(
color: AuraColors.surfaceContainerLow,
borderRadius: BorderRadius.circular(AuraRadii.pill),
),
child: Row(
children: [
IconButton(
icon: const Icon(Icons.remove, size: 18),
onPressed: _quantity > 1
? () => setState(() => _quantity--)
: null,
),
Text(
'$_quantity',
style: AuraTheme.monoMd(weight: FontWeight.w600),
),
IconButton(
icon: const Icon(Icons.add, size: 18),
onPressed: _quantity < maxQty
? () => setState(() => _quantity++)
: null,
),
],
),
),
],
),
],
),
),
const SizedBox(height: AuraSpacing.lg),
// 3. Action Buttons
Row(
children: [
Expanded(
child: OutlinedButton.icon(
onPressed: product.stock > 0
? () => _handleAddToBag(state, product, activeColor.name, activeColor.hexValue)
: null,
icon: const Icon(Icons.shopping_bag_outlined, size: 18),
label: const Text('ADD TO BAG'),
),
),
const SizedBox(width: 12),
Expanded(
child: FilledButton(
onPressed: product.stock > 0
? () => _handleAddToBag(
state,
product,
activeColor.name,
activeColor.hexValue,
goToCheckout: true,
)
: null,
child: const Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Text('ORDER NOW'),
SizedBox(width: 6),
Icon(Icons.arrow_forward, size: 17),
],
),
),
),
],
),
const SizedBox(height: AuraSpacing.lg),
// 4. Specifications
Text('Atelier Specifications', style: AuraTheme.headlineMd()),
const SizedBox(height: AuraSpacing.sm),
_SpecAccordion(
initiallyExpanded: true,
icon: Icons.texture_outlined,
title: 'Fabric & Embroidery',
body:
'Fabric: ${product.fabric}. Craftsmanship: ${product.embroidery.isNotEmpty ? product.embroidery : 'Hand-finished in the Aura Wear studio.'}',
),
const SizedBox(height: 8),
const _SpecAccordion(
icon: Icons.local_shipping_outlined,
title: 'Stitching & Delivery Timeline',
body:
'Unstitched orders dispatch within 24 hours. Custom stitched ensembles take 5–7 business days for master tailoring.',
),
],
),
),
],
),
),
SafeArea(
bottom: false,
child: AuraGlassPillHeader(
subtitle: 'Couture Detail',
leadingIcon: Icons.arrow_back,
leadingTooltip: 'Back',
onLeadingPressed: () => Navigator.pop(context),
trailing: AuraBagActionButton(
count: state.bagItemCount,
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => const BagScreen(asStandalone: true),
),
);
},
),
),
),
],
),
);
}
}
class _TailoringOptionTile extends StatelessWidget {
const _TailoringOptionTile({
required this.selected,
required this.icon,
required this.title,
required this.subtitle,
required this.priceTag,
required this.onTap,
});
final bool selected;
final IconData icon;
final String title;
final String subtitle;
final String priceTag;
final VoidCallback onTap;
@override
Widget build(BuildContext context) {
return InkWell(
borderRadius: BorderRadius.circular(AuraRadii.lg),
onTap: onTap,
child: AnimatedContainer(
duration: const Duration(milliseconds: 180),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: selected
? AuraColors.primary.withValues(alpha: 0.08)
: AuraColors.surfaceContainerLow,
borderRadius: BorderRadius.circular(AuraRadii.lg),
border: Border.all(
color: selected ? AuraColors.primary : AuraColors.outlineVariant,
width: selected ? 1.8 : 1,
),
),
child: Row(
children: [
Icon(
selected ? Icons.radio_button_checked : Icons.radio_button_off,
color: selected ? AuraColors.primary : AuraColors.mutedTaupe,
),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(title, style: AuraTheme.titleMd()),
Text(subtitle, style: AuraTheme.bodyMd(color: AuraColors.mutedTaupe)),
],
),
),
Text(
priceTag,
style: AuraTheme.monoMd(
color: selected ? AuraColors.primary : AuraColors.espressoCharcoal,
weight: FontWeight.w700,
),
),
],
),
),
);
}
}
class _MeasurementField extends StatelessWidget {
const _MeasurementField({required this.controller, required this.label});
final TextEditingController controller;
final String label;
@override
Widget build(BuildContext context) {
return TextField(
controller: controller,
keyboardType: TextInputType.number,
decoration: InputDecoration(
labelText: label,
suffixText: 'in',
filled: true,
fillColor: AuraColors.surfaceContainerLowest,
contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
),
);
}
}
class _SpecAccordion extends StatelessWidget {
const _SpecAccordion({
required this.icon,
required this.title,
required this.body,
this.initiallyExpanded = false,
});
final IconData icon;
final String title;
final String body;
final bool initiallyExpanded;
@override
Widget build(BuildContext context) {
return Container(
decoration: BoxDecoration(
color: AuraColors.surfaceContainerLowest,
borderRadius: BorderRadius.circular(AuraRadii.card),
border: Border.all(color: AuraColors.champagneGold.withValues(alpha: 0.3)),
),
child: ExpansionTile(
initiallyExpanded: initiallyExpanded,
shape: const Border(),
leading: Icon(icon, color: AuraColors.primary),
title: Text(title, style: AuraTheme.titleMd()),
childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
children: [
Align(
alignment: Alignment.centerLeft,
child: Text(body, style: AuraTheme.bodyMd()),
),
],
),
);
}
}