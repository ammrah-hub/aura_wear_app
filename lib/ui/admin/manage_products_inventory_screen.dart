import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/product.dart';
import '../../../view_models/aura_app_state.dart';
import 'add_edit_product_screen.dart';

class ManageProductsInventoryScreen extends StatefulWidget {
  const ManageProductsInventoryScreen({super.key});

  @override
  State<ManageProductsInventoryScreen> createState() =>
      _ManageProductsInventoryScreenState();
}

class _ManageProductsInventoryScreenState
    extends State<ManageProductsInventoryScreen> {
  final _searchCtrl = TextEditingController();
  String _filter = 'All';

  static const _filters = [
    'All',
    'Bridal',
    'Luxury Formal',
    'Luxury Pret',
    'Casual',
    'Low Stock',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final query = _searchCtrl.text.trim().toLowerCase();

    final products = state.allProducts.where((p) {
      if (_filter == 'Low Stock') {
        if (p.stock > 3) return false;
      } else if (_filter != 'All' &&
          p.category.toLowerCase() != _filter.toLowerCase()) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay =
            '${p.name} ${p.category} ${p.status.label} ${p.fabric}'.toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AuraSpacing.pageMargin,
        AuraSpacing.lg,
        AuraSpacing.pageMargin,
        110,
      ),
      children: [
        AuraEditorialHeading(
          eyebrow: 'CATALOG & STOCK CONTROL',
          title: 'Products &',
          italicAccent: 'Inventory',
          trailing: FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const AddEditProductScreen(),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('ADD PRODUCT'),
          ),
        ),
        const SizedBox(height: AuraSpacing.md),

        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search dress name, category, or status...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AuraRadii.pill),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AuraRadii.pill),
                    borderSide: BorderSide(
                      color: AuraColors.champagneGold.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${products.length} Products',
              style: AuraTheme.monoMd(color: AuraColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _filters.map((f) {
              final active = _filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: f == 'Low Stock'
                      ? Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: active ? AuraColors.warmIvory : AuraColors.error,
                        )
                      : null,
                  label: Text(f),
                  selected: active,
                  showCheckmark: false,
                  selectedColor:
                      f == 'Low Stock' ? AuraColors.error : AuraColors.primary,
                  backgroundColor: AuraColors.surfaceContainerLowest,
                  labelStyle: AuraTheme.labelLg(
                    color: active ? AuraColors.warmIvory : AuraColors.onSurface,
                  ).copyWith(fontSize: 12),
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AuraSpacing.lg),

        if (products.isEmpty)
          const AuraEmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No Matching Products',
            subtitle: 'Add a new couture piece or reset your inventory filters.',
          )
        else
          ...products.map((p) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AuraRadii.xl),
                boxShadow: AuraShadows.silkCardDepth,
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 72,
                        height: 92,
                        child: AuraImage(
                          imageUrl:
                              p.imageUrls.isNotEmpty ? p.imageUrls.first : null,
                          borderRadius: BorderRadius.circular(AuraRadii.card),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                AuraStatusBadge.fromStatus(p.status.label),
                                if (p.isLowStock)
                                  const AuraStatusBadge(
                                    label: 'Low Stock',
                                    tone: AuraBadgeTone.error,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(p.name, style: AuraTheme.titleMd()),
                            Text(
                              '${p.category} • ${AuraFormatters.pkr(p.pricePkr)}',
                              style: AuraTheme.monoMd(
                                color: AuraColors.primary,
                                size: 12,
                              ),
                            ),
                            Text(
                              'Sizes: ${p.sizes.join(', ')}',
                              style: AuraTheme.bodyMd(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AuraColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AuraRadii.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Decrease stock',
                              icon: const Icon(Icons.remove, size: 16),
                              onPressed: p.stock > 0
                                  ? () => state.adjustProductStock(p.id, -1)
                                  : null,
                            ),
                            Text(
                              'Stock: ${p.stock}',
                              style: AuraTheme.monoMd(
                                color: p.stock <= 3
                                    ? AuraColors.error
                                    : AuraColors.onSurface,
                                weight: FontWeight.w600,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Increase stock',
                              icon: const Icon(Icons.add, size: 16),
                              onPressed: () => state.adjustProductStock(p.id, 1),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => state.toggleProductStatus(p.id),
                        child: Text(
                          p.status == ProductStatus.published
                              ? 'Unpublish'
                              : 'Publish',
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit product',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                AddEditProductScreen(existingProduct: p),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete product',
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AuraColors.error,
                        ),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Product?'),
                              content: Text(
                                'Remove "${p.name}" from the catalog?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AuraColors.error,
                                  ),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await state.deleteProduct(p.id);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
