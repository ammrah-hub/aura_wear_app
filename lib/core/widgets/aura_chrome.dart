import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/aura_colors.dart';
import '../theme/aura_theme.dart';

/// Responsive breakpoint helpers for phones, tablets, and desktop views.
class AuraResponsive {
  AuraResponsive._();

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 960;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 600 && w < 960;
  }

  static int productColumns(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 1100) return 4;
    if (w >= 700) return 3;
    return 2;
  }
}

/// Editorial section heading with optional italic burgundy accent word.
class AuraEditorialHeading extends StatelessWidget {
  const AuraEditorialHeading({
    super.key,
    required this.title,
    this.italicAccent,
    this.eyebrow,
    this.trailing,
    this.large = false,
  });

  final String title;
  final String? italicAccent;
  final String? eyebrow;
  final Widget? trailing;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final baseStyle = large
        ? AuraTheme.displayLg()
        : AuraTheme.headlineLg();
    final accentStyle = large
        ? AuraTheme.displayLg(color: AuraColors.primary, italic: true)
        : AuraTheme.headlineLg(color: AuraColors.primary, italic: true);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: AuraTheme.labelSm(color: AuraColors.mutedTaupe)
                      .copyWith(letterSpacing: 1.5),
                ),
                const SizedBox(height: 4),
              ],
              Text.rich(
                TextSpan(
                  text: title,
                  style: baseStyle,
                  children: [
                    if (italicAccent != null) ...[
                      const TextSpan(text: ' '),
                      TextSpan(text: italicAccent, style: accentStyle),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AuraSpacing.sm),
          trailing!,
        ],
      ],
    );
  }
}

/// Floating glassmorphic pill app bar matching the Stitch mobile header.
class AuraGlassPillHeader extends StatelessWidget {
  const AuraGlassPillHeader({
    super.key,
    required this.subtitle,
    this.leadingIcon,
    this.onLeadingPressed,
    this.leadingTooltip,
    this.trailing,
  });

  final String subtitle;
  final IconData? leadingIcon;
  final VoidCallback? onLeadingPressed;
  final String? leadingTooltip;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7F2).withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: const Color(0xFF0C0B0B).withValues(alpha: 0.15),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              if (leadingIcon != null)
                IconButton(
                  icon: Icon(leadingIcon, size: 20, color: const Color(0xFF0C0B0B)),
                  tooltip: leadingTooltip,
                  onPressed: onLeadingPressed,
                )
              else
                const SizedBox(width: 40),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'AURA WEAR',
                      style: AuraTheme.headlineMd().copyWith(
                        fontSize: 14,
                        letterSpacing: 2.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuraTheme.monoMd(
                        color: const Color(0xFFB11226),
                        size: 8.5,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ?? const SizedBox(width: 40),
            ],
          ),
        ),
      ),
    );
  }
}


/// Navigation item model for the floating glass bottom navigation pill.
class AuraNavItem {
  const AuraNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badgeCount;
}

