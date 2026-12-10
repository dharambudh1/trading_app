import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import 'app_icon.dart';

/// Descriptor for one destination in the floating bottom navigation capsule.
class FloatingNavItem {
  const FloatingNavItem({required this.icon, required this.label});

  final AppIconData icon;
  final String label;
}

/// Restrained frosted-glass floating capsule navigation bar.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  // Renders the blurred capsule bar containing animated navigation tabs.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.canvas.withValues(alpha: 0),
            palette.canvas.withValues(alpha: 0.92),
            palette.canvas,
          ],
          stops: const [0.0, 0.45, 0.88],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: RepaintBoundary(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.navBackground,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: palette.gold.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(
                            child: _NavTab(
                              item: items[i],
                              selected: i == selectedIndex,
                              // Notifies parent HomeShell when user taps this tab.
                              onTap: () => onTap(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Individual animated pill inside FloatingNavBar.
class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  // Builds an animated pill with warm 021.trade gold accent and sharp contrast.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final iconColor = selected
        ? palette.gold
        : palette.textPrimary.withValues(alpha: 0.72);
    final labelColor = selected
        ? palette.textPrimary
        : palette.textPrimary.withValues(alpha: 0.75);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(25),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          height: double.infinity,
          decoration: BoxDecoration(
            color: selected ? palette.subtleFill : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
            border: selected
                ? Border.all(
                    color: palette.gold.withValues(alpha: 0.35),
                    width: 0.7,
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: AppIcon(
                  item.icon,
                  size: 18,
                  color: iconColor,
                  strokeWidth: selected ? 2.1 : 1.65,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.tickerStyle(
                  context,
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: -0.1,
                  color: labelColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
