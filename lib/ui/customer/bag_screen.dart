import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../view_models/aura_app_state.dart';
import 'checkout_screen.dart';

class BagScreen extends StatefulWidget {
  const BagScreen({
    super.key,
    this.asStandalone = false,
    this.onContinueShopping,
    this.onOpenDrawer,
  });

  final bool asStandalone;
  final VoidCallback? onContinueShopping;
  final VoidCallback? onOpenDrawer;

  @override
  State<BagScreen> createState() => _BagScreenState();
}

class _BagScreenState extends State<BagScreen> {
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final items = state.bagItems;
    final subtotal = state.bagSubtotal;
    final discount = state.bagDiscountAmount;
    const deliveryFee = 1500.0;
    final total =
        items.isEmpty ? 0.0 : (subtotal - discount + deliveryFee).clamp(0.0, double.infinity);

    final body = Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(
            AuraSpacing.pageMargin,
            84,
            AuraSpacing.pageMargin,
            widget.asStandalone ? 32 : 110,
          ),
          children: [
            AuraEditorialHeading(
              eyebrow: 'ATELIER CURATIONS',
              title: 'Your',
              italicAccent: 'Selection',
              trailing: Text(
                '${state.bagItemCount} ${state.bagItemCount == 1 ? 'Piece' : 'Pieces'}',
                style: AuraTheme.monoMd(color: AuraColors.primary),
              ),
            ),
            const SizedBox(height: AuraSpacing.lg),

            if (items.isEmpty)
              AuraEmptyState(
                icon: Icons.shopping_bag_outlined,
                title: 'Your Bag Is Empty',
                subtitle:
                    'Explore the latest silk, organza, and bridal couture edits to curate your selection.',
                actionLabel: 'Continue Shopping',
                onAction: () {
                  if (widget.asStandalone) {
                    Navigator.pop(context);
                  } else {
                    widget.onContinueShopping?.call();
                  }
                },
              )
            else ...[
              ...items.map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AuraColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AuraRadii.xl),
                    boxShadow: AuraShadows.silkCardDepth,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 82,
                        height: 106,
                        child: AuraImage(
                          imageUrl: item.product.imageUrls.isNotEmpty
                              ? item.product.imageUrls.first
                              : null,
                          borderRadius: BorderRadius.circular(AuraRadii.card),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AuraTheme.titleMd(),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Remove item',
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () =>
                                      state.removeFromBag(item.key),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AuraColors.surfaceContainer,
                                    borderRadius: BorderRadius.circular(
                                      AuraRadii.pill,
                                    ),
                                  ),
                                  child: Text(
                                    'Size: ${item.size}',
                                    style: AuraTheme.monoMd(size: 11),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(item.colorHex),
                                    border: Border.all(
                                      color: AuraColors.outlineVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    item.colorName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AuraTheme.bodyMd(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    AuraFormatters.pkr(item.lineTotal),
                                    style: AuraTheme.monoMd(
                                      color: AuraColors.primary,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: AuraColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(
                                      AuraRadii.pill,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(Icons.remove, size: 16),
                                        onPressed: () => state.updateBagQuantity(
                                          item.key,
                                          -1,
                                        ),
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: AuraTheme.monoMd(
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(Icons.add, size: 16),
                                        onPressed:
                                            item.quantity < item.product.stock
                                                ? () => state.updateBagQuantity(
                                                      item.key,
                                                      1,
                                                    )
                                                : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  state.toggleWishlist(item.product.id);
                                  state.removeFromBag(item.key);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Saved to your Wishlist'),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.bookmark_outline,
                                  size: 16,
                                ),
                                label: const Text('Save for later'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: AuraSpacing.sm),
              // Promo Code
              Text(
                'ATELIER PRIVILEGE CODE',
                style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promoController,
                      decoration: InputDecoration(
                        hintText: 'Enter promo code (e.g. AURA10)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AuraRadii.pill),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AuraRadii.pill),
                          borderSide: BorderSide(
                            color:
                                AuraColors.champagneGold.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final ok = state.applyPromoCode(_promoController.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? '10% Atelier Privilege applied'
                                : 'Invalid code. Try AURA10.',
                          ),
                        ),
                      );
                    },
                    child: const Text('APPLY'),
                  ),
                ],
              ),
              if (state.appliedPromoCode.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: AuraColors.success,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '10% Atelier Privilege (${state.appliedPromoCode}) applied',
                      style: AuraTheme.bodyMd(color: AuraColors.success),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: state.removePromoCode,
                      child: const Text('Remove'),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AuraSpacing.lg),
              // Order Summary Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Summary', style: AuraTheme.headlineMd()),
                    const SizedBox(height: 14),
                    _summaryRow('Subtotal', AuraFormatters.pkr(subtotal)),
                    if (discount > 0) ...[
                      const SizedBox(height: 8),
                      _summaryRow(
                        'Privilege Discount (10%)',
                        '- ${AuraFormatters.pkr(discount)}',
                        valueColor: AuraColors.success,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _summaryRow(
                      'Insured Couture Delivery',
                      AuraFormatters.pkr(deliveryFee),
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Text('Total', style: AuraTheme.titleLg()),
                        const Spacer(),
                        Text(
                          AuraFormatters.pkr(total),
                          style: AuraTheme.headlineMd(color: AuraColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AuraSpacing.lg),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const CheckoutScreen(),
                      ),
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('PROCEED TO CHECKOUT'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    if (widget.asStandalone) {
                      Navigator.pop(context);
                    } else {
                      widget.onContinueShopping?.call();
                    }
                  },
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: const Text('Continue Shopping'),
                ),
              ),
            ],
          ],
        ),

        SafeArea(
          bottom: false,
          child: AuraGlassPillHeader(
            subtitle: 'Couture Bag',
            leadingIcon: widget.asStandalone ? Icons.arrow_back : Icons.menu,
            leadingTooltip: widget.asStandalone ? 'Back' : 'Open Menu',
            onLeadingPressed: widget.asStandalone
                ? () => Navigator.pop(context)
                : widget.onOpenDrawer,
            trailing: AuraBagActionButton(
              count: state.bagItemCount,
              onPressed: () {},
            ),
          ),
        ),
      ],
    );

    if (widget.asStandalone) {
      return Scaffold(body: body);
    }
    return body;
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Text(label, style: AuraTheme.bodyMd()),
        const Spacer(),
        Text(
          value,
          style: AuraTheme.monoMd(
            color: valueColor ?? AuraColors.onSurface,
            weight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
