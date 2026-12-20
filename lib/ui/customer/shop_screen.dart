import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/product.dart';
import '../../../view_models/aura_app_state.dart';
import 'product_details_screen.dart';

enum _ShopSort {
  featured('Featured'),
  priceLow('Price: Low–High'),
  priceHigh('Price: High–Low');

  const _ShopSort(this.label);
  final String label;
}

class CustomerShopScreen extends StatefulWidget {
  const CustomerShopScreen({
    super.key,
    required this.onOpenBag,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenBag;
  final VoidCallback onOpenDrawer;

  @override
  State<CustomerShopScreen> createState() => _CustomerShopScreenState();
}

class _CustomerShopScreenState extends State<CustomerShopScreen> {
  // ---- Palette (UI only) ----
  static const Color _ivory = Color(0xFFFAF7F2);
  static const Color _noir = Color(0xFF0C0B0B);
  static const Color _crimson = Color(0xFF9E111E);
  static const Color _gold = Color(0xFFD4AF37);

  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  _ShopSort _sort = _ShopSort.featured;
  String? _fabricFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filterProducts(List<Product> source) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = source.where((p) {
      if (_selectedCategory != 'All' &&
          p.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (_fabricFilter != null && p.fabric != _fabricFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${p.name} ${p.category} ${p.fabric} ${p.embroidery}'.toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _ShopSort.featured:
        filtered.sort((a, b) => (b.isFeatured ? 1 : 0) - (a.isFeatured ? 1 : 0));
      case _ShopSort.priceLow:
        filtered.sort((a, b) => a.pricePkr.compareTo(b.pricePkr));
      case _ShopSort.priceHigh:
        filtered.sort((a, b) => b.pricePkr.compareTo(a.pricePkr));
    }
    return filtered;
  }

  void _cycleSort() {
    setState(() {
      final values = _ShopSort.values;
      _sort = values[(_sort.index + 1) % values.length];
    });
  }

  void _openFilterSheet(List<Product> allProducts) {
    final fabrics = allProducts.map((p) => p.fabric).toSet().toList()..sort();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AuraColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AuraSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter by Fabric', style: AuraTheme.headlineMd()),
            const SizedBox(height: AuraSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All Fabrics'),
                  selected: _fabricFilter == null,
                  onSelected: (_) {
                    setState(() => _fabricFilter = null);
                    Navigator.pop(ctx);
                  },
                ),
                ...fabrics.map(
                  (f) => ChoiceChip(
                    label: Text(f),
                    selected: _fabricFilter == f,
                    onSelected: (_) {
                      setState(() => _fabricFilter = f);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AuraSpacing.md),
          ],
        ),
      ),
    );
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} added to bag')),
    );
  }

  // ---------- small style helpers ----------
  TextStyle _serif(
    double size, {
    Color? color,
    bool italic = false,
    FontWeight w = FontWeight.w300,
    double h = 1.05,
  }) =>
      AuraTheme.displayLg(color: color ?? _noir, italic: italic).copyWith(
        fontSize: size,
        fontWeight: w,
        height: h,
      );

  TextStyle _mono(double size, {Color? color, FontWeight w = FontWeight.w600}) =>
      AuraTheme.monoMd(color: color ?? _noir, size: size, weight: w);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final allProducts = state.customerProducts;
    final filtered = _filterProducts(allProducts);
    final categories = ['All', ...state.categories.map((c) => c.name)];
    final cols = math.max(2, AuraResponsive.productColumns(context));

