import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../view_models/aura_app_state.dart';
import 'bag_screen.dart';
import 'custom_stitching_screen.dart';
import 'customer_subpages.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'shop_screen.dart';

/// Isolated Customer navigation shell. Customers NEVER see Admin or Tailor views.
class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tabIndex = 0;

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final user = state.currentUser;

    final screens = [
      CustomerHomeScreen(
        onExploreShop: () => setState(() => _tabIndex = 1),
        onOpenStitching: () => setState(() => _tabIndex = 2),
        onOpenBag: () => setState(() => _tabIndex = 3),
        onOpenDrawer: _openDrawer,
      ),
      CustomerShopScreen(
        onOpenBag: () => setState(() => _tabIndex = 3),
        onOpenDrawer: _openDrawer,
      ),
      CustomStitchingScreen(
        onOpenBag: () => setState(() => _tabIndex = 3),
        onOpenDrawer: _openDrawer,
      ),
      BagScreen(
        onContinueShopping: () => setState(() => _tabIndex = 1),
        onOpenDrawer: _openDrawer,
      ),
      CustomerProfileScreen(
        onOpenBag: () => setState(() => _tabIndex = 3),
        onOpenDrawer: _openDrawer,
      ),
    ];

    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        backgroundColor: AuraColors.warmIvory,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AURA WEAR',
                      style: AuraTheme.headlineMd().copyWith(letterSpacing: 2.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.name ?? 'Atelier Guest',
                      style: AuraTheme.bodyMd(color: AuraColors.primary),
                    ),
                  ],
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('Home'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _tabIndex = 0);
                },
              ),
              ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: const Text('Shop Collection'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _tabIndex = 1);
                },
              ),
              ListTile(
                leading: const Icon(Icons.design_services_outlined),
                title: const Text('Custom Stitching Studio'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _tabIndex = 2);
                },
              ),
              ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: const Text('My Orders'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const CustomerOrdersListScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.straighten),
                title: const Text('My Measurements'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const MeasurementsScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.favorite_outline),
                title: const Text('Wishlist'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const WishlistScreen(),
                    ),
                  );
                },
              ),
              const Spacer(),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: AuraColors.primary),
                title: Text(
                  'Sign Out',
                  style: AuraTheme.titleMd(color: AuraColors.primary),
                ),
                onTap: () {
                  Navigator.pop(context);
                  state.signOut();
                },
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: KeyedSubtree(
              key: ValueKey(_tabIndex),
              child: screens[_tabIndex],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuraFloatingNavPill(
              currentIndex: _tabIndex,
              onTap: (i) => setState(() => _tabIndex = i),
              items: [
                const AuraNavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'Home',
                ),
                const AuraNavItem(
                  icon: Icons.storefront_outlined,
                  activeIcon: Icons.storefront,
                  label: 'Shop',
                ),
                const AuraNavItem(
                  icon: Icons.design_services_outlined,
                  activeIcon: Icons.design_services,
                  label: 'Stitching',
                ),
                AuraNavItem(
                  icon: Icons.shopping_bag_outlined,
                  activeIcon: Icons.shopping_bag,
                  label: 'Bag',
                  badgeCount: state.bagItemCount,
                ),
                const AuraNavItem(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
