import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/pnl_text.dart';
import '../../../../core/widgets/stock_avatar.dart';
import '../../../../domain/market/stock_quote.dart';
import '../../../../domain/portfolio/holding.dart';

/// Displays one held position with real-time LTP, Current Value, and P&L.
///
/// Only the live metrics block rebuilds on ticks for [holding.symbol].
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
    final stock = StockUniverse.require(holding.symbol);

    return RepaintBoundary(
      child: AppCard(
        onTap: onTap,
        margin: const EdgeInsets.fromLTRB(14, 4, 14, 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        borderRadius: 16,
        child: Column(
          children: [
            Row(
              children: [
                StockAvatar(stock: stock, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          holding.symbol,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.elevatedSurface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.qtyPill(holding.quantity),
                          style: AppTheme.numericStyle(
                            context,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder<StockQuote>(
                  valueListenable: quoteListenable,
                  builder: (context, quote, _) {
                    final pnl = holding.pnl(quote.lastPrice);
                    final pnlColor = palette.pnlColor(pnl.paise);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: pnlColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: PnlText(
                        pnl: pnl,
                        investedBasis: holding.totalInvested,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 11),
            ValueListenableBuilder<StockQuote>(
              valueListenable: quoteListenable,
              builder: (context, quote, _) {
                final ltp = quote.lastPrice;
                final currentValue = holding.currentValue(ltp);

                return Row(
                  children: [
                    Expanded(
                      child: _SubMetric(
                        label: l10n.avgLabel,
                        value: holding.avgCost.formatInr(),
                      ),
                    ),
                    Expanded(
                      child: _SubMetric(
                        label: l10n.ltpLabel,
                        value: ltp.formatInr(),
                        align: CrossAxisAlignment.center,
                      ),
                    ),
                    Expanded(
                      child: _SubMetric(
                        label: l10n.valueLabel,
                        value: currentValue.formatInr(),
                        align: CrossAxisAlignment.end,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SubMetric extends StatelessWidget {
  const _SubMetric({
    required this.label,
    required this.value,
    this.align = CrossAxisAlignment.start,
  });

  final String label;
  final String value;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTheme.numericStyle(
            context,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
