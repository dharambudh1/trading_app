import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/pnl_text.dart';
import '../../cubit/holdings_state.dart';

/// Editorial portfolio summary displaying live current value, total P&L,
/// and invested capital without boxed gradient clutter.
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
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: palette.divider, width: 0.7),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.currentValueLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  summary.totalCurrentValue.formatInr(),
                  style: AppTheme.numericStyle(
                    context,
                    fontSize: 29,
                    fontWeight: FontWeight.w700,
                  ),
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
                      style: AppTheme.numericStyle(
                        context,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: palette.textSecondary,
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
