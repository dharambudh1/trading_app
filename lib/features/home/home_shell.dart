import 'package:material_ui/material_ui.dart';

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
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final MarketFeed marketFeed;
  final PortfolioRepository portfolioRepository;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _openBuySellTicket(String symbol) {
    Navigator.of(context).push(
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
    return Scaffold(
      body: IndexedStack(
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
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            selectedIcon: Icon(Icons.candlestick_chart_rounded),
            label: 'Markets',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: 'Holdings',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
