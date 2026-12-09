import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../domain/market/market_feed.dart';

/// Real-time feed speed and pause controls for testing normal and stress loads.
class FeedControlsBar extends StatefulWidget {
  const FeedControlsBar({
    super.key,
    required this.marketFeed,
  });

  final MarketFeed marketFeed;

  @override
  State<FeedControlsBar> createState() => _FeedControlsBarState();
}

class _FeedControlsBarState extends State<FeedControlsBar> {
  bool _showSlider = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return ValueListenableBuilder<FeedMetrics>(
      valueListenable: widget.marketFeed.metricsListenable,
      builder: (context, metrics, _) {
        final cfg = metrics.config;
        final isStress = cfg.ticksPerSecond >= 50;
        final statusColor = cfg.isPaused
            ? palette.textSecondary
            : (isStress ? palette.accent : palette.gain);

        return Container(
          margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cfg.isPaused
                              ? l10n.feedPaused
                              : l10n.feedLiveStatus(
                                  metrics.actualTicksPerSecond,
                                  cfg.ticksPerSecond,
                                ),
                          style: AppTheme.numericStyle(
                            context,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: cfg.isPaused
                                ? palette.textSecondary
                                : palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: _showSlider
                        ? l10n.hideCustomSliderTooltip
                        : l10n.customRateTooltip,
                    icon: Icon(
                      Icons.tune_rounded,
                      size: 19,
                      color: _showSlider
                          ? palette.accent
                          : palette.textSecondary,
                    ),
                    onPressed: () =>
                        setState(() => _showSlider = !_showSlider),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: cfg.isPaused
                        ? l10n.resumeFeedTooltip
                        : l10n.pauseFeedTooltip,
                    icon: Icon(
                      cfg.isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      size: 21,
                      color: palette.textPrimary,
                    ),
                    onPressed: () =>
                        widget.marketFeed.setPaused(!cfg.isPaused),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final preset in FeedSpeedPreset.values) ...[
                      ChoiceChip(
                        label: Text(
                          '${preset.localize(l10n)} (${l10n.ticksPerSecondShort(preset.ticksPerSecond)})',
                        ),
                        selected: cfg.ticksPerSecond == preset.ticksPerSecond,
                        visualDensity: VisualDensity.compact,
                        labelStyle: AppTheme.numericStyle(
                          context,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: cfg.ticksPerSecond == preset.ticksPerSecond
                              ? palette.accent
                              : palette.textSecondary,
                        ),
                        selectedColor: palette.accent.withValues(alpha: 0.16),
                        backgroundColor: palette.elevatedSurface,
                        side: BorderSide(
                          color: cfg.ticksPerSecond == preset.ticksPerSecond
                              ? palette.accent
                              : palette.border,
                        ),
                        onSelected: (_) => widget.marketFeed
                            .setTickRate(preset.ticksPerSecond),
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
                        divisions: FeedConfig.maxTicksPerSecond -
                            FeedConfig.minTicksPerSecond,
                        value: cfg.ticksPerSecond.toDouble(),
                        label: l10n.ticksPerSecondShort(cfg.ticksPerSecond),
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
                          fontWeight: FontWeight.w700,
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
