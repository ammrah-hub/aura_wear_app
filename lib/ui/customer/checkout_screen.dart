import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/utils/aura_validators.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../data/models/order.dart';
import '../../../view_models/aura_app_state.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _postalCtrl;

  DeliveryMethod _deliveryMethod = DeliveryMethod.standard;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuraAppState>().currentUser;
    final defaultAddr = user?.savedAddresses.isNotEmpty == true
        ? user!.savedAddresses.firstWhere(
            (a) => a.isDefault,
            orElse: () => user.savedAddresses.first,
          )
        : null;
    _nameCtrl = TextEditingController(
      text: defaultAddr?.recipientName ?? user?.name ?? '',
    );
    _phoneCtrl = TextEditingController(
      text: defaultAddr?.phone ?? user?.phone ?? '',
    );
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _addressCtrl = TextEditingController(text: defaultAddr?.streetAddress ?? '');
    _cityCtrl = TextEditingController(text: defaultAddr?.city ?? 'Lahore');
    _postalCtrl = TextEditingController(
      text: defaultAddr?.postalCode ?? '54660',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _postalCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AuraAppState>();
    try {
      final order = await state.placeOrder(
        customerName: _nameCtrl.text,
        customerPhone: _phoneCtrl.text,
        customerEmail: _emailCtrl.text,
        deliveryAddress: _addressCtrl.text,
        city: _cityCtrl.text,
        postalCode: _postalCtrl.text,
        deliveryMethod: _deliveryMethod,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order ${order.orderNumber} confirmed')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => OrderTrackingScreen(orderId: order.id),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AuraColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final items = state.bagItems;
    final subtotal = state.bagSubtotal;
    final discount = state.bagDiscountAmount;
    final finalTotal =
        (subtotal - discount + _deliveryMethod.feePkr).clamp(0.0, double.infinity);

    return Scaffold(
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AuraSpacing.pageMargin,
                88,
                AuraSpacing.pageMargin,
                36,
              ),
              children: [
                const AuraEditorialHeading(
                  eyebrow: 'PRIVATE ATELIER DISPATCH',
                  title: 'Complete Your',
                  italicAccent: 'Order',
                ),
                const SizedBox(height: AuraSpacing.lg),

                // 01 / 03 Delivery Information
                _sectionTitle('Delivery Information', '01 / 03'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AuraColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AuraRadii.xl),
                    boxShadow: AuraShadows.silkCardDepth,
                  ),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        validator: (v) =>
                            AuraValidators.requiredField(v, 'full name'),
                        decoration: const InputDecoration(
                          labelText: 'CUSTOMER FULL NAME',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        style: AuraTheme.monoMd(size: 14),
                        validator: AuraValidators.phone,
                        decoration: const InputDecoration(
                          labelText: 'PHONE NUMBER',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        validator: AuraValidators.email,
                        decoration: const InputDecoration(
                          labelText: 'EMAIL ADDRESS',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addressCtrl,
                        maxLines: 2,
                        validator: (v) =>
                            AuraValidators.requiredField(v, 'delivery address'),
                        decoration: const InputDecoration(
                          labelText: 'COMPLETE DELIVERY ADDRESS',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cityCtrl,
                              validator: (v) =>
                                  AuraValidators.requiredField(v, 'city'),
                              decoration:
                                  const InputDecoration(labelText: 'CITY'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _postalCtrl,
                              keyboardType: TextInputType.number,
                              style: AuraTheme.monoMd(size: 14),
                              validator: (v) => AuraValidators.requiredField(
                                v,
                                'postal code',
                              ),
                              decoration: const InputDecoration(
                                labelText: 'POSTAL CODE',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AuraSpacing.lg),

                // 02 / 03 Delivery Method
                _sectionTitle('Delivery Method', '02 / 03'),
                const SizedBox(height: 10),
                ...DeliveryMethod.values.map((method) {
                  final active = _deliveryMethod == method;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AuraRadii.xl),
                      onTap: () => setState(() => _deliveryMethod = method),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AuraColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AuraRadii.xl),
                          border: Border.all(
                            color: active
                                ? AuraColors.primary
                                : AuraColors.champagneGold
                                    .withValues(alpha: 0.4),
                            width: active ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: active
                                  ? AuraColors.primary
                                  : AuraColors.surfaceContainer,
                              child: Icon(
                                method == DeliveryMethod.standard
                                    ? Icons.local_shipping_outlined
                                    : Icons.bolt_outlined,
                                color: active
                                    ? AuraColors.warmIvory
                                    : AuraColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(method.title, style: AuraTheme.titleMd()),
                                  Text(method.subtitle, style: AuraTheme.bodyMd()),
                                ],
                              ),
                            ),
                            Text(
                              AuraFormatters.pkr(method.feePkr),
                              style: AuraTheme.monoMd(
                                color: AuraColors.primary,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: AuraSpacing.lg),

                // 03 / 03 Payment Method
                _sectionTitle('Payment Method', '03 / 03'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AuraColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AuraRadii.xl),
                    border: Border.all(color: AuraColors.primary, width: 2),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AuraColors.primary,
                        child: Icon(
                          Icons.payments_outlined,
                          color: AuraColors.warmIvory,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cash on Delivery',
                              style: AuraTheme.titleMd(),
                            ),
                            Text(
                              'Settle in PKR upon sealed parcel arrival',
                              style: AuraTheme.bodyMd(),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.check_circle, color: AuraColors.primary),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AuraColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AuraRadii.xl),
                    border: Border.all(
                      color: AuraColors.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AuraColors.surfaceContainer,
                        child: Icon(
                          Icons.credit_card_outlined,
                          color: AuraColors.mutedTaupe,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Online Payment',
                              style: AuraTheme.titleMd(
                                color: AuraColors.mutedTaupe,
                              ),
                            ),
                            Text(
                              'Cards, Raast & Bank',
                              style: AuraTheme.bodyMd(),
                            ),
                          ],
                        ),
                      ),
                      const AuraStatusBadge(label: 'COMING SOON'),
                    ],
                  ),
                ),
                const SizedBox(height: AuraSpacing.lg),

                // Compact Order Summary
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AuraColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AuraRadii.xl),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order Summary', style: AuraTheme.headlineMd()),
                      const SizedBox(height: 12),
                      ...items.map(
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 46,
                                height: 58,
                                child: AuraImage(
                                  imageUrl: i.product.imageUrls.isNotEmpty
                                      ? i.product.imageUrls.first
                                      : null,
                                  borderRadius:
                                      BorderRadius.circular(AuraRadii.sm),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      i.product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AuraTheme.titleMd(),
                                    ),
                                    Text(
                                      'Size ${i.size} • Qty ${i.quantity}',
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
                      _row('Subtotal', AuraFormatters.pkr(subtotal)),
                      if (discount > 0) ...[
                        const SizedBox(height: 6),
                        _row(
                          'Privilege Discount',
                          '- ${AuraFormatters.pkr(discount)}',
                        ),
                      ],
                      const SizedBox(height: 6),
                      _row(
                        'Delivery Fee',
                        AuraFormatters.pkr(_deliveryMethod.feePkr),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Text('Final Total', style: AuraTheme.titleLg()),
                          const Spacer(),
                          Text(
                            AuraFormatters.pkr(finalTotal),
                            style:
                                AuraTheme.headlineMd(color: AuraColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AuraSpacing.lg),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        state.isBusy || items.isEmpty ? null : _placeOrder,
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('PLACE MY ORDER'),
                  ),
                ),
              ],
            ),
          ),

          SafeArea(
            bottom: false,
            child: AuraGlassPillHeader(
              subtitle: 'Couture Checkout',
              leadingIcon: Icons.arrow_back,
              leadingTooltip: 'Back to Bag',
              onLeadingPressed: () => Navigator.pop(context),
              trailing: const Padding(
                padding: EdgeInsets.only(right: 6),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AuraColors.surfaceContainer,
                  child: Icon(
                    Icons.lock_outline,
                    size: 18,
                    color: AuraColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String step) {
    return Row(
      children: [
        Text(title, style: AuraTheme.headlineMd()),
        const Spacer(),
        Text(step, style: AuraTheme.monoMd(color: AuraColors.mutedTaupe)),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: [
        Text(label, style: AuraTheme.bodyMd()),
        const Spacer(),
        Text(value, style: AuraTheme.monoMd(weight: FontWeight.w600)),
      ],
    );
  }
}
