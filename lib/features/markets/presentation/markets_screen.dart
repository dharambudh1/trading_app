import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/zero21_brand.dart';
import '../../../../domain/market/market_feed.dart';
import 'widgets/feed_controls_bar.dart';
import 'widgets/market_stock_tile.dart';

/// Continuously updating live market overview surface displaying all 10 NSE stocks
/// in list or 2-column grid layout with configurable tick speed controls.
class MarketsScreen extends StatefulWidget {
  const MarketsScreen({
    super.key,
    required this.marketFeed,
    required this.onOpenTicket,
  });

  final MarketFeed marketFeed;
  final void Function(String symbol) onOpenTicket;

  @override
  // Creates mutable state tracking list vs grid layout selection.
  State<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends State<MarketsScreen> {
  bool _isGridView = false;

  @override
  // Renders minimalist AppBar, live speed bar, and animated list/grid stocks.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Zero21CandleMark(size: 20),
            const SizedBox(width: 9),
            Text(l10n.marketsTitle),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _isGridView
                ? l10n.switchToListTooltip
                : l10n.switchToGridTooltip,
            icon: AppIcon(
              _isGridView
                  ? HugeIcons.strokeRoundedLeftToRightListBullet
                  : HugeIcons.strokeRoundedGridView,
              size: 19,
              color: palette.textSecondary,
            ),
            // Toggles cleanly between dense list and 2-column grid layouts.
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
        ],
      ),
      body: Column(
        children: [
          FeedControlsBar(marketFeed: widget.marketFeed),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _isGridView
                  ? GridView.builder(
                      key: const ValueKey('markets_grid_view'),
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        14,
                        16,
                        AppTheme.floatingNavClearance,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.5,
                          ),
                      itemCount: StockUniverse.all.length,
                      // Builds an isolated Grid MarketStockTile for index.
                      itemBuilder: (context, index) {
                        final stock = StockUniverse.all[index];
                        return MarketStockTile(
                          key: ValueKey('grid_${stock.symbol}'),
                          stock: stock,
                          quoteListenable: widget.marketFeed.watchSymbol(
                            stock.symbol,
                          ),
                          isGrid: true,
                          // Opens pre-filled trade ticket when tile is tapped.
                          onTap: () => widget.onOpenTicket(stock.symbol),
                        );
                      },
                    )
                  : ListView.builder(
                      key: const ValueKey('markets_list_view'),
                      padding: const EdgeInsets.only(
                        bottom: AppTheme.floatingNavClearance,
                      ),
                      itemCount: StockUniverse.all.length,
                      // Builds an isolated hairline-separated list stock row.
                      itemBuilder: (context, index) {
                        final stock = StockUniverse.all[index];
                        return MarketStockTile(
                          key: ValueKey('list_${stock.symbol}'),
                          stock: stock,
                          quoteListenable: widget.marketFeed.watchSymbol(
                            stock.symbol,
                          ),
                          isGrid: false,
                          // Opens pre-filled trade ticket when row is tapped.
                          onTap: () => widget.onOpenTicket(stock.symbol),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
