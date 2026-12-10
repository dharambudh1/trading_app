import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import 'app_icon.dart';

/// Restrained centered empty state across Watchlist, Holdings, and Orders.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final AppIconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  // Lays out a calm centered icon badge, headline, helper note, and CTA button.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 96),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: palette.subtleFill,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: AppIcon(icon, size: 24, color: palette.textSecondary),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTheme.displayStyle(
                context,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: palette.textSecondary,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: AppTheme.tickerStyle(
                    context,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: palette.onAccent,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
