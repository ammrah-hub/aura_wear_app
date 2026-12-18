import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/order.dart';
import '../../../view_models/aura_app_state.dart';

class AdminOrderDetailsScreen extends StatefulWidget {
  const AdminOrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<AdminOrderDetailsScreen> createState() =>
      _AdminOrderDetailsScreenState();
}

class _AdminOrderDetailsScreenState extends State<AdminOrderDetailsScreen> {
  OrderStatus? _pendingStatus;
  String? _pendingTailorId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final order = state.allOrders.cast<AuraOrder?>().firstWhere(
          (o) => o?.id == widget.orderId,
          orElse: () => null,
        );

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const AuraEmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order Not Found',
          subtitle: 'This order could not be located.',
        ),
      );
    }

    final selectedStatus = _pendingStatus ?? order.status;
    final tailors = state.tailors;
    final selectedTailor = _pendingTailorId ??
        (tailors.any((t) => t.uid == order.assignedTailorId)
            ? order.assignedTailorId
            : null);

    return Scaffold(
      appBar: AppBar(
        title: Text('Order ${order.orderNumber}', style: AuraTheme.headlineMd()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AuraSpacing.pageMargin),
        children: [
          Row(
            children: [
              AuraStatusBadge.fromStatus(order.status.label),
              const SizedBox(width: 10),
              Text(
                'Placed ${AuraFormatters.shortDate(order.createdAt)} • ${order.paymentMethod}',
                style: AuraTheme.monoMd(color: AuraColors.mutedTaupe, size: 12),
              ),
            ],
          ),
          const SizedBox(height: AuraSpacing.md),

          // 1. Burgundy Fulfillment Control Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AuraColors.primary,
              borderRadius: BorderRadius.circular(AuraRadii.xl),
              boxShadow: AuraShadows.silkFloat,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FULFILLMENT CONTROL',
                  style: AuraTheme.labelSm(color: AuraColors.champagneBeige),
                ),
                const SizedBox(height: 4),
                Text(
                  'Update Status & Assign Tailor',
                  style: AuraTheme.headlineMd(color: AuraColors.warmIvory),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<OrderStatus>(
                  initialValue: selectedStatus,
                  decoration: const InputDecoration(labelText: 'ORDER STATUS'),
                  items: OrderStatus.values
                      .map(
                        (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _pendingStatus = v),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  initialValue: selectedTailor,
                  decoration: const InputDecoration(labelText: 'TAILOR'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Unassigned'),
                    ),
                    ...tailors.map(
                      (t) => DropdownMenuItem<String?>(
                        value: t.uid,
                        child: Text(t.name),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _pendingTailorId = v),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AuraColors.espressoCharcoal,
                      foregroundColor: AuraColors.warmIvory,
                    ),
                    onPressed: () async {
                      await state.updateOrderStatus(order.id, selectedStatus);
                      if (selectedTailor != null) {
                        final tailor =
                            tailors.firstWhere((t) => t.uid == selectedTailor);
                        await state.assignTailorToOrder(
                          orderId: order.id,
                          tailorId: tailor.uid,
                          tailorName: tailor.name,
                        );
                      }
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Order ${order.orderNumber} updated to ${selectedStatus.label}',
                          ),
                        ),
                      );
                    },
                    child: const Text('UPDATE ORDER'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AuraSpacing.lg),

          // 2. Order Summary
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
                Text('Complete Order Summary', style: AuraTheme.headlineMd()),
                const SizedBox(height: 12),
                ...order.items.map(
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 52,
                          height: 66,
                          child: AuraImage(
                            imageUrl: i.imageUrl,
                            borderRadius: BorderRadius.circular(AuraRadii.sm),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(i.productName, style: AuraTheme.titleMd()),
                              Text(
                                'Size ${i.size} • ${i.colorName} • Qty ${i.quantity}',
                                style: AuraTheme.bodyMd(),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          AuraFormatters.pkr(i.lineTotal),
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
                _row('Subtotal', AuraFormatters.pkr(order.subtotalPkr)),
                const SizedBox(height: 6),
                _row('Delivery (${order.deliveryMethod.title})',
                    AuraFormatters.pkr(order.deliveryFee)),
                const Divider(height: 20),
                Row(
                  children: [
                    Text('Total (COD)', style: AuraTheme.titleLg()),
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

          // 3. Customer Contact & Delivery Address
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
                Text('Customer & Delivery', style: AuraTheme.headlineMd()),
                const SizedBox(height: 10),
                Text(order.customerName, style: AuraTheme.titleMd()),
                const SizedBox(height: 4),
                Text(order.customerPhone, style: AuraTheme.monoMd(size: 13)),
                Text(order.customerEmail, style: AuraTheme.bodyMd()),
                const Divider(height: 20),
                Text(
                  '${order.deliveryAddress}, ${order.city} ${order.postalCode}',
                  style: AuraTheme.bodyMd(color: AuraColors.onSurface),
                ),
              ],
            ),
          ),

          if (order.tailorNotes.isNotEmpty) ...[
            const SizedBox(height: AuraSpacing.lg),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AuraRadii.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TAILOR WORK NOTES',
                      style: AuraTheme.labelSm(color: AuraColors.primary)),
                  const SizedBox(height: 6),
                  Text(order.tailorNotes, style: AuraTheme.bodyLg()),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String val) => Row(
        children: [
          Text(label, style: AuraTheme.bodyMd()),
          const Spacer(),
          Text(val, style: AuraTheme.monoMd(weight: FontWeight.w600)),
        ],
      );
}
