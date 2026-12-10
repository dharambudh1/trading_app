import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import 'app_icon.dart';

/// Descriptor for one option inside SlidingSegmentControl.
class SegmentOption<T> {
  const SegmentOption({
    required this.value,
    required this.label,
    this.icon,
    this.activeColor,
    this.buttonKey,
  });

  final T value;
  final String label;
  final AppIconData? icon;
  final Color? activeColor;
  final Key? buttonKey;
}

/// Clean sliding segmented control with subtle elevation and zero heavy outlines.
class SlidingSegmentControl<T> extends StatelessWidget {
  const SlidingSegmentControl({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.height = 42,
  });

  final List<SegmentOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  // Builds an animated sliding thumb pill beneath evenly spaced option labels.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final selectedIdx = options
        // Matches selectedValue against available options.
        .indexWhere((o) => o.value == selectedValue)
        .clamp(0, options.length - 1);
    final selectedOption = options[selectedIdx];
    final hasCustomColor = selectedOption.activeColor != null;
    final thumbColor = hasCustomColor
        ? selectedOption.activeColor!.withValues(alpha: 0.16)
        : palette.canvas;
    final textActiveColor = selectedOption.activeColor ?? palette.textPrimary;

    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.subtleFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        // Computes fixed equal segment width from available parent constraints.
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / options.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                left: selectedIdx * itemWidth,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: thumbColor,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: hasCustomColor
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (final option in options)
                    Expanded(
                      child: InkWell(
                        key: option.buttonKey,
                        borderRadius: BorderRadius.circular(9),
                        // Emits the tapped segment value to the caller.
                        onTap: () => onChanged(option.value),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (option.icon != null) ...[
                                AppIcon(
                                  option.icon!,
                                  size: 14,
                                  color: option.value == selectedValue
                                      ? textActiveColor
                                      : palette.textSecondary,
                                  strokeWidth: 1.8,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  option.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.tickerStyle(
                                    context,
                                    fontSize: 13,
                                    fontWeight: option.value == selectedValue
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    letterSpacing: -0.1,
                                    color: option.value == selectedValue
                                        ? textActiveColor
                                        : palette.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
