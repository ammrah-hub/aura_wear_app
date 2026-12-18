import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../view_models/aura_app_state.dart';
import 'add_edit_product_screen.dart';
import 'admin_atelier_management_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_order_management_screen.dart';
import 'manage_products_inventory_screen.dart';

/// Isolated Admin Workspace. Only accessible when verified role == admin.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final user = state.currentUser;
    final isDesktop = AuraResponsive.isDesktop(context);

    final pages = [
      AdminDashboardScreen(onNavigateTab: (i) => setState(() => _tab = i)),
      const ManageProductsInventoryScreen(),
      const AdminOrderManagementScreen(),
      const AdminAtelierManagementScreen(),
    ];

    final navDestinations = [
      const AuraNavItem(
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard,
        label: 'Overview',
      ),
      const AuraNavItem(
        icon: Icons.checkroom_outlined,
        activeIcon: Icons.checkroom,
        label: 'Products',
      ),
      AuraNavItem(
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long,
        label: 'Orders',
        badgeCount: state.pendingOrdersCount,
      ),
      const AuraNavItem(
        icon: Icons.straighten,
        activeIcon: Icons.design_services,
        label: 'Atelier',
      ),
    ];

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 250,
              color: AuraColors.surfaceContainerLowest,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: AuraColors.primary,
                        child: Text(
                          'A',
                          style: TextStyle(
                            color: AuraColors.warmIvory,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('AURA WEAR', style: AuraTheme.titleMd()),
                          Text('Atelier Admin', style: AuraTheme.labelSm()),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(navDestinations.length, (i) {
                    final item = navDestinations[i];
                    final selected = i == _tab;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: selected
                            ? AuraColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AuraRadii.pill),
                      ),
                      child: ListTile(
                        leading: Icon(
                          selected ? item.activeIcon : item.icon,
                          color: selected
                              ? AuraColors.warmIvory
                              : AuraColors.onSurfaceVariant,
                        ),
                        title: Text(
                          item.label,
                          style: AuraTheme.titleMd(
                            color: selected
                                ? AuraColors.warmIvory
                                : AuraColors.onSurface,
                          ),
                        ),
                        trailing: item.badgeCount > 0
                            ? CircleAvatar(
                                radius: 11,
                                backgroundColor: selected
                                    ? AuraColors.warmIvory
                                    : AuraColors.primary,
                                child: Text(
                                  '${item.badgeCount}',
                                  style: AuraTheme.monoMd(
                                    size: 10,
                                    color: selected
                                        ? AuraColors.primary
                                        : AuraColors.warmIvory,
                                  ),
                                ),
                              )
                            : null,
                        onTap: () => setState(() => _tab = i),
                      ),
                    );
                  }),
                  const Spacer(),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: AuraColors.champagneBeige,
                      child: Icon(Icons.admin_panel_settings_outlined,
                          color: AuraColors.primary),
                    ),
                    title: Text(user?.name ?? 'Admin',
                        style: AuraTheme.titleMd()),
                    subtitle: Text('Creative Director',
                        style: AuraTheme.bodyMd()),
                    trailing: IconButton(
                      tooltip: 'Sign Out',
                      icon: const Icon(Icons.logout, color: AuraColors.primary),
                      onPressed: state.signOut,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: pages[_tab]),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AuraColors.surfaceContainerLowest.withValues(alpha: 0.9),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AURA WEAR',
              style: AuraTheme.titleMd().copyWith(letterSpacing: 2.0),
            ),
            Text('Atelier Admin', style: AuraTheme.labelSm()),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Add New Product',
            icon: const CircleAvatar(
              radius: 17,
              backgroundColor: AuraColors.primary,
              child: Icon(Icons.add, size: 19, color: AuraColors.warmIvory),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const AddEditProductScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout, color: AuraColors.primary),
            onPressed: state.signOut,
          ),
        ],
      ),
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuraFloatingNavPill(
              items: navDestinations,
              currentIndex: _tab,
              onTap: (i) => setState(() => _tab = i),
            ),
          ),
        ],
      ),
    );
  }
}
