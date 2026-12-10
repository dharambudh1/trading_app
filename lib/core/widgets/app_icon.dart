import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Alias for stroke-rounded icon data provided by the `hugeicons` package.
typedef AppIconData = List<List<dynamic>>;

/// Renders a crisp stroke-rounded HugeIcon with consistent stroke weight.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color,
    this.strokeWidth = 1.8,
  });

  final AppIconData icon;
  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  // Builds the themed SVG vector icon using default IconTheme color when unset.
  Widget build(BuildContext context) {
    final resolvedColor = color ?? IconTheme.of(context).color;
    return HugeIcon(
      icon: icon,
      size: size,
      color: resolvedColor,
      strokeWidth: strokeWidth,
    );
  }
}

/// Minimalist HugeIcons back button used inside pushed AppBar routes.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  // Navigates cleanly back to the previous route using SafeNav fallback.
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      icon: const AppIcon(HugeIcons.strokeRoundedArrowLeft01, size: 22),
    );
  }
}
