import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/custom_request.dart';
import '../../../data/models/order.dart';
import '../../../view_models/aura_app_state.dart';
import 'tailor_order_details_screen.dart';

class TailorDashboardScreen extends StatelessWidget {
  const TailorDashboardScreen({
    super.key,
    required this.stageFilter,
    required this.onFilterChanged,
  });

  final String stageFilter;
  final ValueChanged<String> onFilterChanged;

  static const _filters = [
    'All Assigned',
    'New Request',
    'In Progress',
    'Completed',
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final user = state.currentUser;
    final requests = state.tailorAssignedRequests;
    final orders = state.tailorAssignedOrders;

    final newCount =
        requests.where((r) => r.stage == StitchingStage.newRequest).length +
            orders
                .where((o) =>
                    o.status == OrderStatus.confirmed ||
                    o.status == OrderStatus.pending)
                .length;
    final activeCount = requests
            .where((r) =>
                r.stage == StitchingStage.accepted ||
                r.stage == StitchingStage.inProgress)
            .length +
        orders
            .where((o) =>
                o.status == OrderStatus.preparing ||
                o.status == OrderStatus.inStitching)
            .length;
    final doneCount =
        requests.where((r) => r.stage == StitchingStage.completed).length +
            orders
                .where((o) =>
                    o.status == OrderStatus.ready ||
                    o.status == OrderStatus.delivered)
                .length;

    final filteredRequests = requests.where((r) {
      if (stageFilter == 'New Request') {
        return r.stage == StitchingStage.newRequest;
      }
      if (stageFilter == 'In Progress') {
        return r.stage == StitchingStage.accepted ||
            r.stage == StitchingStage.inProgress;
      }
      if (stageFilter == 'Completed') {
        return r.stage == StitchingStage.completed;
      }
      return true;
    }).toList();

    final filteredOrders = orders.where((o) {
      if (stageFilter == 'New Request') {
        return o.status == OrderStatus.confirmed ||
            o.status == OrderStatus.pending;
      }
      if (stageFilter == 'In Progress') {
        return o.status == OrderStatus.preparing ||
            o.status == OrderStatus.inStitching;
      }
      if (stageFilter == 'Completed') {
        return o.status == OrderStatus.ready ||
            o.status == OrderStatus.delivered;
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
        // 1. Tailor Welcome Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AuraColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AuraRadii.xl),
            boxShadow: AuraShadows.silkCardDepth,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AuraColors.champagneBeige,
                child: Text(
                  user?.name.isNotEmpty == true ? user!.name[0] : 'T',
                  style: AuraTheme.headlineMd(color: AuraColors.primary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MASTER COUTURIER • BESPOKE BENCH',
                      style: AuraTheme.labelSm(color: AuraColors.mutedTaupe),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: 'Assalam-o-Alaikum, ',
                        style: AuraTheme.headlineMd(),
                        children: [
                          TextSpan(
                            text: user?.name ?? 'Master Tailor',
                            style: AuraTheme.headlineMd(
                              color: AuraColors.primary,
                              italic: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'You have $newCount new requests and $activeCount active pieces in tailoring.',
                      style: AuraTheme.bodyMd(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AuraSpacing.lg),

        // 2. KPI Summary
        GridView.count(
          crossAxisCount: AuraResponsive.isDesktop(context) ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            _kpiTile(
              'Assigned Queue',
              '${requests.length + orders.length}',
              hero: true,
            ),
            _kpiTile('New Requests', '$newCount', color: AuraColors.primary),
            _kpiTile('In Progress', '$activeCount'),
            _kpiTile('Completed', '$doneCount', color: AuraColors.success),
          ],
        ),
        const SizedBox(height: AuraSpacing.lg),

        // 3. Filter Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _filters.map((f) {
              final active = stageFilter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f),
                  selected: active,
                  showCheckmark: false,
                  selectedColor: AuraColors.primary,
                  labelStyle: AuraTheme.labelLg(
                    color: active ? AuraColors.warmIvory : AuraColors.onSurface,
                  ).copyWith(fontSize: 12),
                  shape: const StadiumBorder(),
                  onSelected: (_) => onFilterChanged(f),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AuraSpacing.lg),

        if (filteredRequests.isEmpty && filteredOrders.isEmpty)
          const AuraEmptyState(
            icon: Icons.content_cut,
            title: 'No Assigned Work',
            subtitle:
                'Orders or custom stitching requests assigned to you by Admin will appear here.',
          )
        else ...[
          // Assigned Bespoke Stitching Requests
          ...filteredRequests.map((r) {
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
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
                      AuraStatusBadge.fromStatus(r.stage.label),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${r.requestCode} • Due ${AuraFormatters.shortDate(r.dueDate)}',
                          style: AuraTheme.monoMd(
                            color: AuraColors.mutedTaupe,
                            size: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (r.referenceImageUrl.isNotEmpty) ...[
                        SizedBox(
                          width: 72,
                          height: 92,
                          child: AuraImage(
                            imageUrl: r.referenceImageUrl,
                            borderRadius: BorderRadius.circular(AuraRadii.card),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${r.customerName} — ${r.outfitType}',
                              style: AuraTheme.titleLg(),
                            ),
                            const SizedBox(height: 4),
                            AuraStatusBadge(
                              label: 'Fabric: ${r.fabric}',
                              tone: AuraBadgeTone.neutral,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AuraColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AuraRadii.card),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CUSTOMIZATION',
                          style: AuraTheme.labelSm(color: AuraColors.primary),
                        ),
                        Text(
                          '${r.neckline} Neckline • ${r.sleeveStyle} Sleeves • ${r.embroidery}',
                          style: AuraTheme.bodyMd(color: AuraColors.onSurface),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'MEASUREMENTS',
                          style: AuraTheme.labelSm(color: AuraColors.primary),
                        ),
                        Text(
                          'Bust ${r.measurements.bust}" • Waist ${r.measurements.waist}" • Hips ${r.measurements.hips}" • Len ${r.measurements.shirtLength}"',
                          style: AuraTheme.monoMd(size: 12),
                        ),
                        if (r.instructions.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'SPECIAL INSTRUCTIONS',
                            style: AuraTheme.labelSm(color: AuraColors.primary),
                          ),
                          Text(r.instructions, style: AuraTheme.bodyMd()),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                TailorOrderDetailsScreen(requestId: r.id),
                          ),
                        ),
                        child: const Text('View Full Measurements →'),
                      ),
                      const Spacer(),
                      if (r.stage == StitchingStage.newRequest)
                        FilledButton(
                          onPressed: () {
                            state.updateCustomRequestStage(
                              requestId: r.id,
                              stage: StitchingStage.accepted,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('${r.requestCode} marked as Accepted'),
                              ),
                            );
                          },
                          child: const Text('ACCEPT ORDER'),
                        )
                      else if (r.stage != StitchingStage.completed)
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AuraColors.success,
                          ),
                          onPressed: () {
                            state.updateCustomRequestStage(
                              requestId: r.id,
                              stage: StitchingStage.completed,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${r.requestCode} marked as Completed',
                                ),
                              ),
                            );
                          },
                          child: const Text('MARK AS COMPLETED'),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),

          // Assigned Store Orders
          ...filteredOrders.map((o) {
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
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
                        child: Text(o.customerName, style: AuraTheme.titleMd()),
                      ),
                      AuraStatusBadge.fromStatus(o.status.label),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    o.items
                        .map((i) => '${i.productName} (Size ${i.size})')
                        .join(', '),
                    style: AuraTheme.bodyLg(),
                  ),
                  if (o.tailorNotes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Notes: ${o.tailorNotes}', style: AuraTheme.bodyMd()),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<OrderStatus>(
                          initialValue: o.status,
                          decoration: const InputDecoration(
                            labelText: 'UPDATE STAGE',
                          ),
                          items: const [
                            OrderStatus.confirmed,
                            OrderStatus.preparing,
                            OrderStatus.inStitching,
                            OrderStatus.ready,
                          ]
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ),
                              )
                              .toList(),
                          onChanged: (next) {
                            if (next != null) {
                              state.updateOrderTailorProgress(
                                orderId: o.id,
                                status: next,
                                workNotes: o.tailorNotes,
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                TailorOrderDetailsScreen(orderId: o.id),
                          ),
                        ),
                        child: const Text('DETAILS'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _kpiTile(String label, String value, {bool hero = false, Color? color}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hero ? AuraColors.primary : AuraColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        boxShadow: hero ? AuraShadows.silkFloat : AuraShadows.silkCardDepth,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AuraTheme.labelSm(
              color: hero
                  ? AuraColors.champagneBeige
                  : AuraColors.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: AuraTheme.headlineLg(
              color: hero
                  ? AuraColors.warmIvory
                  : (color ?? AuraColors.espressoCharcoal),
            ),
          ),
        ],
      ),
    );
  }
}
