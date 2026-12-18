import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/order.dart';
import '../../../view_models/aura_app_state.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.orderId});

  final String orderId;

  int _stageIndex(OrderStatus status) {
    switch (status) {
      case OrderStatus.newOrder:
      case OrderStatus.pending:
        return 0;
      case OrderStatus.confirmed:
        return 1;
      case OrderStatus.preparing:
      case OrderStatus.inStitching:
      case OrderStatus.ready:
        return 2;
      case OrderStatus.dispatched:
        return 3;
      case OrderStatus.delivered:
        return 4;
      case OrderStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final order = state.allOrders.cast<AuraOrder?>().firstWhere(
          (o) => o?.id == orderId,
          orElse: () => null,
        );

    if (order == null) {
      return Scaffold(
        body: SafeArea(
          child: AuraEmptyState(
            icon: Icons.local_shipping_outlined,
            title: 'Order Not Found',
            subtitle: 'Unable to locate this order in your Atelier history.',
            actionLabel: 'Back',
            onAction: () => Navigator.pop(context),
          ),
        ),
      );
    }

    final currentStage = _stageIndex(order.status);
    final estDelivery = order.createdAt.add(
      Duration(days: order.deliveryMethod == DeliveryMethod.express ? 2 : 5),
    );

    final steps = [
      (
        'Order Placed',
        AuraFormatters.dateTime(order.createdAt),
        Icons.receipt_long_outlined,
      ),
      (
        'Order Confirmed',
        order.assignedTailorName != null
            ? 'Assigned to ${order.assignedTailorName}'
            : 'Atelier verification',
        Icons.verified_outlined,
      ),
      (
        'Preparing Your Order',
        order.tailorNotes.isNotEmpty
            ? order.tailorNotes
            : 'Artisans are completing zardozi finishing & steam press.',
        Icons.auto_awesome_outlined,
      ),
      (
        'Dispatched',
        'Courier handoff & tracking',
        Icons.local_shipping_outlined,
      ),
      (
        'Delivered',
        'Estimated ${AuraFormatters.shortDate(estDelivery)}',
        Icons.inventory_2_outlined,
      ),
    ];

    void openSupport() {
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
              Text('Atelier Concierge', style: AuraTheme.headlineMd()),
              const SizedBox(height: 6),
              Text(
                'Reference ${order.orderNumber} when contacting our client stylists.',
                style: AuraTheme.bodyMd(),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.call_outlined, color: AuraColors.primary),
                title: Text('+92 42 3576 1900', style: AuraTheme.monoMd()),
                subtitle: const Text('Mon–Sat • 10:00 AM – 8:00 PM PKT'),
              ),
              ListTile(
                leading: const Icon(Icons.mail_outline, color: AuraColors.primary),
                title: const Text('concierge@aurawear.pk'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(
              AuraSpacing.pageMargin,
              88,
              AuraSpacing.pageMargin,
              36,
            ),
            children: [
              const AuraEditorialHeading(
                eyebrow: 'ATELIER DISPATCH',
                title: 'Your Order',
                italicAccent: 'Journey',
              ),
              const SizedBox(height: AuraSpacing.lg),

              // Burgundy Metadata Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AuraColors.primary,
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                  boxShadow: AuraShadows.silkFloat,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ORDER ID',
                              style: AuraTheme.labelSm(
                                color: AuraColors.champagneBeige,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              order.orderNumber,
                              style: AuraTheme.monoMd(
                                color: AuraColors.warmIvory,
                                size: 15,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AuraColors.warmIvory,
                            borderRadius: BorderRadius.circular(AuraRadii.pill),
                          ),
                          child: Text(
                            order.status.label.toUpperCase(),
                            style: AuraTheme.labelSm(
                              color: AuraColors.espressoCharcoal,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white24, height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ORDER DATE',
                                style: AuraTheme.labelSm(
                                  color: AuraColors.champagneBeige,
                                ),
                              ),
                              Text(
                                AuraFormatters.shortDate(order.createdAt),
                                style: AuraTheme.bodyLg(
                                  color: AuraColors.warmIvory,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'EST. DELIVERY',
                                style: AuraTheme.labelSm(
                                  color: AuraColors.champagneBeige,
                                ),
                              ),
                              Text(
                                AuraFormatters.shortDate(estDelivery),
                                style: AuraTheme.bodyLg(
                                  color: AuraColors.warmIvory,
                                ),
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

              // Progress Timeline Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                  boxShadow: AuraShadows.silkCardDepth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Couture Progress', style: AuraTheme.headlineMd()),
                    const SizedBox(height: 16),
                    if (order.status == OrderStatus.cancelled)
                      const AuraStatusBadge(
                        label: 'Order Cancelled',
                        tone: AuraBadgeTone.error,
                      )
                    else
                      ...List.generate(steps.length, (i) {
                        final done = i < currentStage;
                        final active = i == currentStage;
                        final step = steps[i];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: (done || active)
                                        ? AuraColors.primary
                                        : AuraColors.surfaceContainerLow,
                                    border: Border.all(
                                      color: active
                                          ? AuraColors.champagneBeige
                                          : (done
                                              ? AuraColors.primary
                                              : AuraColors.outlineVariant),
                                      width: active ? 4 : 1,
                                    ),
                                  ),
                                  child: Icon(
                                    done ? Icons.check : step.$3,
                                    size: 16,
                                    color: (done || active)
                                        ? AuraColors.warmIvory
                                        : AuraColors.mutedTaupe,
                                  ),
                                ),
                                if (i < steps.length - 1)
                                  Container(
                                    width: 2,
                                    height: active ? 52 : 34,
                                    color: done
                                        ? AuraColors.primary
                                        : AuraColors.outlineVariant,
                                  ),
                              ],
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: active
                                    ? Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AuraColors.surfaceContainer,
                                          borderRadius: BorderRadius.circular(
                                            AuraRadii.card,
                                          ),
                                          border: Border.all(
                                            color: AuraColors.champagneGold
                                                .withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    step.$1,
                                                    style: AuraTheme.titleMd(),
                                                  ),
                                                ),
                                                const AuraStatusBadge(
                                                  label: 'ACTIVE',
                                                  tone: AuraBadgeTone.primary,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              step.$2,
                                              style: AuraTheme.bodyMd(),
                                            ),
                                          ],
                                        ),
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            step.$1,
                                            style: AuraTheme.titleMd(
                                              color: done
                                                  ? AuraColors.onSurface
                                                  : AuraColors.mutedTaupe,
                                            ),
                                          ),
                                          Text(
                                            step.$2,
                                            style: AuraTheme.bodyMd(),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: AuraSpacing.lg),

              // Ordered Pieces
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                  boxShadow: AuraShadows.silkCardDepth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ordered Pieces', style: AuraTheme.headlineMd()),
                    const SizedBox(height: 12),
                    ...order.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56,
                              height: 70,
                              child: AuraImage(
                                imageUrl: item.imageUrl,
                                borderRadius:
                                    BorderRadius.circular(AuraRadii.sm),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: AuraTheme.titleMd(),
                                  ),
                                  Text(
                                    'Size ${item.size} • ${item.colorName} • Qty ${item.quantity}',
                                    style: AuraTheme.bodyMd(),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              AuraFormatters.pkr(item.lineTotal),
                              style: AuraTheme.monoMd(
                                color: AuraColors.primary,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        Text('Total Payment (COD)', style: AuraTheme.titleMd()),
                        const Spacer(),
                        Text(
                          AuraFormatters.pkr(order.totalPkr),
                          style: AuraTheme.headlineMd(color: AuraColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AuraSpacing.lg),

              // Delivery Address
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined, color: AuraColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Delivery Address', style: AuraTheme.titleMd()),
                          const SizedBox(height: 2),
                          Text(
                            '${order.customerName} • ${order.customerPhone}',
                            style: AuraTheme.monoMd(size: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${order.deliveryAddress}, ${order.city} ${order.postalCode}',
                            style: AuraTheme.bodyMd(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AuraSpacing.lg),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: openSupport,
                      icon: const Icon(Icons.support_agent_outlined),
                      label: const Text('SUPPORT'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('SHOP MORE'),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 17),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          SafeArea(
            bottom: false,
            child: AuraGlassPillHeader(
              subtitle: 'Order Tracking',
              leadingIcon: Icons.arrow_back,
              leadingTooltip: 'Back',
              onLeadingPressed: () => Navigator.pop(context),
              trailing: CircleAvatar(
                radius: 18,
                backgroundColor: AuraColors.surfaceContainer,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: 'Atelier Concierge',
                  icon: const Icon(
                    Icons.support_agent_outlined,
                    size: 18,
                    color: AuraColors.primary,
                  ),
                  onPressed: openSupport,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
