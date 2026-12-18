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
import 'widgets/couture_product_card.dart';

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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final allProducts = state.customerProducts;
    final filtered = _filterProducts(allProducts);
    final categories = ['All', ...state.categories.map((c) => c.name)];
    final cols = AuraResponsive.productColumns(context);

    final spotlight = filtered.isNotEmpty ? filtered.first : null;
    final remaining = filtered.length > 1 ? filtered.sublist(1) : <Product>[];

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AuraSpacing.pageMargin,
                84,
                AuraSpacing.pageMargin,
                16,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AuraEditorialHeading(
                      eyebrow: 'COUTURE COLLECTION',
                      title: 'Find Your',
                      italicAccent: 'Elegance',
                    ),
                    const SizedBox(height: AuraSpacing.md),
                    // Search + Filter + Sort Row
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'Search silk, zardozi, bridal...',
                              prefixIcon: const Icon(
                                Icons.search,
                                color: AuraColors.mutedTaupe,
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
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(AuraRadii.pill),
                                borderSide: BorderSide(
                                  color: AuraColors.champagneGold
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(AuraRadii.pill),
                                borderSide: BorderSide(
                                  color: AuraColors.champagneGold
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AuraColors.surfaceContainerLowest,
                          child: IconButton(
                            tooltip: 'Filter by fabric',
                            icon: Icon(
                              Icons.tune,
                              color: _fabricFilter != null
                                  ? AuraColors.primary
                                  : AuraColors.espressoCharcoal,
                            ),
                            onPressed: () => _openFilterSheet(allProducts),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AuraColors.primary,
                          child: IconButton(
                            tooltip: 'Change sort order',
                            icon: const Icon(
                              Icons.swap_vert,
                              color: AuraColors.warmIvory,
                            ),
                            onPressed: _cycleSort,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          '${filtered.length} Curated Pieces',
                          style: AuraTheme.monoMd(color: AuraColors.mutedTaupe),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _cycleSort,
                          icon: const Icon(Icons.expand_more, size: 16),
                          label: Text(
                            'Sort: ${_sort.label}',
                            style: AuraTheme.labelSm(color: AuraColors.primary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Category Tabs
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((cat) {
                          final active = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: active,
                              showCheckmark: false,
                              selectedColor: AuraColors.primary,
                              backgroundColor: AuraColors.surfaceContainerLowest,
                              labelStyle: AuraTheme.labelLg(
                                color: active
                                    ? AuraColors.warmIvory
                                    : AuraColors.onSurface,
                              ).copyWith(fontSize: 12),
                              shape: const StadiumBorder(),
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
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
              // Spotlight Arch Card
              if (spotlight != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AuraSpacing.pageMargin,
                    4,
                    AuraSpacing.pageMargin,
                    AuraSpacing.lg,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _SpotlightProductCard(
                      product: spotlight,
                      onTap: () => _openProduct(spotlight),
                      onAdd: () => _quickAdd(spotlight),
                    ),
                  ),
                ),

              // Product Grid
              if (remaining.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AuraSpacing.pageMargin,
                    0,
                    AuraSpacing.pageMargin,
                    110,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.62,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final p = remaining[index];
                        return CoutureProductCard(
                          product: p,
                          onTap: () => _openProduct(p),
                          onQuickAdd: () => _quickAdd(p),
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
    );
  }
}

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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AuraColors.surfaceContainer,
          borderRadius: BorderRadius.circular(AuraRadii.xl),
          boxShadow: AuraShadows.silkCardDepth,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              height: 155,
              child: AuraImage(
                imageUrl:
                    product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
                archTop: true,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SPOTLIGHT • ${product.category.toUpperCase()}',
                    style: AuraTheme.labelSm(color: AuraColors.primary)
                        .copyWith(letterSpacing: 1.0),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AuraTheme.headlineMd().copyWith(fontSize: 19),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AuraTheme.bodyMd(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AuraFormatters.pkr(product.pricePkr),
                          style: AuraTheme.monoMd(
                            color: AuraColors.primary,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        onPressed: product.stock > 0 ? onAdd : null,
                        icon: const Icon(Icons.shopping_bag_outlined, size: 15),
                        label: const Text('ADD'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
