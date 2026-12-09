import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/data/watchlist/local_watchlist_repository.dart';

void main() {
  testWidgets('App boots cleanly and navigates across all 4 tabs', (tester) async {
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

    expect(find.text('Watchlist'), findsWidgets);
    expect(find.text('RELIANCE'), findsOneWidget);

    await tester.tap(find.text('Markets'));
    await tester.pump();
    expect(find.text('Live Markets'), findsOneWidget);

    await tester.tap(find.text('Holdings'));
    await tester.pump();
    expect(find.text('No Holdings Yet'), findsOneWidget);

    await tester.tap(find.text('Orders'));
    await tester.pump();
    expect(find.text('Orders & Wallet'), findsOneWidget);
  });
}
