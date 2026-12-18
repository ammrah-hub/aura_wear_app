import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../data/models/order.dart';
import '../../../view_models/aura_app_state.dart';
import 'admin_order_details_screen.dart';

class AdminOrderManagementScreen extends StatefulWidget {
  const AdminOrderManagementScreen({super.key});

  @override
  State<AdminOrderManagementScreen> createState() =>
      _AdminOrderManagementScreenState();
}

class _AdminOrderManagementScreenState
    extends State<AdminOrderManagementScreen> {
  final _searchCtrl = TextEditingController();
  OrderStatus? _statusFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final query = _searchCtrl.text.trim().toLowerCase();
    final tailors = state.tailors;

    final orders = state.allOrders.where((o) {
      if (_statusFilter != null && o.status != _statusFilter) return false;
      if (query.isNotEmpty) {
        final hay =
            '${o.orderNumber} ${o.customerName} ${o.items.map((e) => e.productName).join(' ')}'
                .toLowerCase();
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
          eyebrow: 'FULFILLMENT & ATELIER DISPATCH',
          title: 'Order',
          italicAccent: 'Management',
          trailing: Text(
            '${orders.length} Orders',
            style: AuraTheme.monoMd(color: AuraColors.primary),
          ),
        ),
        const SizedBox(height: AuraSpacing.md),

        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search Order ID, customer name, or dress...',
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
        const SizedBox(height: 12),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All Orders'),
                  selected: _statusFilter == null,
                  showCheckmark: false,
                  selectedColor: AuraColors.primary,
                  labelStyle: AuraTheme.labelLg(
                    color: _statusFilter == null
                        ? AuraColors.warmIvory
                        : AuraColors.onSurface,
                  ).copyWith(fontSize: 12),
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() => _statusFilter = null),
                ),
              ),
              ...OrderStatus.values.map((s) {
                final active = _statusFilter == s;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s.label),
                    selected: active,
                    showCheckmark: false,
                    selectedColor: AuraColors.primary,
                    labelStyle: AuraTheme.labelLg(
                      color:
                          active ? AuraColors.warmIvory : AuraColors.onSurface,
                    ).copyWith(fontSize: 12),
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() => _statusFilter = s),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: AuraSpacing.lg),

        if (orders.isEmpty)
          const AuraEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No Matching Orders',
            subtitle: 'Customer orders matching your filter will appear here.',
          )
        else
          ...orders.map((o) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AuraRadii.xl),
                boxShadow: AuraShadows.silkCardDepth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        o.orderNumber,
                        style: AuraTheme.monoMd(
                          color: AuraColors.primary,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          o.customerName,
                          style: AuraTheme.titleMd(),
                        ),
                      ),
                      AuraStatusBadge.fromStatus(o.status.label),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    o.items.map((i) => i.productName).join(', '),
                    style: AuraTheme.bodyLg(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Qty: ${o.totalPieces} • ${AuraFormatters.pkr(o.totalPkr)} • ${AuraFormatters.shortDate(o.createdAt)} • ${o.paymentMethod}',
                    style: AuraTheme.monoMd(
                      color: AuraColors.mutedTaupe,
                      size: 11,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<OrderStatus>(
                          initialValue: o.status,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'ORDER STATUS',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          items: OrderStatus.values
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label, style: AuraTheme.bodyMd()),
                                ),
                              )
                              .toList(),
                          onChanged: (next) {
                            if (next != null) {
                              state.updateOrderStatus(o.id, next);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          initialValue: tailors
                                  .any((t) => t.uid == o.assignedTailorId)
                              ? o.assignedTailorId
                              : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'ASSIGN TAILOR',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Unassigned'),
                            ),
                            ...tailors.map(
                              (t) => DropdownMenuItem<String?>(
                                value: t.uid,
                                child: Text(t.name, style: AuraTheme.bodyMd()),
                              ),
                            ),
                          ],
                          onChanged: (tailorId) {
                            if (tailorId != null) {
                              final t = tailors
                                  .firstWhere((item) => item.uid == tailorId);
                              state.assignTailorToOrder(
                                orderId: o.id,
                                tailorId: t.uid,
                                tailorName: t.name,
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              AdminOrderDetailsScreen(orderId: o.id),
                        ),
                      ),
                      child: const Text('VIEW DETAILS'),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
