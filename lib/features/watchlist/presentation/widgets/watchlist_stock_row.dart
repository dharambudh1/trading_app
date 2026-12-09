import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/price_flash_badge.dart';
import '../../../../core/widgets/stock_avatar.dart';
import '../../../../domain/market/stock_quote.dart';

/// Modern card-styled watchlist row with monogram avatar, live sparkline,
/// scoped price flash badge, and drag-reorder support.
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
    final l10n = context.l10n;
    final info = StockUniverse.require(symbol);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      borderRadius: 16,
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: reorderIndex,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Icon(
                Icons.drag_indicator_rounded,
                size: 19,
                color: palette.textSecondary.withValues(alpha: 0.75),
              ),
            ),
          ),
          const SizedBox(width: 4),
          StockAvatar(stock: info, size: 38),
          const SizedBox(width: 10),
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
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.elevatedSurface,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          l10n.exchangeNse,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: palette.textSecondary,
                          ),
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
                    fontSize: 11.5,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PriceFlashBadge(
            quoteListenable: quoteListenable,
            showSparkline: !isEditMode,
            priceFontSize: 14.5,
          ),
          if (isEditMode) ...[
            const SizedBox(width: 4),
            IconButton(
              tooltip: l10n.removeStockTooltip(symbol),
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
    );
  }
}
