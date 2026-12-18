import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/product.dart';
import '../../../view_models/aura_app_state.dart';

class CoutureProductCard extends StatelessWidget {
  const CoutureProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onQuickAdd,
    this.archTop = false,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;
  final bool archTop;

  @override
  Widget build(BuildContext context) {
    final wishlisted = context.select<AuraAppState, bool>(
      (s) => s.isWishlisted(product.id),
    );

    return InkWell(
      borderRadius: BorderRadius.circular(AuraRadii.lg),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AuraColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AuraRadii.lg),
          boxShadow: AuraShadows.silkCardDepth,
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 0.78,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AuraImage(
                    imageUrl: product.imageUrls.isNotEmpty
                        ? product.imageUrls.first
                        : null,
                    archTop: archTop,
                    borderRadius: BorderRadius.circular(AuraRadii.card),
                  ),
                  if (product.isFeatured)
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AuraColors.espressoCharcoal
                              .withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(AuraRadii.pill),
                        ),
                        child: Text(
                          product.category.toUpperCase(),
                          style: AuraTheme.labelSm(color: AuraColors.warmIvory)
                              .copyWith(fontSize: 9),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Semantics(
                      toggled: wishlisted,
                      child: IconButton(
                        tooltip: wishlisted
                            ? 'Remove ${product.name} from wishlist'
                            : 'Add ${product.name} to wishlist',
                        onPressed: () =>
                            context.read<AuraAppState>().toggleWishlist(product.id),
                        icon: CircleAvatar(
                          radius: 15,
                          backgroundColor:
                              AuraColors.warmIvory.withValues(alpha: 0.92),
                          child: Icon(
                            wishlisted ? Icons.favorite : Icons.favorite_border,
                            size: 16,
                            color: wishlisted
                                ? AuraColors.primary
                                : AuraColors.espressoCharcoal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product.fabric.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuraTheme.labelSm(color: AuraColors.mutedTaupeText)
                  .copyWith(fontSize: 10, letterSpacing: 1.0),
            ),
            const SizedBox(height: 3),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuraTheme.titleMd(),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AuraFormatters.pkr(product.pricePkr),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuraTheme.monoMd(
                      color: AuraColors.primary,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Quick add ${product.name} to bag',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: product.stock > 0 ? onQuickAdd : null,
                  icon: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: product.stock > 0
                          ? AuraColors.primary
                          : AuraColors.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add,
                      size: 18,
                      color: product.stock > 0
                          ? AuraColors.warmIvory
                          : AuraColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
