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

      // Watchlist, Markets, Holdings, Orders no longer show top-bar Settings button
      expect(find.byKey(const ValueKey('preferences_button')), findsNothing);

      // Navigate via FloatingNavBar to the 5th (last) Settings tab
      final navBar = tester.widget<FloatingNavBar>(find.byType(FloatingNavBar));
      expect(navBar.items.length, 5);
      expect(navBar.items.last.label, 'Settings');

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsWidgets);
      expect(find.text('021 TRADE'), findsOneWidget);
      expect(find.text('Out of your way. On your side.'), findsOneWidget);
      expect(find.text('021 Trade Account'), findsOneWidget);

      // Scroll cleanly into Preferences section inside SettingsScreen
      final settingsScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('theme_light_option')),
        200,
        scrollable: settingsScrollable.last,
      );
      await tester.pumpAndSettle();

      // Switch Theme to Light
      await tester.tap(find.byKey(const ValueKey('theme_light_option')));
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);

      // Switch Price Flash mode to Glow cleanly
      await tester.ensureVisible(
        find.byKey(const ValueKey('flash_soft_fade_option')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('flash_soft_fade_option')));
      await tester.pumpAndSettle();

      // Toggle Odometer Spinner switch off then back on cleanly
      await tester.ensureVisible(
        find.byKey(const ValueKey('odometer_toggle_switch')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('odometer_toggle_switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('odometer_toggle_switch')));
      await tester.pumpAndSettle();

      // Scroll down to Language option and switch to Hindi cleanly
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('lang_hi_option')),
        250,
        scrollable: settingsScrollable.last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lang_hi_option')));
      await tester.pumpAndSettle();

      final updatedApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(updatedApp.locale, const Locale('hi'));

      // Verify all 5 FloatingNavBar tabs updated to Hindi and navigate back to Watchlist
      expect(find.text('वॉचलिस्ट'), findsOneWidget);
      expect(find.text('बाज़ार'), findsOneWidget);
      expect(find.text('होल्डिंग्स'), findsOneWidget);
      expect(find.text('ऑर्डर'), findsOneWidget);
      expect(find.text('सेटिंग्स'), findsWidgets);

      await tester.tap(find.text('वॉचलिस्ट'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('स्टॉक जोड़ें'), findsOneWidget);
    },
  );
}