    final spotlight = filtered.isNotEmpty ? filtered.first : null;
    final remaining = filtered.length > 1 ? filtered.sublist(1) : <Product>[];

    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: c, width: w),
        );

    return ColoredBox(
      color: _ivory,
      child: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ---------- HEADING ----------
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 90, 20, 0),
                  child: _Appear(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: _crimson,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('COUTURE COLLECTION', style: _mono(10)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text.rich(
                          TextSpan(
                            text: 'Find Your\n',
                            style: _serif(46),
                            children: [
                              TextSpan(
                                text: 'Elegance',
                                style: _serif(
                                  46,
                                  color: _crimson,
                                  italic: true,
                                  w: FontWeight.w400,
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

              // ---------- SEARCH / FILTER / SORT ----------
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: _Appear(
                    delay: const Duration(milliseconds: 100),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            cursorColor: _crimson,
                            decoration: InputDecoration(
                              hintText: 'Search silk, zardozi, bridal',
                              hintStyle: AuraTheme.bodyMd(
                                color: _noir.withValues(alpha: 0.4),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 15),
                              prefixIcon: Icon(
                                Icons.search,
                                size: 20,
                                color: _noir.withValues(alpha: 0.7),
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                              border: border(_gold.withValues(alpha: 0.8), 0.9),
                              enabledBorder:
                                  border(_gold.withValues(alpha: 0.8), 0.9),
                              focusedBorder: border(_noir, 1.4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 48,
                          height: 48,
                          color: _fabricFilter != null ? _crimson : _noir,
                          child: IconButton(
                            tooltip: 'Filter by fabric',
                            icon: const Icon(Icons.tune, color: Colors.white),
                            onPressed: () => _openFilterSheet(allProducts),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            border: Border.all(color: _noir, width: 1),
                          ),
                          child: IconButton(
                            tooltip: 'Change sort order',
                            icon: const Icon(Icons.swap_vert, color: _noir),
                            onPressed: _cycleSort,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------- CATEGORY PILLS + COUNT ----------
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: _Appear(
                    delay: const Duration(milliseconds: 180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: categories.map((cat) {
                              final active = _selectedCategory == cat;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedCategory = cat),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutCubic,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active ? _noir : Colors.transparent,
                                      border: Border.all(
                                        color: active
                                            ? _noir
                                            : _gold.withValues(alpha: 0.85),
                                        width: 0.9,
                                      ),
                                    ),
                                    child: AnimatedDefaultTextStyle(
                                      duration:
                                          const Duration(milliseconds: 260),
                                      style: _mono(
                                        10,
                                        color: active ? _ivory : _noir,
                                      ),
                                      child: Text(cat.toUpperCase()),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${filtered.length} PIECES',
                                style: _mono(
                                  10,
                                  color: AuraColors.mutedTaupe,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _cycleSort,
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _sort.label.toUpperCase(),
                                      style: _mono(10),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.expand_more,
                                      size: 16,
                                      color: _noir,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          height: 1,
                          color: _gold.withValues(alpha: 0.6),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AuraEmptyState(
                    icon: Icons.checkroom_outlined,
                    title: 'No Matching Couture Pieces',
                    subtitle:
                        'Try clearing your search or switching category filters.',
                    actionLabel: 'Reset Filters',
                    onAction: () => setState(() {
                      _searchController.clear();
                      _selectedCategory = 'All';
                      _fabricFilter = null;
                    }),
                  ),
                )
              else ...[
                // Spotlight
                if (spotlight != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    sliver: SliverToBoxAdapter(
                      child: _Appear(
                        key: ValueKey('spot_${spotlight.id}'),
                        dy: 36,
                        child: _SpotlightProductCard(
                          product: spotlight,
                          onTap: () => _openProduct(spotlight),
                          onAdd: () => _quickAdd(spotlight),
                        ),
                      ),
                    ),
                  ),

                // Product grid
                if (remaining.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        mainAxisSpacing: 24,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.62,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final p = remaining[index];
                          return _Appear(
                            key: ValueKey('card_${p.id}'),
                            delay: Duration(milliseconds: (index % cols) * 90),
                            child: _ShopCard(
                              product: p,
                              onTap: () => _openProduct(p),
                              onAdd: () => _quickAdd(p),
                            ),
                          );
                        },
                        childCount: remaining.length,
                      ),
                    ),
                  )
                else
                  const SliverToBoxAdapter(child: SizedBox(height: 110)),
              ],
            ],
          ),

          SafeArea(
            bottom: false,
            child: AuraGlassPillHeader(
              subtitle: 'Couture Atelier',
              leadingIcon: Icons.menu,
              leadingTooltip: 'Open Menu',
              onLeadingPressed: widget.onOpenDrawer,
              trailing: AuraBagActionButton(
                count: state.bagItemCount,
                onPressed: widget.onOpenBag,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// Reusable UI pieces
// ===========================================================================

class _SpotlightProductCard extends StatelessWidget {
  const _SpotlightProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    const noir = Color(0xFF0C0B0B);
    const crimson = Color(0xFF9E111E);
    const gold = Color(0xFFD4AF37);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: gold.withValues(alpha: 0.8), width: 0.9),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: crimson,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'SPOTLIGHT  •  ${product.category.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuraTheme.monoMd(
                      color: noir,
                      size: 9,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 340,
              width: double.infinity,
              child: AuraImage(
                imageUrl: product.imageUrls.isNotEmpty
                    ? product.imageUrls.first
                    : null,
                archTop: true,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AuraTheme.displayLg(color: noir).copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w300,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AuraFormatters.pkr(product.pricePkr),
                        style: AuraTheme.monoMd(
                          color: crimson,
                          size: 13,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: noir,
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(),
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  onPressed: product.stock > 0 ? onAdd : null,
                  icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                  label: const Text('ADD'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    const noir = Color(0xFF0C0B0B);
    const crimson = Color(0xFF9E111E);
    const gold = Color(0xFFD4AF37);
    final inStock = product.stock > 0;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: gold.withValues(alpha: 0.7),
                  width: 0.8,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AuraImage(
                    imageUrl: product.imageUrls.isNotEmpty
                        ? product.imageUrls.first
                        : null,
                    borderRadius: BorderRadius.zero,
                  ),
                  if (!inStock)
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        color: noir,
                        child: Text(
                          'SOLD OUT',
                          style: AuraTheme.monoMd(
                            color: Colors.white,
                            size: 9,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  if (inStock)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onAdd,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: noir,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AuraTheme.displayLg(color: noir).copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            AuraFormatters.pkr(product.pricePkr),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AuraTheme.monoMd(
              color: crimson,
              size: 11,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Fade + upward slide that plays when the widget first appears.
/// Items built later (e.g. while scrolling) animate when they appear, and
/// [delay] staggers neighbours.
class _Appear extends StatefulWidget {
  const _Appear({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.dy = 28,
  });

  final Widget child;
  final Duration delay;
  final double dy;

  @override
  State<_Appear> createState() => _AppearState();
}

class _AppearState extends State<_Appear> {
  bool _on = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _on = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: _on ? 1 : 0),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, widget.dy * (1 - v)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}