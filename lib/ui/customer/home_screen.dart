import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../data/models/product.dart';
import '../../../view_models/aura_app_state.dart';
import 'product_details_screen.dart';
import 'widgets/couture_product_card.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({
    super.key,
    required this.onExploreShop,
    required this.onOpenStitching,
    required this.onOpenBag,
    required this.onOpenDrawer,
  });

  final VoidCallback onExploreShop;
  final VoidCallback onOpenStitching;
  final VoidCallback onOpenBag;
  final VoidCallback onOpenDrawer;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedEditIndex = 0;
  late final AnimationController _runwayCtrl;

  static const _editorialStories = [
    (
      num: '(01)',
      chip: 'Noor Bridal',
      headline: 'there she\nshines.',
      tag: 'ISSUE NO. 01 • HAND-KNOTTED ZARDOZI',
      desc:
          'Heirloom pearl tilla, antique dabka, and sheer ivory organza crafted for royal celebrations.',
      accent: Color(0xFFB11226),
    ),
    (
      num: '(02)',
      chip: 'Zari Silk',
      headline: 'molten\nsilk.',
      tag: 'ISSUE NO. 02 • PURE HANDLOOM',
      desc:
          'Luminous raw silk ensembles tailored with deep crimson and antique champagne threadwork.',
      accent: Color(0xFF8C621E),
    ),
    (
      num: '(03)',
      chip: 'Bespoke',
      headline: 'cut to\nmeasure.',
      tag: 'ISSUE NO. 03 • ATELIER TAILORING',
      desc:
          'Order any ensemble unstitched or add custom hand-tailoring to your exact silhouette.',
      accent: Color(0xFF1F1B1A),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _runwayCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _runwayCtrl.dispose();
    super.dispose();
  }

  void _openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsScreen(productId: product.id),
      ),
    );
  }

  void _quickAdd(Product product) {
    context.read<AuraAppState>().addToBag(product);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} added to your bag')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final products = state.customerProducts;
    final bagCount = state.bagItemCount;
    final story = _editorialStories[_selectedEditIndex];
    final newArrivals = products.take(2).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // 1. AVANT-GARDE 3D RUNWAY HERO
              SliverToBoxAdapter(
                child: Container(
                  color: const Color(0xFF0C0B0B),
                  padding: const EdgeInsets.fromLTRB(20, 118, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFD4AF37),
                                width: 0.9,
                              ),
                            ),
                            child: Text(
                              'VOL. 26 // ATELIER ',
                              style: AuraTheme.monoMd(
                                color: const Color(0xFFD4AF37),
                                size: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: widget.onOpenStitching,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              color: const Color(0xFFB11226),
                              child: Text(
                                'BESPOKE STUDIO ↗',
                                style: AuraTheme.monoMd(
                                  color: Colors.white,
                                  size: 10,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'WHAT IS\nAURA WEAR',
                        style: AuraTheme.displayLg(color: Colors.white).copyWith(
                          fontSize: 42,
                          height: 0.96,
                          letterSpacing: -0.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Text(
                            '↗',
                            style: TextStyle(
                              color: Color(0xFFD4AF37),
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'UNSTITCHED COUTURE & BESPOKE TAILORING IN 3D PRECISION.',
                              style: AuraTheme.monoMd(
                                color: const Color(0xFFD4AF37),
                                size: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // 3D Floating Runway Lookbook Frame
                      AnimatedBuilder(
                        animation: _runwayCtrl,
                        builder: (context, child) {
                          final tiltY = (_runwayCtrl.value - 0.5) * 0.08;
                          final lift = math.sin(_runwayCtrl.value * math.pi) * 6;
                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..translateByDouble(0.0, -lift, 0.0, 1.0)
                              ..rotateY(tiltY),
                            child: child,
                          );
                        },
                        child: GestureDetector(
                          onTap: widget.onExploreShop,
                          child: Container(
                            height: 310,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                                width: 1,
                              ),
                              gradient: const RadialGradient(
                                center: Alignment(-0.2, -0.2),
                                radius: 1.1,
                                colors: [
                                  Color(0xFF4A1525),
                                  Color(0xFF1F1118),
                                  Color(0xFF0A090A),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFB11226)
                                      .withValues(alpha: 0.25),
                                  blurRadius: 32,
                                  offset: const Offset(0, 16),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Image.network(
                                    products.isNotEmpty &&
                                            products.first.imageUrls.isNotEmpty
                                        ? products.first.imageUrls.first
                                        : 'https://unsplash.com',
                                    fit: BoxFit.cover,
                                    color: Colors.black.withValues(alpha: 0.28),
                                    colorBlendMode: BlendMode.darken,
                                    errorBuilder: (_, __, ___) => const Center(
                                      child: Icon(
                                        Icons.checkroom,
size: 90,
color: Color(0xFFD4AF37),
),
),
),
),
Positioned.fill(
child: DecoratedBox(
decoration: BoxDecoration(
gradient: LinearGradient(
begin: Alignment.topCenter,
end: Alignment.bottomCenter,
colors: [
Colors.transparent,
Colors.black.withValues(alpha: 0.85),
],
stops: const [0.35, 1.0],
),
),
),
),
Positioned(
right: 12,
top: 20,
bottom: 20,
child: Column(
mainAxisAlignment:
MainAxisAlignment.spaceBetween,
children: List.generate(
12,
(i) => Container(
width: i % 3 == 0 ? 14 : 7,
height: 1,
color: Colors.white
.withValues(alpha: 0.35),
),
),
),
),
Positioned(
left: 14,
top: 14,
child: Text(
'(00) RUNWAY LOOK',
style: AuraTheme.monoMd(
color: Colors.white.withValues(alpha: 0.85),
size: 11,
),
),
),
Positioned(
left: 16,
right: 28,
bottom: 16,
child: Row(
crossAxisAlignment: CrossAxisAlignment.end,
children: [
Expanded(
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
Text(
'there she\nrose.',
style: AuraTheme.displayLg(
color: Colors.white,
italic: true,
).copyWith(
fontSize: 32,
height: 0.95,
),
),
const SizedBox(height: 6),
Text(
'Unstitched 3-Pc • Optional Custom Fit',
style: AuraTheme.monoMd(
color: const Color(0xFFD4AF37),
size: 11,
),
),
],
),
),
Container(
padding: const EdgeInsets.symmetric(
horizontal: 14,
vertical: 10,
),
color: Colors.white,
child: Text(
'SHOP EDIT →',
style: AuraTheme.monoMd(
color: Colors.black,
size: 11,
weight: FontWeight.w700,
),
),
),
],
),
),
],
),
),
),
),
const SizedBox(height: 22),
// Editorial Metrics Strip
Container(
padding: const EdgeInsets.only(top: 16),
decoration: BoxDecoration(
border: Border(
top: BorderSide(
color: Colors.white.withValues(alpha: 0.18),
),
),
),
child: Row(
children: [
Expanded(
child: _EditorialStat(
value: '${products.length}+',
label: 'COUTURE DESIGNS',
),
),
const Expanded(
child: _EditorialStat(
value: '100%',
label: 'CUSTOM STITCHING',
),
),
const Expanded(
child: _EditorialStat(
value: '48H',
label: 'EXPRESS DISPATCH',
),
),
],
),
),
],
),
),
),
// 2. MAGAZINE INDEX DIRECTORY
SliverToBoxAdapter(
child: Container(
color: const Color(0xFFFAF7F2),
padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'CURATED INDEX',
style: AuraTheme.monoMd(
color: AuraColors.mutedTaupe,
size: 11,
),
),
const SizedBox(height: 10),
Wrap(
spacing: 16,
runSpacing: 8,
children: [
_IndexTag(
num: '(01)',
label: 'Unstitched',
onTap: widget.onExploreShop,
),
_IndexTag(
num: '(02)',
label: 'Custom Stitching',
onTap: widget.onOpenStitching,
),
_IndexTag(
num: '(03)',
label: 'Bridal Silk',
onTap: widget.onExploreShop,
),
_IndexTag(
num: '(04)',
label: 'Formals',
onTap: widget.onExploreShop,
),
],
),
const SizedBox(height: 18),
const Divider(color: Color(0xFF1A1817), thickness: 1),
],
),
),
),
// 3. HIGH-CONTRAST EDITORIAL STORIES
SliverToBoxAdapter(
child: Padding(
padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
SingleChildScrollView(
scrollDirection: Axis.horizontal,
child: Row(
children: List.generate(_editorialStories.length, (i) {
final active = i == _selectedEditIndex;
return Padding(
padding: const EdgeInsets.only(right: 8),
child: GestureDetector(
onTap: () =>
setState(() => _selectedEditIndex = i),
child: AnimatedContainer(
duration: const Duration(milliseconds: 220),
padding: const EdgeInsets.symmetric(
horizontal: 14,
vertical: 8,
),
decoration: BoxDecoration(
color: active
? const Color(0xFF0C0B0B)
: Colors.transparent,
border: Border.all(
color: const Color(0xFF0C0B0B),
),
),
child: Text(
'${_editorialStories[i].num} ${_editorialStories[i].chip.toUpperCase()}',
style: AuraTheme.monoMd(
color: active
? Colors.white
: const Color(0xFF0C0B0B),
size: 11,
weight: FontWeight.w600,
),
),
),
),
);
}),
),
),
const SizedBox(height: 14),
GestureDetector(
onTap: widget.onExploreShop,
child: AnimatedContainer(
duration: const Duration(milliseconds: 300),
width: double.infinity,
padding: const EdgeInsets.all(22),
decoration: BoxDecoration(
color: story.accent,
border: Border.all(
color: const Color(0xFF0C0B0B),
width: 1.5,
),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Expanded(
child: Text(
story.tag,
style: AuraTheme.monoMd(
color:
Colors.white.withValues(alpha: 0.9),
size: 10,
),
),
),
Text(
story.num,
style: AuraTheme.monoMd(
color: Colors.white,
size: 13,
weight: FontWeight.w700,
),
),
],
),
const SizedBox(height: 18),
Text(
story.headline,
style: AuraTheme.displayLg(
color: Colors.white,
italic: true,
).copyWith(fontSize: 40, height: 0.95),
),
const SizedBox(height: 12),
Text(
story.desc,
style: AuraTheme.bodyMd(
color: Colors.white.withValues(alpha: 0.92),
),
),
const SizedBox(height: 18),
Container(
padding: const EdgeInsets.symmetric(
horizontal: 14,
vertical: 8,
),
decoration: BoxDecoration(
border: Border.all(color: Colors.white),
),
child: Text(
'EXPLORE STORY →',
style: AuraTheme.monoMd(
color: Colors.white,
size: 11,
weight: FontWeight.w700,
),
),
),
],
),
),
),
],
),
),
),
// 4. ASYMMETRICAL LOOKBOOK DROPS
SliverPadding(
padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
sliver: SliverToBoxAdapter(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
crossAxisAlignment: CrossAxisAlignment.end,
children: [
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'(05) NEW ARRIVALS',
style: AuraTheme.monoMd(
color: const Color(0xFFB11226),
size: 11,
weight: FontWeight.w700,
),
),
const SizedBox(height: 4),
Text(
'The Edit.',
style: AuraTheme.displayLg(
color: const Color(0xFF0C0B0B),
italic: true,
).copyWith(fontSize: 34),
),
],
),
),
TextButton(
onPressed: widget.onExploreShop,
child: Text(
'VIEW ALL ↗',
style: AuraTheme.monoMd(
color: const Color(0xFF0C0B0B),
size: 12,
weight: FontWeight.w700,
),
),
),
],
),
const SizedBox(height: 16),
if (newArrivals.length >= 2)
Row(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Expanded(
child: CoutureProductCard(
product: newArrivals[0],
onTap: () => _openProduct(newArrivals[0]),
onQuickAdd: () => _quickAdd(newArrivals[0]),
),
),
const SizedBox(width: 14),
Expanded(
child: Padding(
padding: const EdgeInsets.only(top: 28),
child: CoutureProductCard(
product: newArrivals[1],
onTap: () => _openProduct(newArrivals[1]),
onQuickAdd: () => _quickAdd(newArrivals[1]),
),
),
),
],
)
else if (newArrivals.isNotEmpty)
CoutureProductCard(
product: newArrivals.first,
onTap: () => _openProduct(newArrivals.first),
onQuickAdd: () => _quickAdd(newArrivals.first),
),
if (products.isNotEmpty) ...[
const SizedBox(height: 24),
Center(
child: Text(
'UNSTITCHED STARTING AT ${AuraFormatters.pkr(products.map((p) => p.pricePkr).reduce((a, b) => a < b ? a : b))}',
style: AuraTheme.monoMd(
color: AuraColors.mutedTaupe,
size: 11,
),
),
),
],
],
),
),
),
],
),
// Floating Glass Pill Header
AuraGlassPillHeader(
subtitle: 'Couture Atelier',
leadingIcon: Icons.menu,
leadingTooltip: 'Open Atelier Menu',
onLeadingPressed: widget.onOpenDrawer,
trailing: AuraBagActionButton(
count: bagCount,
onPressed: widget.onOpenBag,
),
),
],
),
);
}
}
class _EditorialStat extends StatelessWidget {
const _EditorialStat({required this.value, required this.label});
final String value;
final String label;
@override
Widget build(BuildContext context) {
return Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
value,
style: AuraTheme.headlineLg(color: Colors.white).copyWith(
fontSize: 24,
fontWeight: FontWeight.w800,
),
),
const SizedBox(height: 2),
Text(
label,
style: AuraTheme.monoMd(
color: Colors.white.withValues(alpha: 0.65),
size: 9,
),
),
],
);
}
}
class _IndexTag extends StatelessWidget {
const _IndexTag({
required this.num,
required this.label,
required this.onTap,
});
final String num;
final String label;
final VoidCallback onTap;
@override
Widget build(BuildContext context) {
return GestureDetector(
onTap: onTap,
child: RichText(
text: TextSpan(
children: [
TextSpan(
text: '$num ',
style: AuraTheme.monoMd(
color: const Color(0xFFB11226),
size: 11,
weight: FontWeight.w700,
),
),
TextSpan(
text: label,
style: AuraTheme.headlineMd(color: const Color(0xFF0C0B0B))
.copyWith(fontSize: 17),
),
],
),
),
);
}
}