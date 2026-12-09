import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/widgets/price_flash_badge.dart';
import '../../../../domain/market/stock_quote.dart';

/// Single stock row inside a watchlist.
///
/// Bound via [ValueKey] on symbol in the parent [ReorderableListView] so drag
/// reorders preserve exact symbol-to-price bindings.
class WatchlistStockRow extends StatelessWidget {
  const WatchlistStockRow({
    super.key,
    required this.symbol,
    required this.quoteListenable,
    required this.reorderIndex,
    required this.isEditMode,
    required this.onTap,
    required this.onRemove,
  });

  final String symbol;
  final ValueListenable<StockQuote> quoteListenable;
  final int reorderIndex;
  final bool isEditMode;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final info = StockUniverse.require(symbol);

    return Material(
      color: palette.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: reorderIndex,
                child: Padding(
                  padding: const EdgeInsets.only(right: 10, top: 4, bottom: 4),
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    size: 20,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          info.symbol,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: palette.elevatedSurface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'NSE',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              PriceFlashBadge(quoteListenable: quoteListenable),
              if (isEditMode) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Remove $symbol',
                  icon: Icon(
                    Icons.remove_circle_outline_rounded,
                    color: palette.loss,
                    size: 21,
                  ),
                  onPressed: onRemove,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
