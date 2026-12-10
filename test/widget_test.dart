import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/data/watchlist/local_watchlist_repository.dart';

void main() {
  testWidgets('App boots cleanly and navigates across all 4 tabs', (
    tester,
  ) async {
    final store = MemoryKeyValueStore();
    final feed = MockMarketFeed(autoStart: false);
    final watchlistRepo = LocalWatchlistRepository(store);
    final portfolioRepo = LocalPortfolioRepository(
      store: store,
      marketFeed: feed,
    );

    await tester.pumpWidget(
      TradingApp(
        store: store,
        marketFeed: feed,
        watchlistRepository: watchlistRepo,
        portfolioRepository: portfolioRepo,
        ownsDependencies: true,
      ),
    );

    expect(find.byType(HugeIcon), findsWidgets);
    expect(find.text('Watchlist'), findsWidgets);
    expect(find.text('RELIANCE'), findsOneWidget);

    await tester.tap(find.text('Markets'));
    await tester.pumpAndSettle();
    expect(find.text('Markets'), findsWidgets);
    expect(find.text('Slow (5/s)'), findsOneWidget);
    expect(find.text('SBIN'), findsOneWidget);

    await tester.tap(find.text('Holdings'));
    await tester.pumpAndSettle();
    expect(find.text('No Holdings Yet'), findsOneWidget);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('Orders'), findsWidgets);
    expect(find.text('WALLET BALANCE'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Paper Trading Account'), findsOneWidget);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();

    // Tapping New Order button navigates via animated AppPageRoute to Buy / Sell
    await tester.tap(find.byTooltip('New Order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(find.byType(SlideTransition), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.text('Buy / Sell'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('WALLET BALANCE'), findsOneWidget);
  });
}
