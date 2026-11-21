import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../main.dart';

/// Shared frosted-glass bottom navigation bar used across top-level tabs
/// (`Home`, `Explore`, `Library`) with adaptive Light & Obsidian Dark surfaces.
class DundaBottomNavBar extends StatelessWidget {
  /// Active tab identifier: `'home'`, `'explore'`, `'library'`, or `''`.
  final String activeTab;
  final double bottomPadding;

  const DundaBottomNavBar({
    super.key,
    required this.activeTab,
    required this.bottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: EdgeInsets.only(bottom: bottomPadding),
          decoration: BoxDecoration(
            color: p.glassSurface,
            border: Border(
              top: BorderSide(
                color: p.border.withValues(alpha: p.isDark ? 0.65 : 0.85),
                width: 0.8,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: p.isDark ? 0.30 : 0.06),
                blurRadius: 14,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavTabItem(
                    icon: Icons.radio_outlined,
                    activeIcon: Icons.radio_rounded,
                    label: 'Home',
                    isActive: activeTab == 'home',
                    onTap: activeTab == 'home'
                        ? null
                        : () =>
                            Navigator.of(context).pushReplacementNamed('/home'),
                  ),
                  _NavTabItem(
                    icon: Icons.travel_explore_rounded,
                    activeIcon: Icons.travel_explore_rounded,
                    label: 'Explore',
                    isActive: activeTab == 'explore',
                    onTap: activeTab == 'explore'
                        ? null
                        : () => Navigator.of(context)
                            .pushReplacementNamed('/explore'),
                  ),
                  _NavTabItem(
                    icon: Icons.waves_rounded,
                    activeIcon: Icons.waves_rounded,
                    label: 'Library',
                    isActive: activeTab == 'library',
                    onTap: activeTab == 'library'
                        ? null
                        : () => Navigator.of(context)
                            .pushReplacementNamed('/library'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  const _NavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = DundaPalette.of(context);
    final fgColor = isActive
        ? (p.isDark ? p.primary : p.accent)
        : p.onSurfaceVariant;

    return Expanded(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap ?? () {},
          borderRadius: BorderRadius.circular(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                decoration: BoxDecoration(
                  color: isActive
                      ? (p.isDark
                          ? p.primary.withValues(alpha: 0.16)
                          : DundaColors.primaryContainer)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Icon(
                  isActive ? activeIcon : icon,
                  size: 22,
                  color: fgColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DundaTypography.labelSm(
                  color: fgColor,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
