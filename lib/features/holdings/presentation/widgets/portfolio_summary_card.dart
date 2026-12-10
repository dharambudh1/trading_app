import 'package:flutter/foundation.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/odometer_text.dart';
import '../../../../core/widgets/pnl_text.dart';
import '../../cubit/holdings_state.dart';

/// Editorial portfolio summary displaying live current value with odometer roll,
/// total P&L, and invested capital without boxed gradient clutter.
class PortfolioSummaryCard extends StatefulWidget {
  const PortfolioSummaryCard({super.key, required this.summaryListenable});

  final ValueListenable<PortfolioSummary> summaryListenable;

  // Creates stateful odometer-direction tracking state for PortfolioSummaryCard.
  @override
  State<PortfolioSummaryCard> createState() => _PortfolioSummaryCardState();
}

class _PortfolioSummaryCardState extends State<PortfolioSummaryCard> {
  late Money _lastValue;
  bool _rollingUp = true;

  // Initializes the baseline value used to determine odometer roll direction.
  @override
  void initState() {
    super.initState();
    _lastValue = widget.summaryListenable.value.totalCurrentValue;
  }

  // Builds the summary card reacting exclusively to summaryListenable ticks.
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return RepaintBoundary(
      child: ValueListenableBuilder<PortfolioSummary>(
        valueListenable: widget.summaryListenable,
        // Recomputes roll direction and updates aggregate portfolio KPIs.
        builder: (context, summary, _) {
          if (summary.totalCurrentValue != _lastValue) {
            _rollingUp = summary.totalCurrentValue >= _lastValue;
            _lastValue = summary.totalCurrentValue;
          }

          return Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.divider, width: 0.7),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIcon(
                      HugeIcons.strokeRoundedPieChart,
                      size: 14,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.currentValueLabel,
                      style: AppTheme.eyebrowStyle(context, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                OdometerText(
                  text: summary.totalCurrentValue.formatInr(),
                  style: AppTheme.tickerStyle(
                    context,
                    fontSize: 31,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.9,
                    tabular: true,
                  ),
                  rollUp: _rollingUp,
                  enabled: palette.odometerEnabled,
                ),
                const SizedBox(height: 4),
                PnlText(
                  pnl: summary.totalPnl,
                  investedBasis: summary.totalInvested,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      '${l10n.investedLabel}  ',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: palette.textSecondary,
                      ),
                    ),
                    Text(
                      summary.totalInvested.formatInr(),
                      style: AppTheme.numericStyle(
                        context,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      l10n.totalPnlHeld(summary.holdingCount),
                      style: AppTheme.eyebrowStyle(
                        context,
                        fontSize: 10.5,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
