import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/pnl_text.dart';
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

    return RepaintBoundary(
      child: Material(
        color: palette.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: palette.border)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            holding.symbol,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: palette.elevatedSurface,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              '${holding.quantity} Qty',
                              style: AppTheme.numericStyle(
                                context,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ValueListenableBuilder<StockQuote>(
                      valueListenable: quoteListenable,
                      builder: (context, quote, _) {
                        return PnlText(
                          pnl: holding.pnl(quote.lastPrice),
                          investedBasis: holding.totalInvested,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<StockQuote>(
                  valueListenable: quoteListenable,
                  builder: (context, quote, _) {
                    final ltp = quote.lastPrice;
                    final currentValue = holding.currentValue(ltp);

                    return Row(
                      children: [
                        Expanded(
                          child: _SubMetric(
                            label: 'Avg',
                            value: holding.avgCost.formatInr(),
                          ),
                        ),
                        Expanded(
                          child: _SubMetric(
                            label: 'LTP',
                            value: ltp.formatInr(),
                            align: CrossAxisAlignment.center,
                          ),
                        ),
                        Expanded(
                          child: _SubMetric(
                            label: 'Value',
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
            fontSize: 11,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: AppTheme.numericStyle(
            context,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
