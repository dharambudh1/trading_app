import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/preferences_sheet.dart';
import '../../../../domain/market/market_feed.dart';
import 'widgets/feed_controls_bar.dart';
import 'widgets/market_stock_tile.dart';

class MarketsScreen extends StatefulWidget {
  const MarketsScreen({
    super.key,
    required this.marketFeed,
    required this.onOpenTicket,
  });

  final MarketFeed marketFeed;
  final void Function(String symbol) onOpenTicket;

  @override
  State<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends State<MarketsScreen> {
  bool _isGridView = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.marketsTitle),
        actions: [
          IconButton(
            tooltip: _isGridView
                ? l10n.switchToListTooltip
                : l10n.switchToGridTooltip,
            icon: Icon(
              _isGridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
              size: 20,
              color: palette.textSecondary,
            ),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
          const PreferencesButton(),
        ],
      ),
      body: Column(
        children: [
          FeedControlsBar(marketFeed: widget.marketFeed),
          Expanded(
            child: _isGridView
                ? GridView.builder(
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
                    itemBuilder: (context, index) {
                      final stock = StockUniverse.all[index];
                      return MarketStockTile(
                        key: ValueKey('grid_${stock.symbol}'),
                        stock: stock,
                        quoteListenable:
                            widget.marketFeed.watchSymbol(stock.symbol),
                        isGrid: true,
                        onTap: () => widget.onOpenTicket(stock.symbol),
                      );
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      bottom: AppTheme.floatingNavClearance,
                    ),
                    itemCount: StockUniverse.all.length,
                    itemBuilder: (context, index) {
                      final stock = StockUniverse.all[index];
                      return MarketStockTile(
                        key: ValueKey('list_${stock.symbol}'),
                        stock: stock,
                        quoteListenable:
                            widget.marketFeed.watchSymbol(stock.symbol),
                        isGrid: false,
                        onTap: () => widget.onOpenTicket(stock.symbol),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
