import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_spacing.dart';

/// Floating capsule bottom navigation bar with animated scroll-aware hide/show
/// Matches Stitch design: backdrop-blur-30px, rounded-full, border white/10, shadow orange glow
class RmBottomNav extends StatelessWidget {
  const RmBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.visible = true,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool visible;

  static const _items = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      label: 'Ride',
    ),
    _NavItem(
      icon: Icons.photo_library_outlined,
      activeIcon: Icons.photo_library_rounded,
      label: 'Memories',
    ),
    _NavItem(
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
      label: 'Community',
    ),
    _NavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      bottom: visible ? AppSpacing.bottomNavBottom : -100,
      left: AppSpacing.marginMobile,
      right: AppSpacing.marginMobile,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            height: AppSpacing.bottomNavHeight,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer.withValues(alpha: 0.60),
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              border: Border.all(color: AppColors.glassBorder, width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66FF6B00),
                  blurRadius: 32,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(_items.length, (i) {
                final active = i == currentIndex;
                final item = _items[i];
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.circuitOrange.withValues(alpha: 0.10)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            active ? item.activeIcon : item.icon,
                            color: active
                                ? AppColors.circuitOrange
                                : AppColors.onSurfaceVariant,
                            size: 20,
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.label,
                              style: AppTextStyles.labelCaps(
                                color: active
                                    ? AppColors.circuitOrange
                                    : AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class RiderNavigation extends StatelessWidget {
  const RiderNavigation({super.key, required this.index, required this.select});
  final int index;
  final ValueChanged<int> select;
  static const items = [
    (0, Icons.home_outlined, 'Home'),
    (5, Icons.route_outlined, 'Ride'),
    (6, Icons.two_wheeler, 'Garage'),
    (4, Icons.person_outline, 'Profile'),
  ];
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = colors.brightness == Brightness.dark
        ? AppColors.circuitOrange
        : const Color(0xff963f00);
    return Material(
      color: colors.surfaceContainer,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final multi =
                MediaQuery.textScalerOf(context).scale(14) * 4.4 >
                box.maxWidth / 4;
            return Wrap(
              children: [
                for (final item in items)
                  SizedBox(
                    width: box.maxWidth / (multi ? 2 : 4),
                    child: Semantics(
                      selected: index == item.$1,
                      button: true,
                      child: InkWell(
                        onTap: () => select(item.$1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                item.$2,
                                color: item.$1 == index
                                    ? accent
                                    : colors.onSurfaceVariant,
                              ),
                              Text(
                                item.$3,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: item.$1 == index
                                      ? accent
                                      : colors.onSurfaceVariant,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
