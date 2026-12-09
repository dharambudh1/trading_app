import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/pnl_text.dart';
import '../../../../domain/market/stock_quote.dart';
import '../../../../domain/portfolio/holding.dart';

/// Clean hairline-separated holding row showing qty, avg cost, live LTP,
/// current value, and P&L (₹ and %).
class HoldingRow extends StatelessWidget {
  const HoldingRow({
    super.key,
    required this.holding,
    required this.quoteListenable,
    required this.onTap,
  });

  final Holding holding;
  final ValueListenable<StockQuote> quoteListenable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return RepaintBoundary(
      child: Material(
        color: palette.canvas,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: palette.divider, width: 0.7),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        holding.symbol,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.sharesAtAvg(
                          holding.quantity,
                          holding.avgCost.formatInr(),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.numericStyle(
                          context,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ValueListenableBuilder<StockQuote>(
                  valueListenable: quoteListenable,
                  builder: (context, quote, _) {
                    final ltp = quote.lastPrice;
                    final currentValue = holding.currentValue(ltp);
                    final pnl = holding.pnl(ltp);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        PnlText(
                          pnl: pnl,
                          investedBasis: holding.totalInvested,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${currentValue.formatInr()} · ${l10n.ltpLabel} ${ltp.formatInr()}',
                          style: AppTheme.numericStyle(
                            context,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
