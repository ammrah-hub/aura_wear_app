import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/aura_colors.dart';
import '../../../core/theme/aura_theme.dart';
import '../../../core/widgets/aura_chrome.dart';
import '../../../view_models/aura_app_state.dart';
import 'tailor_dashboard_screen.dart';

/// Isolated Tailor Workspace. Only accessible when verified role == tailor.
class TailorShell extends StatefulWidget {
  const TailorShell({super.key});

  @override
  State<TailorShell> createState() => _TailorShellState();
}

class _TailorShellState extends State<TailorShell> {
  int _tab = 0;

  static const _filters = [
    'All Assigned',
    'New Request',
    'In Progress',
    'Completed',
  ];

  void _setFilter(String filter) {
    final idx = _filters.indexOf(filter);
    if (idx != -1) setState(() => _tab = idx);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuraAppState>();
    final user = state.currentUser;
    final isDesktop = AuraResponsive.isDesktop(context);

    final navItems = const [
      AuraNavItem(
        icon: Icons.design_services_outlined,
        activeIcon: Icons.design_services,
        label: 'Queue',
      ),
      AuraNavItem(
        icon: Icons.fiber_new_outlined,
        activeIcon: Icons.fiber_new,
        label: 'New',
      ),
      AuraNavItem(
        icon: Icons.straighten,
        activeIcon: Icons.content_cut,
        label: 'Active',
      ),
      AuraNavItem(
        icon: Icons.task_alt_outlined,
        activeIcon: Icons.task_alt,
        label: 'Done',
      ),
    ];

    final body = TailorDashboardScreen(
      stageFilter: _filters[_tab],
      onFilterChanged: _setFilter,
    );

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 240,
              color: AuraColors.surfaceContainerLowest,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AURA WEAR', style: AuraTheme.titleLg()),
                  Text('Tailor Atelier', style: AuraTheme.labelSm()),
                  const SizedBox(height: 24),
                  ...List.generate(navItems.length, (i) {
                    final item = navItems[i];
                    final selected = i == _tab;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color:
                            selected ? AuraColors.primary : Colors.transparent,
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
                          _filters[i],
                          style: AuraTheme.titleMd(
                            color: selected
                                ? AuraColors.warmIvory
                                : AuraColors.onSurface,
                          ),
                        ),
                        onTap: () => setState(() => _tab = i),
                      ),
                    );
                  }),
                  const Spacer(),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(user?.name ?? 'Tailor',
                        style: AuraTheme.titleMd()),
                    subtitle: Text('Master Couturier',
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
            Expanded(child: body),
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
            Text('Tailor Atelier', style: AuraTheme.labelSm()),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout, color: AuraColors.primary),
            onPressed: state.signOut,
          ),
        ],
      ),
      body: Stack(
        children: [
          body,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AuraFloatingNavPill(
              items: navItems,
              currentIndex: _tab,
              onTap: (i) => setState(() => _tab = i),
            ),
          ),
        ],
      ),
    );
  }
}
