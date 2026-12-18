import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/utils/aura_validators.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../data/models/app_user.dart';
import '../../../view_models/aura_app_state.dart';
import 'order_tracking_screen.dart';
import 'product_details_screen.dart';
import 'widgets/couture_product_card.dart';

class CustomerOrdersListScreen extends StatelessWidget {
  const CustomerOrdersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AuraAppState>().customerOrders;

    return Scaffold(
      appBar: AppBar(title: Text('My Orders', style: AuraTheme.headlineMd())),
      body: orders.isEmpty
          ? const AuraEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No Orders Yet',
              subtitle:
                  'Your placed couture orders and tracking journeys will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AuraSpacing.pageMargin),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final o = orders[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(AuraRadii.xl),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => OrderTrackingScreen(orderId: o.id),
                    ),
                  ),
                  child: Container(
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
                            Text(
                              o.orderNumber,
                              style: AuraTheme.monoMd(
                                color: AuraColors.primary,
                                weight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            AuraStatusBadge.fromStatus(o.status.label),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          o.items.map((e) => e.productName).join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AuraTheme.titleMd(),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              AuraFormatters.shortDate(o.createdAt),
                              style: AuraTheme.bodyMd(),
                            ),
                            const Spacer(),
                            Text(
                              AuraFormatters.pkr(o.totalPkr),
                              style: AuraTheme.monoMd(
                                color: AuraColors.primary,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class CustomerRequestsScreen extends StatelessWidget {
  const CustomerRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requests = context.watch<AuraAppState>().customerCustomRequests;

    return Scaffold(
      appBar: AppBar(
        title: Text('Custom Stitching Requests', style: AuraTheme.headlineMd()),
      ),
      body: requests.isEmpty
          ? const AuraEmptyState(
              icon: Icons.design_services_outlined,
              title: 'No Bespoke Requests Yet',
              subtitle:
                  'Design a custom piece in the Bespoke Studio to track your stitching progress here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AuraSpacing.pageMargin),
              itemCount: requests.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final r = requests[i];
                return Container(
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
                          Text(
                            r.requestCode,
                            style: AuraTheme.monoMd(
                              color: AuraColors.primary,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          AuraStatusBadge.fromStatus(r.stage.label),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${r.outfitType} • ${r.fabric}',
                        style: AuraTheme.titleMd(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${r.neckline} Neckline • ${r.sleeveStyle} Sleeves • ${r.embroidery}',
                        style: AuraTheme.bodyMd(),
                      ),
                      if (r.assignedTailorName != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Assigned Couturier: ${r.assignedTailorName}',
                          style: AuraTheme.monoMd(
                            color: AuraColors.primary,
                            size: 12,
                          ),
                        ),
                      ],
                      if (r.tailorNotes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AuraColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(AuraRadii.sm),
                          ),
                          child: Text(
                            'Atelier Note: ${r.tailorNotes}',
                            style: AuraTheme.bodyMd(),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class MeasurementsScreen extends StatefulWidget {
  const MeasurementsScreen({super.key});

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bust;
  late final TextEditingController _waist;
  late final TextEditingController _hips;
  late final TextEditingController _shoulder;
  late final TextEditingController _sleeve;
  late final TextEditingController _shirt;
  late final TextEditingController _trouser;

  @override
  void initState() {
    super.initState();
    final m = context.read<AuraAppState>().currentUser?.measurements ??
        const BodyMeasurements();
    _bust = TextEditingController(text: m.bust.toString());
    _waist = TextEditingController(text: m.waist.toString());
    _hips = TextEditingController(text: m.hips.toString());
    _shoulder = TextEditingController(text: m.shoulder.toString());
    _sleeve = TextEditingController(text: m.sleeveLength.toString());
    _shirt = TextEditingController(text: m.shirtLength.toString());
    _trouser = TextEditingController(text: m.trouserLength.toString());
  }

  @override
  void dispose() {
    _bust.dispose();
    _waist.dispose();
    _hips.dispose();
    _shoulder.dispose();
    _sleeve.dispose();
    _shirt.dispose();
    _trouser.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuraAppState>().updateMeasurements(
          BodyMeasurements(
            bust: double.parse(_bust.text.trim()),
            waist: double.parse(_waist.text.trim()),
            hips: double.parse(_hips.text.trim()),
            shoulder: double.parse(_shoulder.text.trim()),
            sleeveLength: double.parse(_sleeve.text.trim()),
            shirtLength: double.parse(_shirt.text.trim()),
            trouserLength: double.parse(_trouser.text.trim()),
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Measurements saved to your profile')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Measurements', style: AuraTheme.headlineMd()),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AuraSpacing.pageMargin),
          children: [
            Text(
              'Stored in inches for rapid bespoke checkout and custom stitching.',
              style: AuraTheme.bodyMd(),
            ),
            const SizedBox(height: AuraSpacing.lg),
            _field('Bust (in)', _bust),
            _field('Waist (in)', _waist),
            _field('Hips (in)', _hips),
            _field('Shoulder (in)', _shoulder),
            _field('Sleeve Length (in)', _sleeve),
            _field('Shirt Length (in)', _shirt),
            _field('Trouser Length (in)', _trouser),
            const SizedBox(height: AuraSpacing.md),
            FilledButton(
              onPressed: _save,
              child: const Text('SAVE MEASUREMENTS'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AuraTheme.monoMd(size: 14),
          validator: (v) => AuraValidators.positiveNumber(v, label),
          decoration: InputDecoration(labelText: label),
        ),
      );
}

class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  void _addAddressDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final labelCtrl = TextEditingController(text: 'Home');
    final nameCtrl = TextEditingController(
      text: context.read<AuraAppState>().currentUser?.name ?? '',
    );
    final phoneCtrl = TextEditingController(
      text: context.read<AuraAppState>().currentUser?.phone ?? '',
    );
    final streetCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'Lahore');
    final postalCtrl = TextEditingController(text: '54660');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AuraColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AuraSpacing.lg,
          AuraSpacing.lg,
          AuraSpacing.lg,
          MediaQuery.viewInsetsOf(ctx).bottom + AuraSpacing.lg,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Add Delivery Address', style: AuraTheme.headlineMd()),
                const SizedBox(height: 14),
                TextFormField(
                  controller: labelCtrl,
                  validator: (v) => AuraValidators.requiredField(v, 'label'),
                  decoration: const InputDecoration(labelText: 'LABEL (e.g. Home)'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: nameCtrl,
                  validator: (v) =>
                      AuraValidators.requiredField(v, 'recipient name'),
                  decoration: const InputDecoration(labelText: 'RECIPIENT NAME'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: phoneCtrl,
                  validator: AuraValidators.phone,
                  decoration: const InputDecoration(labelText: 'PHONE NUMBER'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: streetCtrl,
                  validator: (v) =>
                      AuraValidators.requiredField(v, 'street address'),
                  decoration: const InputDecoration(labelText: 'STREET ADDRESS'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: cityCtrl,
                        validator: (v) =>
                            AuraValidators.requiredField(v, 'city'),
                        decoration: const InputDecoration(labelText: 'CITY'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: postalCtrl,
                        validator: (v) =>
                            AuraValidators.requiredField(v, 'postal code'),
                        decoration:
                            const InputDecoration(labelText: 'POSTAL CODE'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      await context.read<AuraAppState>().addSavedAddress(
                            SavedAddress(
                              id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
                              label: labelCtrl.text.trim(),
                              recipientName: nameCtrl.text.trim(),
                              phone: phoneCtrl.text.trim(),
                              streetAddress: streetCtrl.text.trim(),
                              city: cityCtrl.text.trim(),
                              postalCode: postalCtrl.text.trim(),
                              isDefault: true,
                            ),
                          );
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                    },
                    child: const Text('SAVE ADDRESS'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final addresses =
        context.watch<AuraAppState>().currentUser?.savedAddresses ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text('Saved Addresses', style: AuraTheme.headlineMd()),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AuraColors.primary,
        foregroundColor: AuraColors.warmIvory,
        onPressed: () => _addAddressDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
      body: addresses.isEmpty
          ? const AuraEmptyState(
              icon: Icons.location_on_outlined,
              title: 'No Saved Addresses',
              subtitle: 'Add a delivery address for faster COD checkout.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AuraSpacing.pageMargin),
              itemCount: addresses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final a = addresses[i];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AuraColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AuraRadii.xl),
                    boxShadow: AuraShadows.silkCardDepth,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(a.label, style: AuraTheme.titleMd()),
                                if (a.isDefault) ...[
                                  const SizedBox(width: 8),
                                  const AuraStatusBadge(
                                    label: 'Default',
                                    tone: AuraBadgeTone.primary,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${a.recipientName} • ${a.phone}',
                                style: AuraTheme.monoMd(size: 12)),
                            Text(
                              '${a.streetAddress}, ${a.city} ${a.postalCode}',
                              style: AuraTheme.bodyMd(),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete address',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => context
                            .read<AuraAppState>()
                            .removeSavedAddress(a.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final ids = state.currentUser?.wishlistProductIds ?? const [];
    final items =
        state.customerProducts.where((p) => ids.contains(p.id)).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Wishlist', style: AuraTheme.headlineMd())),
      body: items.isEmpty
          ? const AuraEmptyState(
              icon: Icons.favorite_outline,
              title: 'Your Wishlist Is Empty',
              subtitle:
                  'Tap the heart icon on any couture piece to save it here.',
            )
          : GridView.builder(
              padding: const EdgeInsets.all(AuraSpacing.pageMargin),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: AuraResponsive.productColumns(context),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.62,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final p = items[i];
                return CoutureProductCard(
                  product: p,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailsScreen(productId: p.id),
                    ),
                  ),
                  onQuickAdd: () {
                    state.addToBag(p);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${p.name} added to bag')),
                    );
                  },
                );
              },
            ),
    );
  }
}
