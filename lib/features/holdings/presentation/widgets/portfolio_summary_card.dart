import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/pnl_text.dart';
import '../../cubit/holdings_state.dart';

class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({
    super.key,
    required this.summaryListenable,
  });

  final ValueListenable<PortfolioSummary> summaryListenable;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return RepaintBoundary(
      child: ValueListenableBuilder<PortfolioSummary>(
        valueListenable: summaryListenable,
        builder: (context, summary, _) {
          final pnlColor = palette.pnlColor(summary.totalPnl.paise);
          final double valueRatio = summary.totalInvested.paise > 0
              ? (summary.totalCurrentValue.paise / summary.totalInvested.paise)
                  .clamp(0.0, 1.5)
              : 1.0;

          return AppCard(
            margin: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            padding: const EdgeInsets.all(18),
            borderRadius: 20,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.heroStart, palette.heroEnd],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.totalPnlHeld(summary.holdingCount),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: palette.textSecondary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: pnlColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: pnlColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: PnlText(
                        pnl: summary.totalPnl,
                        investedBasis: summary.totalInvested,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    value: (valueRatio / 1.5).clamp(0.08, 1.0),
                    backgroundColor: palette.elevatedSurface,
                    color: pnlColor,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _MetricBlock(
                        label: l10n.investedLabel,
                        value: summary.totalInvested.formatInr(),
                      ),
                    ),
                    Expanded(
                      child: _MetricBlock(
                        label: l10n.currentValueLabel,
                        value: summary.totalCurrentValue.formatInr(),
                        alignEnd: true,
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

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppTheme.numericStyle(
            context,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
