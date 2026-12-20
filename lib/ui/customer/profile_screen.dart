import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/utils/aura_validators.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../data/models/app_user.dart';
import '../../../view_models/aura_app_state.dart';
import 'customer_subpages.dart';
import 'order_tracking_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({
    super.key,
    required this.onOpenBag,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenBag;
  final VoidCallback onOpenDrawer;

  void _openEditProfile(BuildContext context, AppUser user) {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final formKey = GlobalKey<FormState>();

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Profile', style: AuraTheme.headlineMd()),
              const SizedBox(height: AuraSpacing.md),
              TextFormField(
                controller: nameCtrl,
                validator: (v) => AuraValidators.requiredField(v, 'name'),
                decoration: const InputDecoration(labelText: 'FULL NAME'),
              ),
              const SizedBox(height: AuraSpacing.md),
              TextFormField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                style: AuraTheme.monoMd(size: 14),
                validator: AuraValidators.phone,
                decoration: const InputDecoration(labelText: 'PHONE NUMBER'),
              ),
              const SizedBox(height: AuraSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    await context.read<AuraAppState>().updateProfile(
                          name: nameCtrl.text,
                          phone: phoneCtrl.text,
                        );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile updated')),
                    );
                  },
                  child: const Text('SAVE CHANGES'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSupportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AuraColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AuraSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Atelier Concierge & Support', style: AuraTheme.headlineMd()),
            const SizedBox(height: 6),
            Text(
              'Personal styling, measurement guidance, and order tracking assistance.',
              style: AuraTheme.bodyMd(),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AuraColors.champagneBeige,
                child: Icon(Icons.call_outlined, color: AuraColors.primary),
              ),
              title: Text('+92 42 3576 1900', style: AuraTheme.monoMd()),
              subtitle: const Text('Atelier Direct Line'),
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AuraColors.champagneBeige,
                child: Icon(Icons.mail_outline, color: AuraColors.primary),
              ),
              title: const Text('concierge@aurawear.pk'),
              subtitle: const Text('Response within 2 business hours'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final user = state.currentUser;
        if (user == null) {
      return Scaffold(
        backgroundColor: AuraColors.surface,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AuraRadii.xl),
                border: Border.all(
                  color: AuraColors.champagneGold.withValues(alpha: 0.5),
                ),
                boxShadow: AuraShadows.silkCardDepth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AuraColors.champagneBeige,
                    child: Icon(
                      Icons.person_outline,
                      size: 32,
                      color: AuraColors.primary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Browsing as Guest',
                    style: AuraTheme.headlineMd(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create an account or sign in to save your body measurements, delivery addresses, and track custom stitching orders.',
                    textAlign: TextAlign.center,
                    style: AuraTheme.bodyMd(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.read<AuraAppState>().signOut(),
                      child: const Text('SIGN IN / CREATE ACCOUNT'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }


    final orders = state.customerOrders;
    final latestOrder = orders.isNotEmpty ? orders.first : null;
    final requests = state.customerCustomRequests;
    final m = user.measurements;
    final defaultAddr = user.savedAddresses.isNotEmpty
        ? user.savedAddresses.first.streetAddress
        : 'Add a delivery address';

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(
            AuraSpacing.pageMargin,
            88,
            AuraSpacing.pageMargin,
            115,
          ),
          children: [
            // Editorial Profile Header Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AuraRadii.xl),
                boxShadow: AuraShadows.silkFloat,
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomCenter,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                            colors: [
                              AuraColors.primary,
                              AuraColors.champagneGold,
                              AuraColors.champagneBeige,
                            ],
                          ),
                        ),
                        child: CircleAvatar(
                          backgroundColor: AuraColors.champagneBeige,
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : 'A',
                            style: AuraTheme.displayLg(
                              color: AuraColors.primary,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AuraColors.primary,
                            borderRadius: BorderRadius.circular(AuraRadii.pill),
                          ),
                          child: Text(
                            'ATELIER PRIVÉ',
                            style: AuraTheme.labelSm(
                              color: AuraColors.warmIvory,
                            ).copyWith(fontSize: 9, letterSpacing: 1.0),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(user.name, style: AuraTheme.headlineLg()),
                  const SizedBox(height: 2),
                  Text(user.email, style: AuraTheme.bodyMd()),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => _openEditProfile(context, user),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('EDIT PROFILE'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AuraSpacing.lg),

            _groupLabel('COUTURE & ORDERS'),
            _groupedCard([
              _profileRow(
                icon: Icons.local_shipping_outlined,
                title: 'My Orders',
                subtitle: latestOrder != null
                    ? '${latestOrder.orderNumber} • ${latestOrder.status.label}'
                    : 'Track your active deliveries',
                highlightSubtitle: latestOrder != null,
                onTap: () {
                  if (latestOrder != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            OrderTrackingScreen(orderId: latestOrder.id),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const CustomerOrdersListScreen(),
                      ),
                    );
                  }
                },
              ),
              _profileRow(
                icon: Icons.history,
                title: 'Order History',
                subtitle: '${orders.length} couture orders placed',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const CustomerOrdersListScreen(),
                  ),
                ),
              ),
              _profileRow(
                icon: Icons.design_services_outlined,
                title: 'Custom Stitching Requests',
                subtitle: '${requests.length} bespoke studio requests',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const CustomerRequestsScreen(),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: AuraSpacing.lg),

            _groupLabel('ATELIER PREFERENCES'),
            _groupedCard([
              _profileRow(
                icon: Icons.straighten,
                title: 'My Measurements',
                subtitle:
                    '${AuraFormatters.inches(m.bust)} / ${AuraFormatters.inches(m.waist)} / ${AuraFormatters.inches(m.hips)} • Verified',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const MeasurementsScreen(),
                  ),
                ),
              ),
              _profileRow(
                icon: Icons.location_on_outlined,
                title: 'Saved Addresses',
                subtitle: defaultAddr,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const SavedAddressesScreen(),
                  ),
                ),
              ),
              _profileRow(
                icon: Icons.favorite_outline,
                title: 'Wishlist',
                subtitle: '${user.wishlistProductIds.length} curated couture pieces',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const WishlistScreen(),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: AuraSpacing.lg),

            _groupLabel('CONCIERGE & SETTINGS'),
            _groupedCard([
              SwitchListTile(
                secondary: const CircleAvatar(
                  backgroundColor: AuraColors.surfaceContainer,
                  child: Icon(
                    Icons.notifications_outlined,
                    color: AuraColors.primary,
                    size: 20,
                  ),
                ),
                title: Text('Notifications', style: AuraTheme.titleMd()),
                subtitle: Text(
                  'Trunk shows & dispatch alerts',
                  style: AuraTheme.bodyMd(),
                ),
                value: user.notificationsEnabled,
                activeThumbColor: AuraColors.warmIvory,
                activeTrackColor: AuraColors.primary,
                onChanged: (val) => state.updateProfile(
                  name: user.name,
                  phone: user.phone,
                  notificationsEnabled: val,
                ),
              ),
              _profileRow(
                icon: Icons.support_agent_outlined,
                title: 'Help and Support',
                subtitle: 'Personal stylist & order concierge',
                onTap: () => _openSupportSheet(context),
              ),
            ]),
            const SizedBox(height: AuraSpacing.lg),

            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: AuraColors.surfaceContainer,
              ),
              onPressed: () => state.signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('LOGOUT'),
            ),
          ],
        ),

        SafeArea(
          bottom: false,
          child: AuraGlassPillHeader(
            subtitle: 'Private Atelier',
            leadingIcon: Icons.menu,
            leadingTooltip: 'Open Menu',
            onLeadingPressed: onOpenDrawer,
            trailing: AuraBagActionButton(
              count: state.bagItemCount,
              onPressed: onOpenBag,
            ),
          ),
        ),
      ],
    );
  }

  Widget _groupLabel(String label) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          label,
          style: AuraTheme.labelSm(color: AuraColors.mutedTaupe)
              .copyWith(letterSpacing: 1.4),
        ),
      );

  Widget _groupedCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AuraColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AuraRadii.xl),
        boxShadow: AuraShadows.silkCardDepth,
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 1,
                indent: 68,
                color: AuraColors.champagneGold.withValues(alpha: 0.25),
              ),
          ],
        ],
      ),
    );
  }

  Widget _profileRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool highlightSubtitle = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AuraColors.surfaceContainer,
        child: Icon(icon, color: AuraColors.primary, size: 20),
      ),
      title: Text(title, style: AuraTheme.titleMd()),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: highlightSubtitle
            ? AuraTheme.monoMd(color: AuraColors.primary, size: 12)
            : AuraTheme.bodyMd(),
      ),
      trailing: const Icon(Icons.chevron_right, color: AuraColors.mutedTaupe),
    );
  }
}
