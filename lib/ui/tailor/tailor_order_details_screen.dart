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

class TailorOrderDetailsScreen extends StatefulWidget {
  const TailorOrderDetailsScreen({
    super.key,
    this.requestId,
    this.orderId,
  });

  final String? requestId;
  final String? orderId;

  @override
  State<TailorOrderDetailsScreen> createState() =>
      _TailorOrderDetailsScreenState();
}

class _TailorOrderDetailsScreenState extends State<TailorOrderDetailsScreen> {
  final _notesCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();

    if (widget.requestId != null) {
      final req = state.tailorAssignedRequests.cast<CustomRequest?>().firstWhere(
            (r) => r?.id == widget.requestId,
            orElse: () => null,
          );
      if (req == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Tailor Details')),
          body: const AuraEmptyState(
            icon: Icons.content_cut,
            title: 'Task Not Found',
            subtitle: 'This bespoke request is not assigned to your bench.',
          ),
        );
      }

      if (!_initialized) {
        _notesCtrl.text = req.tailorNotes;
        _initialized = true;
      }

      final m = req.measurements;
      return Scaffold(
        appBar: AppBar(
          title: Text('${req.customerName} — ${req.requestCode}',
              style: AuraTheme.headlineMd()),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AuraSpacing.pageMargin),
          children: [
            Row(
              children: [
                AuraStatusBadge.fromStatus(req.stage.label),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Due ${AuraFormatters.shortDate(req.dueDate)} • ${req.outfitType}',
                    style: AuraTheme.monoMd(color: AuraColors.mutedTaupe),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AuraSpacing.md),

            // Workflow Stage Controls
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AuraRadii.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WORKFLOW STAGE',
                      style: AuraTheme.labelSm(color: AuraColors.primary)),
                  const SizedBox(height: 2),
                  Text('Tailoring Actions', style: AuraTheme.headlineMd()),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          state.updateCustomRequestStage(
                            requestId: req.id,
                            stage: StitchingStage.accepted,
                            tailorNotes: _notesCtrl.text,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Order marked as Accepted')),
                          );
                        },
                        child: const Text('ACCEPT ORDER'),
                      ),
                      FilledButton(
                        onPressed: () {
                          state.updateCustomRequestStage(
                            requestId: req.id,
                            stage: StitchingStage.inProgress,
                            tailorNotes: _notesCtrl.text,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Order marked as In Progress')),
                          );
                        },
                        child: const Text('START STITCHING'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AuraColors.success,
                        ),
                        onPressed: () {
                          state.updateCustomRequestStage(
                            requestId: req.id,
                            stage: StitchingStage.completed,
                            tailorNotes: _notesCtrl.text,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Order marked as Completed')),
                          );
                        },
                        child: const Text('MARK AS COMPLETED'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AuraSpacing.lg),

            if (req.referenceImageUrl.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                  boxShadow: AuraShadows.silkFloat,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CUSTOMER REFERENCE DESIGN',
                        style: AuraTheme.labelSm(color: AuraColors.mutedTaupe)),
                    const SizedBox(height: 10),
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: AuraImage(
                        imageUrl: req.referenceImageUrl,
                        borderRadius: BorderRadius.circular(AuraRadii.card),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AuraSpacing.lg),
            ],

