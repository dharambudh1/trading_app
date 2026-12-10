import 'dart:async';

import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_extensions.dart';
import '../../core/navigation/safe_navigation.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../domain/market/market_feed.dart';
import '../../domain/portfolio/portfolio_repository.dart';
import '../holdings/presentation/holdings_screen.dart';
import '../markets/presentation/markets_screen.dart';
import '../orders/presentation/orders_screen.dart';
import '../settings/presentation/settings_screen.dart';
import '../trade/presentation/buy_sell_ticket_screen.dart';
import '../watchlist/presentation/watchlist_screen.dart';

/// Root shell hosting all 5 tabs (Watchlist, Markets, Holdings, Orders, and
/// Settings) with silky animated tab transitions above [FloatingNavBar].
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.marketFeed,
    required this.portfolioRepository,
  });

  final MarketFeed marketFeed;
  final PortfolioRepository portfolioRepository;

  @override
  // Creates mutable state holding the active bottom navigation tab index.
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  int _previousIndex = 0;

  // Navigates smoothly to the Buy/Sell order ticket pre-filled for [symbol].
  void _openBuySellTicket(String symbol) {
    unawaited(
      SafeNav.push<void>(
        context,
        // Constructs the BuySellTicketScreen destination route.
        (_) => BuySellTicketScreen(
          initialSymbol: symbol,
          marketFeed: widget.marketFeed,
          portfolioRepository: widget.portfolioRepository,
        ),
      ),
    );
  }

  // Switches active bottom-navigation tab and records direction for animation.
  void _selectTab(int nextIndex) {
    if (nextIndex == _selectedIndex) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _previousIndex = _selectedIndex;
      _selectedIndex = nextIndex;
    });
  }

  @override
  // Builds the animated stacked tabs floating behind FloatingNavBar.
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final forwardSlide = _selectedIndex >= _previousIndex;

    final tabs = [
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
      SettingsScreen(
        portfolioRepository: widget.portfolioRepository,
        marketFeed: widget.marketFeed,
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          for (var i = 0; i < tabs.length; i++)
            _AnimatedTabPane(
              isActive: i == _selectedIndex,
              forwardDirection: forwardSlide,
              child: tabs[i],
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingNavBar(
              selectedIndex: _selectedIndex,
              onTap: _selectTab,
              items: [
                FloatingNavItem(
                  icon: HugeIcons.strokeRoundedBookmark02,
                  label: l10n.tabWatchlist,
                ),
                FloatingNavItem(
                  icon: HugeIcons.strokeRoundedChartIncrease,
                  label: l10n.tabMarkets,
                ),
                FloatingNavItem(
                  icon: HugeIcons.strokeRoundedPieChart,
                  label: l10n.tabHoldings,
                ),
                FloatingNavItem(
                  icon: HugeIcons.strokeRoundedInvoice01,
                  label: l10n.tabOrders,
                ),
                FloatingNavItem(
                  icon: HugeIcons.strokeRoundedSettings02,
                  label: l10n.tabSettings,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps inactive tabs mounted to preserve scroll position while gating
/// background ticker animations via [TickerMode] for 120fps silky performance.
class _AnimatedTabPane extends StatefulWidget {
  const _AnimatedTabPane({
    required this.isActive,
    required this.forwardDirection,
    required this.child,
  });

  final bool isActive;
  final bool forwardDirection;
  final Widget child;

  @override
  // Creates animation state for a single kept-alive tab pane.
  State<_AnimatedTabPane> createState() => _AnimatedTabPaneState();
}

class _AnimatedTabPaneState extends State<_AnimatedTabPane>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  // Initializes visibility to fully visible for active start tab or hidden.
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: widget.isActive ? 1.0 : 0.0,
    );
  }

  @override
  // Drives enter or exit animation cleanly when active tab changes.
  void didUpdateWidget(covariant _AnimatedTabPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        unawaited(_controller.forward());
      } else {
        unawaited(_controller.reverse());
      }
    }
  }

  @override
  // Disposes the tab transition controller cleanly.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  // Renders fading+sliding view while active, or pauses tickers when offstage.
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: RepaintBoundary(child: widget.child),
      // Updates transition opacity, slide offset, TickerMode, and offstage state.
      builder: (context, child) {
        if (!widget.isActive && _controller.isDismissed) {
          return Offstage(
            offstage: true,
            child: TickerMode(enabled: false, child: child!),
          );
        }

        final curved = Curves.easeOutCubic.transform(_controller.value);
        final sign = widget.forwardDirection ? 1.0 : -1.0;
        final dx = widget.isActive
            ? sign * 0.035 * (1.0 - curved)
            : -sign * 0.02 * (1.0 - curved);

        return TickerMode(
          enabled: widget.isActive || _controller.isAnimating,
          child: IgnorePointer(
            ignoring: !widget.isActive,
            child: Opacity(
              opacity: curved.clamp(0.0, 1.0),
              child: FractionalTranslation(
                translation: Offset(dx, 0),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
