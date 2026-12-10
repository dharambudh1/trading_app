import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/preferences/preferences_cubit.dart';
import 'package:trading_app/app/theme/app_theme.dart';
import 'package:trading_app/core/l10n/l10n_extensions.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/data/watchlist/local_watchlist_repository.dart';
import 'package:trading_app/features/trade/presentation/buy_sell_ticket_screen.dart';
import 'package:trading_app/features/watchlist/cubit/watchlist_cubit.dart';
import 'package:trading_app/features/watchlist/presentation/watchlist_screen.dart';
import 'package:trading_app/l10n/app_localizations.dart';

void main() {
  group('WatchlistScreen widget scenarios', () {
    late MemoryKeyValueStore store;
    late MockMarketFeed feed;
    late LocalWatchlistRepository watchlistRepo;
    late LocalPortfolioRepository portfolioRepo;

    setUp(() {
      store = MemoryKeyValueStore();
      feed = MockMarketFeed(autoStart: false, applyInitialSpread: false);
      watchlistRepo = LocalWatchlistRepository(store);
      portfolioRepo = LocalPortfolioRepository(store: store, marketFeed: feed);
    });

    tearDown(() {
      portfolioRepo.dispose();
      feed.dispose();
    });

    Widget buildApp(WatchlistCubit cubit) {
      return MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider(create: (_) => PreferencesCubit(store: store)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => WatchlistScreen(
              marketFeed: feed,
              onOpenTicket: (symbol) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BuySellTicketScreen(
                      initialSymbol: symbol,
                      marketFeed: feed,
                      portfolioRepository: portfolioRepo,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    testWidgets(
      'shows identical live prices across two watchlists & empty state on new list',
      (tester) async {
        final cubit = WatchlistCubit(repository: watchlistRepo);
        addTearDown(cubit.close);

        await tester.pumpWidget(buildApp(cubit));

        feed.debugEmitTick('HDFCBANK', Money.parse('1810.50'));
        await tester.pump();
        expect(find.text('₹1,810.50'), findsOneWidget);

        // Switch to Banking watchlist which also contains HDFCBANK
        await tester.tap(find.text('Banking'));
        await tester.pumpAndSettle();
        expect(find.text('₹1,810.50'), findsOneWidget);

        // Create empty watchlist
        await cubit.createWatchlist('Empty Test');
        await tester.pump();
        expect(find.text('"Empty Test" is Empty'), findsOneWidget);
      },
    );

    testWidgets(
      'reordering preserves live price binding and removal unsubscribes listener',
      (tester) async {
        final cubit = WatchlistCubit(repository: watchlistRepo);
        addTearDown(cubit.close);

        await tester.pumpWidget(buildApp(cubit));
        final favId = cubit.state.activeWatchlist!.id;

        // Initially RELIANCE is index 0, TCS is index 1, both listened to
        expect(feed.activeListenerCount('RELIANCE'), 1);
        expect(feed.activeListenerCount('TCS'), 1);

        // Reorder RELIANCE below TCS (index 0 -> index 1)
        await cubit.reorderStock(favId, 0, 1);
        await tester.pump();

        // Emit distinct prices after reorder and confirm each row reflects its own stock
        feed.debugEmitTick('RELIANCE', Money.parse('1333.25'));
        feed.debugEmitTick('TCS', Money.parse('4222.75'));
        await tester.pump();

        final tcsY = tester.getTopLeft(find.text('TCS')).dy;
        final relY = tester.getTopLeft(find.text('RELIANCE')).dy;
        final tcsPriceY = tester.getTopLeft(find.text('₹4,222.75')).dy;
        final relPriceY = tester.getTopLeft(find.text('₹1,333.25')).dy;

        expect(tcsY, lessThan(relY));
        expect((tcsPriceY - tcsY).abs(), lessThan(40));
        expect((relPriceY - relY).abs(), lessThan(40));

        // Remove TCS -> widget disposes and stops listening to TCS ticks
        await cubit.removeStock(favId, 'TCS');
        await tester.pump();
        expect(find.text('TCS'), findsNothing);
        expect(feed.activeListenerCount('TCS'), 0);

        // Tap RELIANCE row -> opens Buy/Sell ticket pre-filled with RELIANCE
        await tester.tap(find.text('RELIANCE'));
        await tester.pumpAndSettle();
        expect(find.text('Buy / Sell'), findsOneWidget);
        expect(find.text('BUY RELIANCE'), findsOneWidget);
      },
    );

    testWidgets('adds stock via picker sheet and removes via edit mode button', (
      tester,
    ) async {
      final cubit = WatchlistCubit(repository: watchlistRepo);
      addTearDown(cubit.close);

      await tester.pumpWidget(buildApp(cubit));

      // Open stock picker sheet via AppBar + button, filter for SBIN, and add it to Favourites
      await tester.tap(
        find.byKey(const ValueKey('watchlist_add_stocks_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Add Stocks'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'SBIN');
      await tester.pump();
      await tester.tap(
        find.descendant(of: find.byType(ListTile), matching: find.text('SBIN')),
      );
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(cubit.state.activeWatchlist!.symbols.contains('SBIN'), isTrue);

      // Toggle Edit mode via List options menu and tap remove icon for RELIANCE
      await tester.tap(find.byTooltip('List options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove stocks'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove RELIANCE'));
      await tester.pump();

      expect(
        cubit.state.activeWatchlist!.symbols.contains('RELIANCE'),
        isFalse,
      );
      expect(feed.activeListenerCount('RELIANCE'), 0);
    });

    testWidgets(
      'create, rename, and delete watchlist dialogs validate and dismiss cleanly',
      (tester) async {
        final cubit = WatchlistCubit(repository: watchlistRepo);
        addTearDown(cubit.close);

        await tester.pumpWidget(buildApp(cubit));

        // Open New Watchlist dialog
        await tester.tap(find.text('New'));
        await tester.pumpAndSettle();
        expect(find.text('New Watchlist'), findsOneWidget);

        // Empty submission shows inline error
        await tester.tap(find.text('Create'));
        await tester.pump();
        expect(find.text('Please type a list name.'), findsOneWidget);

        // Enter valid name and submit
        await tester.enterText(find.byType(TextField), 'Momentum');
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        expect(find.text('"Momentum" is Empty'), findsOneWidget);

        // Rename via popup menu
        await tester.tap(find.byTooltip('List options'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rename list'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Alpha Picks');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.text('"Alpha Picks" is Empty'), findsOneWidget);

        // Delete via popup menu
        await tester.tap(find.byTooltip('List options'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete list'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expect(cubit.state.watchlists.length, 2);
        expect(cubit.state.activeWatchlist!.name, 'Banking');
      },
    );
  });
}