            // Customization Grid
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
                  Text('Dress Customization', style: AuraTheme.headlineMd()),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.3,
                    children: [
                      _specTile('OUTFIT TYPE', req.outfitType),
                      _specTile('FABRIC', '${req.fabric} (${req.colorName})'),
                      _specTile('NECKLINE', req.neckline),
                      _specTile('SLEEVE / WORK',
                          '${req.sleeveStyle} • ${req.embroidery}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AuraSpacing.lg),

            // High-Contrast Customer Measurements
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
                  Row(
                    children: [
                      Text('Customer Measurements',
                          style: AuraTheme.headlineMd()),
                      const Spacer(),
                      Text('Inches (in)',
                          style: AuraTheme.monoMd(color: AuraColors.mutedTaupe)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.2,
                    children: [
                      _measureTile('BUST', m.bust),
                      _measureTile('WAIST', m.waist),
                      _measureTile('HIPS', m.hips),
                      _measureTile('SHOULDER', m.shoulder),
                      _measureTile('SLEEVE LENGTH', m.sleeveLength),
                      _measureTile('SHIRT LENGTH', m.shirtLength),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _measureTile('TROUSER LENGTH', m.trouserLength),
                ],
              ),
            ),
            const SizedBox(height: AuraSpacing.lg),

            if (req.instructions.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SPECIAL INSTRUCTIONS',
                        style: AuraTheme.labelSm(color: AuraColors.primary)),
                    const SizedBox(height: 6),
                    Text(req.instructions, style: AuraTheme.bodyLg()),
                  ],
                ),
              ),
              const SizedBox(height: AuraSpacing.lg),
            ],

            // Tailor Work Notes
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
                  Text('Work Notes for Admin & Client',
                      style: AuraTheme.headlineMd()),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText:
                          'Record cutting progress, embroidery notes, or fitting remarks...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        state.updateCustomRequestStage(
                          requestId: req.id,
                          stage: req.stage,
                          tailorNotes: _notesCtrl.text,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Work notes saved')),
                        );
                      },
                      child: const Text('SAVE WORK NOTES'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Store Order assigned to Tailor
    final order = state.tailorAssignedOrders.cast<AuraOrder?>().firstWhere(
          (o) => o?.id == widget.orderId,
          orElse: () => null,
        );
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const AuraEmptyState(
          icon: Icons.content_cut,
          title: 'Order Not Found',
          subtitle: 'This order is not assigned to your bench.',
        ),
      );
    }

    if (!_initialized) {
      _notesCtrl.text = order.tailorNotes;
      _initialized = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${order.customerName} — ${order.orderNumber}',
            style: AuraTheme.headlineMd()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AuraSpacing.pageMargin),
        children: [
          Row(
            children: [
              AuraStatusBadge.fromStatus(order.status.label),
              const SizedBox(width: 10),
              Text(
                AuraFormatters.shortDate(order.createdAt),
                style: AuraTheme.monoMd(color: AuraColors.mutedTaupe),
              ),
            ],
          ),
          const SizedBox(height: AuraSpacing.lg),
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
                Text('Assigned Pieces', style: AuraTheme.headlineMd()),
                const SizedBox(height: 10),
                ...order.items.map(
                  (i) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(i.productName, style: AuraTheme.titleMd()),
                    subtitle: Text(
                      'Size ${i.size} • ${i.colorName} • Qty ${i.quantity}',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'TAILOR WORK NOTES',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () {
                        state.updateOrderTailorProgress(
                          orderId: order.id,
                          status: OrderStatus.inStitching,
                          workNotes: _notesCtrl.text,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Updated to In Stitching')),
                        );
                      },
                      child: const Text('START STITCHING'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AuraColors.success,
                      ),
                      onPressed: () {
                        state.updateOrderTailorProgress(
                          orderId: order.id,
                          status: OrderStatus.ready,
                          workNotes: _notesCtrl.text,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Marked Ready')),
                        );
                      },
                      child: const Text('MARK READY'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _specTile(String label, String value) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AuraColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AuraRadii.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label,
                style: AuraTheme.labelSm(color: AuraColors.mutedTaupe)
                    .copyWith(fontSize: 10)),
            const SizedBox(height: 2),
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuraTheme.titleMd()),
          ],
        ),
      );

  Widget _measureTile(String label, double value) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AuraColors.surfaceContainer,
          borderRadius: BorderRadius.circular(AuraRadii.sm),
          border: Border.all(
            color: AuraColors.champagneGold.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AuraTheme.labelSm(color: AuraColors.onSurfaceVariant),
              ),
            ),
            Text(
              AuraFormatters.inches(value),
              style: AuraTheme.monoMd(
                color: AuraColors.primary,
                size: 16,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
}
