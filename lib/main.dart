import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/storage/key_value_store.dart';
import 'data/market/mock_market_feed.dart';
import 'data/portfolio/local_portfolio_repository.dart';
import 'data/watchlist/local_watchlist_repository.dart';

// App entry point that configures edge-to-edge UI and dependency wiring.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final prefs = await SharedPreferences.getInstance();
  final store = SharedPreferencesStore(prefs);
  final marketFeed = MockMarketFeed();
  final watchlistRepository = LocalWatchlistRepository(store);
  final portfolioRepository = LocalPortfolioRepository(
    store: store,
    marketFeed: marketFeed,
  );

  runApp(
    TradingApp(
      store: store,
      marketFeed: marketFeed,
      watchlistRepository: watchlistRepository,
      portfolioRepository: portfolioRepository,
      ownsDependencies: true,
    ),
  );
}
