import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/utils/aura_formatters.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../core/widgets/aura_image.dart';
import '../../../view_models/aura_app_state.dart';
import 'add_edit_product_screen.dart';
import 'admin_order_details_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  void _openAddProduct(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const AddEditProductScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final user = state.currentUser;
    final orders = state.allOrders;
    final products = state.allProducts;
    final lowStock = state.lowStockProducts;
    final topSellers = List.of(products)
      ..sort((a, b) => b.soldCount.compareTo(a.soldCount));
    final isWide = AuraResponsive.isDesktop(context) ||
        AuraResponsive.isTablet(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AuraSpacing.pageMargin,
        AuraSpacing.lg,
        AuraSpacing.pageMargin,
        110,
      ),
      children: [
        // 1. Welcome Header
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EXECUTIVE ATELIER OVERVIEW',
                  style: AuraTheme.labelSm(color: AuraColors.mutedTaupe)
                      .copyWith(letterSpacing: 1.4),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    text: 'Welcome Back, ',
                    style: AuraTheme.headlineLg(),
                    children: [
                      TextSpan(
                        text: user?.name.split(' ').first ?? 'Director',
                        style: AuraTheme.headlineLg(
                          color: AuraColors.primary,
                          italic: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${AuraFormatters.shortDate(DateTime.now())} • Couture sales, bespoke queue & stock.',
                  style: AuraTheme.bodyMd(),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: () => _openAddProduct(context),
              icon: const Icon(Icons.add),
              label: const Text('ADD NEW DRESS'),
            ),
          ],
        ),
        const SizedBox(height: AuraSpacing.lg),

        // 2. KPI Grid
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 820 ? 5 : 2;
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: cols == 5 ? 1.15 : 1.45,
              children: [
                _KpiCard(
                  icon: Icons.payments_outlined,
                  label: 'Total Revenue',
                  value: AuraFormatters.compactPkr(state.totalRevenuePkr),
                  sub: '${orders.length} active orders',
                  hero: true,
                ),
                _KpiCard(
                  icon: Icons.checkroom_outlined,
                  label: 'Total Products',
                  value: '${products.length}',
                  sub: '${state.categories.length} collections',
                ),
                _KpiCard(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Total Orders',
                  value: '${orders.length}',
                  sub: 'Cash on Delivery',
                ),
                _KpiCard(
                  icon: Icons.hourglass_top_outlined,
                  label: 'Pending Queue',
                  value: '${state.pendingOrdersCount}',
                  sub: '${state.allCustomRequests.length} bespoke requests',
                  accentColor: AuraColors.primary,
                ),
                _KpiCard(
                  icon: Icons.task_alt_outlined,
                  label: 'Completed',
                  value: '${state.completedOrdersCount}',
                  sub: 'Fulfilled orders',
                  accentColor: AuraColors.success,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AuraSpacing.lg),

        // 3. Quick Actions
        Text(
          'QUICK ACTIONS',
          style: AuraTheme.labelSm(color: AuraColors.mutedTaupe)
              .copyWith(letterSpacing: 1.4),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _quickChip(
                Icons.add_circle_outline,
                'Add New Dress',
                () => _openAddProduct(context),
              ),
              _quickChip(
                Icons.checkroom_outlined,
                'Manage Products',
                () => onNavigateTab(1),
              ),
              _quickChip(
                Icons.receipt_long_outlined,
                'Manage Orders',
                () => onNavigateTab(2),
              ),
              _quickChip(
                Icons.design_services_outlined,
                'Stitching & Tailors',
                () => onNavigateTab(3),
              ),
            ],
          ),
        ),
        const SizedBox(height: AuraSpacing.lg),

        // 4. Recent Orders + Low Stock Alerts
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: _RecentOrdersCard(
                  orders: orders,
                  onViewAll: () => onNavigateTab(2),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 5,
                child: _LowStockCard(lowStock: lowStock),
              ),
            ],
          )
        else ...[
          _RecentOrdersCard(
            orders: orders,
            onViewAll: () => onNavigateTab(2),
          ),
          const SizedBox(height: AuraSpacing.lg),
          _LowStockCard(lowStock: lowStock),
        ],
        const SizedBox(height: AuraSpacing.lg),

        // 5. Best Selling Dresses
        const AuraEditorialHeading(
          eyebrow: 'TOP PERFORMERS',
          title: 'Best Selling',
          italicAccent: 'Dresses',
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: topSellers.take(3).length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final p = topSellers[i];
              return Container(
                width: 260,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AuraRadii.card),
                  boxShadow: AuraShadows.silkCardDepth,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 64,
                      height: 86,
                      child: AuraImage(
                        imageUrl:
                            p.imageUrls.isNotEmpty ? p.imageUrls.first : null,
                        borderRadius: BorderRadius.circular(AuraRadii.sm),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${p.soldCount} SOLD',
                            style: AuraTheme.monoMd(
                              color: AuraColors.primary,
                              size: 11,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AuraTheme.titleMd(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AuraFormatters.pkr(p.pricePkr),
                            style: AuraTheme.monoMd(size: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _quickChip(IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 17, color: AuraColors.primary),
        label: Text(label),
        backgroundColor: AuraColors.surfaceContainerLowest,
        shape: const StadiumBorder(),
        onPressed: onTap,
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    this.hero = false,
    this.accentColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final bool hero;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: hero
                    ? AuraColors.champagneBeige
                    : (accentColor ?? AuraColors.primary),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuraTheme.labelSm(
                    color: hero
                        ? AuraColors.champagneBeige
                        : AuraColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AuraTheme.headlineMd(
              color: hero
                  ? AuraColors.warmIvory
                  : (accentColor ?? AuraColors.espressoCharcoal),
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AuraTheme.monoMd(
              size: 11,
              color: hero ? AuraColors.champagneBeige : AuraColors.mutedTaupe,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrdersCard extends StatelessWidget {
  const _RecentOrdersCard({
    required this.orders,
    required this.onViewAll,
  });

  final List orders;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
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
              Text('Recent Orders', style: AuraTheme.headlineMd()),
              const Spacer(),
              TextButton(onPressed: onViewAll, child: const Text('View All')),
            ],
          ),
          const SizedBox(height: 6),
          if (orders.isEmpty)
            Text('New customer orders will appear here.', style: AuraTheme.bodyMd())
          else
            ...orders.take(4).map((o) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => AdminOrderDetailsScreen(orderId: o.id),
                  ),
                ),
                title: Text(o.customerName, style: AuraTheme.titleMd()),
                subtitle: Text(
                  '${o.orderNumber} • ${o.items.map((e) => e.productName).join(', ')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuraTheme.bodyMd(),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      AuraFormatters.pkr(o.totalPkr),
                      style: AuraTheme.monoMd(weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    AuraStatusBadge.fromStatus(o.status.label),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _LowStockCard extends StatelessWidget {
  const _LowStockCard({required this.lowStock});

  final List lowStock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AuraColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AuraRadii.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AuraColors.error),
              const SizedBox(width: 8),
              Text('Low Stock Alerts', style: AuraTheme.headlineMd()),
              const Spacer(),
              Text(
                '${lowStock.length} Items',
                style: AuraTheme.monoMd(color: AuraColors.error),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (lowStock.isEmpty)
            Text('All couture pieces are well stocked.', style: AuraTheme.bodyMd())
          else
            ...lowStock.map((p) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AuraColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AuraRadii.card),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AuraTheme.titleMd(),
                          ),
                          Text(
                            'Only ${p.stock} pieces left',
                            style: AuraTheme.bodyMd(color: AuraColors.error),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () {
                        context
                            .read<AuraAppState>()
                            .adjustProductStock(p.id, 5);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Restocked ${p.name} (+5)')),
                        );
                      },
                      child: const Text('Restock'),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
