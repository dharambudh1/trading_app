import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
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

    return RepaintBoundary(
      child: ValueListenableBuilder<PortfolioSummary>(
        valueListenable: summaryListenable,
        builder: (context, summary, _) {
          return Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'TOTAL P&L (${summary.holdingCount} HELD)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: palette.textSecondary,
                      ),
                    ),
                    PnlText(
                      pnl: summary.totalPnl,
                      investedBasis: summary.totalInvested,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ],
                ),
                const Divider(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _MetricBlock(
                        label: 'Invested',
                        value: summary.totalInvested.formatInr(),
                      ),
                    ),
                    Expanded(
                      child: _MetricBlock(
                        label: 'Current Value',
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
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
