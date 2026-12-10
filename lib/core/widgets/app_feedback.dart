import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import 'app_icon.dart';

/// Displays consistent floating HugeIcon-badged notifications across screens.
abstract final class AppFeedback {
  // Shows a celebratory success notification banner at the bottom.
  static void showSuccess(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: HugeIcons.strokeRoundedCheckmarkCircle02,
      tint: context.palette.gain,
    );
  }

  // Shows an inline error notification banner when an operation fails.
  static void showError(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: HugeIcons.strokeRoundedAlertCircle,
      tint: context.palette.loss,
    );
  }

  // Shows a neutral informational notification banner cleanly.
  static void showInfo(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: HugeIcons.strokeRoundedInformationCircle,
      tint: context.palette.textPrimary,
    );
  }

  // Builds and presents the floating SnackBar safely when ScaffoldMessenger exists.
  static void _show(
    BuildContext context, {
    required String message,
    required AppIconData icon,
    required Color tint,
  }) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final palette = context.palette;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: palette.surface,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: palette.divider, width: 0.8),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              AppIcon(icon, size: 19, color: tint),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
