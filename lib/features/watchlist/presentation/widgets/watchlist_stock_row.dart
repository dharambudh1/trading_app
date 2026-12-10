import 'package:flutter/foundation.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/price_flash_badge.dart';
import '../../../../domain/market/stock_quote.dart';

/// Clean hairline-separated watchlist ticker row prioritizing typography,
/// numeric legibility, and real-time tick updates.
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
  // Renders drag grip, stock identity, live Odometer/Flash price, and edit button.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final info = StockUniverse.require(symbol);

    return Material(
      color: palette.canvas,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 13, 16, 13),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: palette.divider, width: 0.7),
            ),
          ),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: reorderIndex,
                child: Padding(
                  key: ValueKey('drag_handle_$symbol'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  child: AppIcon(
                    HugeIcons.strokeRoundedDragDropVertical,
                    size: 18,
                    color: palette.textSecondary.withValues(alpha: 0.5),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      info.symbol,
                      style: AppTheme.tickerStyle(context, fontSize: 15.5),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: info.companyName,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: ' · ${l10n.exchangeNse}',
                            style: AppTheme.monoStyle(
                              context,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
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
              if (isEditMode) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: l10n.removeStockTooltip(symbol),
                  icon: AppIcon(
                    HugeIcons.strokeRoundedRemoveCircle,
                    color: palette.loss,
                    size: 20,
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
