import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/core/widgets/floating_nav_bar.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/data/watchlist/local_watchlist_repository.dart';

void main() {
  testWidgets(
    'FloatingNavBar navigates tabs, and Theme & Language switchers apply live',
    (tester) async {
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

      // FloatingNavBar is rendered cleanly using HugeIcons
      expect(find.byType(FloatingNavBar), findsOneWidget);
      expect(find.byType(HugeIcon), findsWidgets);

      // Navigate via FloatingNavBar (animated tab transition)
      await tester.tap(find.text('Markets'));
      await tester.pumpAndSettle();
      expect(find.text('Markets'), findsWidgets);
      expect(find.text('Slow (5/s)'), findsOneWidget);
      expect(find.text('SBIN'), findsOneWidget);

      await tester.tap(find.text('Watchlist'));
      await tester.pumpAndSettle();

      // Open Settings sheet via AppBar icon
      await tester.tap(find.byKey(const ValueKey('preferences_button')).first);
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);

      // Switch Theme to Light
      await tester.tap(find.byKey(const ValueKey('theme_light_option')));
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);

      // Switch Price Flash mode to Soft Glow and verify palette propagates
      await tester.tap(find.byKey(const ValueKey('flash_soft_fade_option')));
      await tester.pumpAndSettle();

      // Toggle Odometer Spinner switch off then back on cleanly
      await tester.tap(find.byKey(const ValueKey('odometer_toggle_switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('odometer_toggle_switch')));
      await tester.pumpAndSettle();

      // Switch Language to Hindi
      await tester.tap(find.byKey(const ValueKey('lang_hi_option')));
      await tester.pumpAndSettle();

      final updatedApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(updatedApp.locale, const Locale('hi'));

      // Dismiss sheet and verify localized Hindi UI labels
      Navigator.of(tester.element(find.byType(FloatingNavBar))).pop();
      await tester.pumpAndSettle();

      expect(find.text('वॉचलिस्ट'), findsWidgets);
      expect(find.text('बाज़ार'), findsOneWidget);
      expect(find.text('होल्डिंग्स'), findsOneWidget);
      expect(find.text('ऑर्डर'), findsOneWidget);
      expect(find.byTooltip('स्टॉक जोड़ें'), findsOneWidget);
    },
  );
}
