import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../domain/market/market_feed.dart';

/// Compact flat feed speed and pause toolbar for Markets.
class FeedControlsBar extends StatefulWidget {
  const FeedControlsBar({super.key, required this.marketFeed});

  final MarketFeed marketFeed;

  @override
  // Creates mutable state toggling custom slider visibility.
  State<FeedControlsBar> createState() => _FeedControlsBarState();
}

class _FeedControlsBarState extends State<FeedControlsBar> {
  bool _showSlider = false;

  @override
  // Renders live rate status, slider/pause controls, and preset speed chips.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return ValueListenableBuilder<FeedMetrics>(
      valueListenable: widget.marketFeed.metricsListenable,
      // Rebuilds feed toolbar cleanly when tick rate or pause state changes.
      builder: (context, metrics, _) {
        final cfg = metrics.config;
        final statusColor = cfg.isPaused ? palette.textSecondary : palette.gain;

        return Container(
          padding: const EdgeInsets.fromLTRB(18, 4, 10, 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: palette.divider, width: 0.7),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(width: 7),
                  AppIcon(
                    HugeIcons.strokeRoundedActivity01,
                    size: 14,
                    color: statusColor,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      cfg.isPaused
                          ? l10n.feedPaused
                          : l10n.feedLiveStatus(metrics.actualTicksPerSecond),
                      style: AppTheme.numericStyle(
                        context,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: _showSlider
                        ? l10n.hideCustomSliderTooltip
                        : l10n.customRateTooltip,
                    icon: AppIcon(
                      HugeIcons.strokeRoundedSlidersHorizontal,
                      size: 17,
                      color: _showSlider
                          ? palette.textPrimary
                          : palette.textSecondary,
                    ),
                    // Shows or hides the fine-grained tick speed slider.
                    onPressed: () => setState(() => _showSlider = !_showSlider),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: cfg.isPaused
                        ? l10n.resumeFeedTooltip
                        : l10n.pauseFeedTooltip,
                    icon: AppIcon(
                      cfg.isPaused
                          ? HugeIcons.strokeRoundedPlay
                          : HugeIcons.strokeRoundedPause,
                      size: 18,
                      color: palette.textPrimary,
                    ),
                    // Toggles paused vs streaming state on MockMarketFeed.
                    onPressed: () => widget.marketFeed.setPaused(!cfg.isPaused),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final preset in FeedSpeedPreset.values) ...[
                      _SpeedPill(
                        label:
                            '${preset.localize(l10n)} (${l10n.ticksPerSecondShort(preset.ticksPerSecond)})',
                        selected: cfg.ticksPerSecond == preset.ticksPerSecond,
                        // Applies this preset tick rate immediately.
                        onTap: () => widget.marketFeed.setTickRate(
                          preset.ticksPerSecond,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              if (_showSlider) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      l10n.feedRateLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        min: FeedConfig.minTicksPerSecond.toDouble(),
                        max: FeedConfig.maxTicksPerSecond.toDouble(),
                        divisions:
                            FeedConfig.maxTicksPerSecond -
                            FeedConfig.minTicksPerSecond,
                        value: cfg.ticksPerSecond.toDouble(),
                        label: l10n.ticksPerSecondShort(cfg.ticksPerSecond),
                        // Updates target ticks/sec continuously while sliding.
                        onChanged: (value) =>
                            widget.marketFeed.setTickRate(value.round()),
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        l10n.ticksPerSecondShort(cfg.ticksPerSecond),
                        textAlign: TextAlign.end,
                        style: AppTheme.numericStyle(
                          context,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Borderless rounded pill representing a preset tick rate option.
class _SpeedPill extends StatelessWidget {
  const _SpeedPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  // Renders interactive monospace speed preset pill.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? palette.subtleFill : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: AppTheme.numericStyle(
            context,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? palette.textPrimary : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
