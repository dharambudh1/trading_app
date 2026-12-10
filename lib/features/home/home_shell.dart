import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_extensions.dart';
import '../../core/navigation/safe_navigation.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../domain/market/market_feed.dart';
import '../../domain/portfolio/portfolio_repository.dart';
import '../holdings/presentation/holdings_screen.dart';
import '../markets/presentation/markets_screen.dart';
import '../orders/presentation/orders_screen.dart';
import '../trade/presentation/buy_sell_ticket_screen.dart';
import '../watchlist/presentation/watchlist_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.marketFeed,
    required this.portfolioRepository,
  });

  final MarketFeed marketFeed;
  final PortfolioRepository portfolioRepository;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _openBuySellTicket(String symbol) {
    SafeNav.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BuySellTicketScreen(
          initialSymbol: symbol,
          marketFeed: widget.marketFeed,
          portfolioRepository: widget.portfolioRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: [
              WatchlistScreen(
                marketFeed: widget.marketFeed,
                onOpenTicket: _openBuySellTicket,
              ),
              MarketsScreen(
                marketFeed: widget.marketFeed,
                onOpenTicket: _openBuySellTicket,
              ),
              HoldingsScreen(
                marketFeed: widget.marketFeed,
                onOpenTicket: _openBuySellTicket,
              ),
              OrdersScreen(
                portfolioRepository: widget.portfolioRepository,
                onOpenTicket: _openBuySellTicket,
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingNavBar(
              selectedIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
              items: [
                FloatingNavItem(
                  icon: Icons.bookmark_border_rounded,
                  activeIcon: Icons.bookmark_rounded,
                  label: l10n.tabWatchlist,
                ),
                FloatingNavItem(
                  icon: Icons.show_chart_rounded,
                  activeIcon: Icons.candlestick_chart_rounded,
                  label: l10n.tabMarkets,
                ),
                FloatingNavItem(
                  icon: Icons.pie_chart_outline_rounded,
                  activeIcon: Icons.pie_chart_rounded,
                  label: l10n.tabHoldings,
                ),
                FloatingNavItem(
                  icon: Icons.receipt_long_outlined,
                  activeIcon: Icons.receipt_long_rounded,
                  label: l10n.tabOrders,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
