import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/price_flash_badge.dart';
import '../../../../domain/market/stock_info.dart';
import '../../../../domain/market/stock_quote.dart';

/// Market overview cell/row isolated with [RepaintBoundary] so ticks update
/// only the affected stock cell.
class MarketStockTile extends StatelessWidget {
  const MarketStockTile({
    super.key,
    required this.stock,
    required this.quoteListenable,
    required this.onTap,
    this.isGrid = false,
  });

  final StockInfo stock;
  final ValueListenable<StockQuote> quoteListenable;
  final VoidCallback onTap;
  final bool isGrid;

  // Renders either a square grid card or compact list row with isolated quote ticks.
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final sectorText = stock.sector.localize(l10n);

    if (isGrid) {
      return RepaintBoundary(
        child: Material(
          color: palette.surface,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.divider, width: 0.7),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stock.symbol,
                        style: AppTheme.tickerStyle(context, fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        stock.companyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: PriceFlashBadge(
                      quoteListenable: quoteListenable,
                      priceFontSize: 15.5,
                      crossAxisAlignment: CrossAxisAlignment.start,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: Material(
        color: palette.canvas,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        stock.symbol,
                        style: AppTheme.tickerStyle(context, fontSize: 15.5),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          text: stock.companyName,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                          children: [
                            TextSpan(
                              text: ' · $sectorText',
                              style: AppTheme.monoStyle(
                                context,
                                fontSize: 10,
                                letterSpacing: 0,
                                color: palette.textSecondary.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                PriceFlashBadge(
                  quoteListenable: quoteListenable,
                  priceFontSize: 15.5,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
