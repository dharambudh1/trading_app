import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Markets'),
        actions: [
          IconButton(
            tooltip: _isGridView ? 'Switch to list view' : 'Switch to grid view',
            icon: Icon(
              _isGridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
        ],
      ),
      body: Column(
        children: [
          FeedControlsBar(marketFeed: widget.marketFeed),
          if (!_isGridView)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              color: palette.canvas,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SYMBOL · NSE',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: palette.textSecondary,
                    ),
                  ),
                  Text(
                    'LTP · DAY CHANGE',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isGridView
                ? GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.48,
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