/// Frosted glassmorphic floating bottom navigation pill.
class AuraFloatingNavPill extends StatelessWidget {
  const AuraFloatingNavPill({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AuraNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AuraRadii.pill),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: AuraColors.surfaceContainerLowest.withValues(alpha: 0.90),
                borderRadius: BorderRadius.circular(AuraRadii.pill),
                border: Border.all(
                  color: AuraColors.champagneGold.withValues(alpha: 0.4),
                ),
                boxShadow: AuraShadows.silkFloat,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final selected = index == currentIndex;
                  return Expanded(
                    child: Semantics(
                      selected: selected,
                      button: true,
                      label: item.badgeCount > 0
                          ? '${item.label}, ${item.badgeCount} items'
                          : item.label,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AuraRadii.pill),
                        onTap: () => onTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 4,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AuraColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AuraRadii.pill),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    selected ? item.activeIcon : item.icon,
                                    size: 20,
                                    color: selected
                                        ? AuraColors.warmIvory
                                        : AuraColors.onSurfaceVariant,
                                  ),
                                  if (item.badgeCount > 0)
                                    Positioned(
                                      right: -8,
                                      top: -4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? AuraColors.warmIvory
                                              : AuraColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '${item.badgeCount}',
                                          style: AuraTheme.monoMd(
                                            size: 9,
                                            color: selected
                                                ? AuraColors.primary
                                                : AuraColors.warmIvory,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AuraTheme.labelSm(
                                  color: selected
                                      ? AuraColors.warmIvory
                                      : AuraColors.onSurfaceVariant,
                                ).copyWith(
                                  fontSize: 10,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Semantic pill badge for order, product, and tailor workflow states.
class AuraStatusBadge extends StatelessWidget {
  const AuraStatusBadge({
    super.key,
    required this.label,
    this.tone = AuraBadgeTone.neutral,
  });

  final String label;
  final AuraBadgeTone tone;

  factory AuraStatusBadge.fromStatus(String status) {
    final normalized = status.toLowerCase();
    if (normalized.contains('deliver') ||
        normalized.contains('complet') ||
        normalized.contains('publish') ||
        normalized.contains('ready') ||
        normalized == 'in stock') {
      return AuraStatusBadge(label: status, tone: AuraBadgeTone.success);
    }
    if (normalized.contains('cancel') ||
        normalized.contains('low stock') ||
        normalized.contains('reject')) {
      return AuraStatusBadge(label: status, tone: AuraBadgeTone.error);
    }
    if (normalized.contains('sold out') ||
        normalized.contains('stitching') ||
        normalized.contains('progress')) {
      return AuraStatusBadge(label: status, tone: AuraBadgeTone.dark);
    }
    if (normalized.contains('new') ||
        normalized.contains('pending') ||
        normalized.contains('preparing') ||
        normalized.contains('processing') ||
        normalized.contains('accept')) {
      return AuraStatusBadge(label: status, tone: AuraBadgeTone.primary);
    }
    return AuraStatusBadge(label: status, tone: AuraBadgeTone.neutral);
  }

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    switch (tone) {
      case AuraBadgeTone.primary:
        bg = AuraColors.primary;
        fg = AuraColors.warmIvory;
      case AuraBadgeTone.success:
        bg = AuraColors.success;
        fg = AuraColors.onSuccess;
      case AuraBadgeTone.error:
        bg = AuraColors.error;
        fg = AuraColors.onError;
      case AuraBadgeTone.dark:
        bg = AuraColors.espressoCharcoal;
        fg = AuraColors.warmIvory;
      case AuraBadgeTone.neutral:
        bg = AuraColors.surfaceContainerHigh;
        fg = AuraColors.espressoCharcoal;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AuraRadii.pill),
      ),
      child: Text(
        label.toUpperCase(),
        style: AuraTheme.labelSm(color: fg).copyWith(
          fontSize: 10,
          letterSpacing: 0.7,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

enum AuraBadgeTone { primary, success, error, dark, neutral }

/// Silk-wave clipper for editorial hero bottoms.
class SilkWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 28)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height,
        size.width * 0.55,
        size.height - 18,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height - 34,
        size.width,
        size.height - 10,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class AuraLoadingState extends StatelessWidget {
  const AuraLoadingState({super.key, this.message = 'Curating your atelier...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AuraSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AuraColors.primary),
            const SizedBox(height: AuraSpacing.md),
            Text(message, style: AuraTheme.bodyMd()),
          ],
        ),
      ),
    );
  }
}

class AuraEmptyState extends StatelessWidget {
  const AuraEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AuraSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: AuraColors.champagneBeige,
              child: Icon(icon, size: 32, color: AuraColors.primary),
            ),
            const SizedBox(height: AuraSpacing.md),
            Text(title, style: AuraTheme.headlineMd(), textAlign: TextAlign.center),
            const SizedBox(height: AuraSpacing.xs),
            Text(subtitle, style: AuraTheme.bodyMd(), textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AuraSpacing.lg),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class AuraErrorState extends StatelessWidget {
  const AuraErrorState({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AuraEmptyState(
      icon: Icons.error_outline,
      title: 'Unable to Load',
      subtitle: message,
      actionLabel: onRetry != null ? 'Try Again' : null,
      onAction: onRetry,
    );
  }
}
class AuraBagActionButton extends StatelessWidget {
  const AuraBagActionButton({
    super.key,
    required this.count,
    required this.onPressed,
  });

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = count > 0 ? 'Shopping Bag, $count items' : 'Shopping Bag';
    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              tooltip: label,
              onPressed: onPressed,
              icon: const Icon(
                Icons.shopping_bag_outlined,
                color: AuraColors.espressoCharcoal,
              ),
            ),
            if (count > 0)
              Positioned(
                right: 6,
                top: 6,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    decoration: const BoxDecoration(
                      color: AuraColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$count',
                      style: AuraTheme.monoMd(
                        color: AuraColors.warmIvory,
                        size: 10,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

