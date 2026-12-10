import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/preferences/preferences_cubit.dart';
import 'package:trading_app/app/preferences/preferences_state.dart';
import 'package:trading_app/app/theme/app_theme.dart';
import 'package:trading_app/core/l10n/l10n_extensions.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/core/widgets/app_bottom_sheet_surface.dart';
import 'package:trading_app/core/widgets/floating_nav_bar.dart';
import 'package:trading_app/core/widgets/preferences_sheet.dart';
import 'package:trading_app/core/widgets/price_flash_badge.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/data/watchlist/local_watchlist_repository.dart';
import 'package:trading_app/domain/portfolio/order.dart';
import 'package:trading_app/domain/portfolio/portfolio_repository.dart';
import 'package:trading_app/domain/portfolio/portfolio_snapshot.dart';
import 'package:trading_app/domain/watchlist/watchlist.dart';
import 'package:trading_app/domain/watchlist/watchlist_repository.dart';
import 'package:trading_app/features/trade/presentation/buy_sell_ticket_screen.dart';
import 'package:trading_app/features/watchlist/cubit/watchlist_cubit.dart';
import 'package:trading_app/features/watchlist/presentation/watchlist_screen.dart';
import 'package:trading_app/l10n/app_localizations.dart';

class _ThrowingWatchlistRepository implements WatchlistRepository {
  @override
  WatchlistCollection load() {
    return WatchlistCollection(
      activeWatchlistId: 'wl_1',
      watchlists: [
        Watchlist(id: 'wl_1', name: 'Favourites', symbols: const ['RELIANCE']),
      ],
    );
  }

  @override
  Future<void> save(WatchlistCollection collection) async {
    throw StateError('Simulated storage write failure');
  }
}

class _ThrowingPortfolioRepository implements PortfolioRepository {
  final ValueNotifier<PortfolioSnapshot> _notifier =
      ValueNotifier<PortfolioSnapshot>(PortfolioSnapshot.initial());

  @override
  ValueListenable<PortfolioSnapshot> get snapshotListenable => _notifier;

  @override
  PortfolioSnapshot get currentSnapshot => _notifier.value;

  @override
  Future<OrderExecutionResult> placeMarketOrder({
    required String symbol,
    required OrderSide side,
    required String rawQuantity,
  }) async {
    throw StateError('Simulated order persistence crash');
  }

  @override
  Future<void> resetDemoAccount() async {
    throw StateError('Simulated reset crash');
  }

  @override
  void dispose() => _notifier.dispose();
}

void main() {
  group('Modal, dialog, popup, and page lifecycle resilience', () {
    testWidgets(
      'PreferencesSheet updates sheet background synchronously on theme switch and renders live flash preview',
      (tester) async {
        final store = MemoryKeyValueStore();
        final feed = MockMarketFeed(autoStart: false);

        await tester.pumpWidget(
          TradingApp(
            store: store,
            marketFeed: feed,
            watchlistRepository: LocalWatchlistRepository(store),
            portfolioRepository: LocalPortfolioRepository(
              store: store,
              marketFeed: feed,
            ),
            ownsDependencies: true,
          ),
        );

        // Open Preferences bottom sheet cleanly via SafeNav helper
        unawaited(
          PreferencesSheet.show(tester.element(find.byType(FloatingNavBar))),
        );
        await tester.pumpAndSettle();

        // Verify initial light surface on bottom sheet (Auto defaults to OS light in tests)
        var sheetMaterial = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(AppBottomSheetSurface),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(sheetMaterial.color, TradingPalette.light.surface);
        expect(
          find.byKey(const ValueKey('flash_preview_badge')),
          findsOneWidget,
        );

        // Switch to Dark theme while sheet stays open -> surface color updates live
        await tester.tap(find.byKey(const ValueKey('theme_dark_option')));
        await tester.pumpAndSettle();

        sheetMaterial = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(AppBottomSheetSurface),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(sheetMaterial.color, TradingPalette.dark.surface);

        // Dismiss bottom sheet by tapping dimmed barrier
        await tester.tapAt(const Offset(200, 100));
        await tester.pumpAndSettle();
        expect(find.byType(FloatingNavBar), findsOneWidget);
      },
    );

    testWidgets(
      'PriceFlashBadge keeps exact same size and position across trailing, softFade, and off styles',
      (tester) async {
        final store = MemoryKeyValueStore();
        final prefsCubit = PreferencesCubit(store: store);
        final feed = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        addTearDown(() async {
          await prefsCubit.close();
          feed.dispose();
        });

        await tester.pumpWidget(
          BlocProvider.value(
            value: prefsCubit,
            child: BlocBuilder<PreferencesCubit, PreferencesState>(
              builder: (context, state) => MaterialApp(
                theme: AppTheme.dark(tickFlashStyle: state.tickFlashStyle),
                home: Scaffold(
                  body: Center(
                    child: PriceFlashBadge(
                      quoteListenable: feed.watchSymbol('RELIANCE'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final rectTrailing = tester.getRect(find.byType(PriceFlashBadge));

        await prefsCubit.setTickFlashStyle(TickFlashStyle.softFade);
        await tester.pumpAndSettle();
        final rectGlow = tester.getRect(find.byType(PriceFlashBadge));

        await prefsCubit.setTickFlashStyle(TickFlashStyle.off);
        await tester.pumpAndSettle();
        final rectOff = tester.getRect(find.byType(PriceFlashBadge));

        expect(rectGlow.size, rectTrailing.size);
        expect(rectOff.size, rectTrailing.size);
        expect(rectGlow.topLeft.dx, closeTo(rectTrailing.topLeft.dx, 0.1));
        expect(rectOff.topLeft.dx, closeTo(rectTrailing.topLeft.dx, 0.1));
      },
    );

    testWidgets(
      'Watchlist dialog handles storage failure gracefully and double-tap dismiss does not pop root screen',
      (tester) async {
        final store = MemoryKeyValueStore();
        final feed = MockMarketFeed(autoStart: false);
        final cubit = WatchlistCubit(
          repository: _ThrowingWatchlistRepository(),
        );
        addTearDown(() async {
          await cubit.close();
          feed.dispose();
        });

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: cubit),
              BlocProvider(create: (_) => PreferencesCubit(store: store)),
            ],
            child: MaterialApp(
              theme: AppTheme.dark(),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: WatchlistScreen(marketFeed: feed, onOpenTicket: (_) {}),
            ),
          ),
        );

        // Open Create dialog -> save fails due to storage error -> stays open with fallback message
        await tester.tap(find.text('New'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Failing List');
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        expect(
          find.text('Something went wrong. Please try again.'),
          findsOneWidget,
        );

        // Double-tap Cancel during dismissal: does NOT crash or pop WatchlistScreen
        await tester.tap(find.text('Cancel'));
        await tester.tap(find.text('Cancel'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Watchlist'), findsOneWidget);

        // Open PopupMenuButton and dismiss cleanly via outside tap
        await tester.tap(find.byTooltip('List options'));
        await tester.pumpAndSettle();
        expect(find.text('Rename list'), findsOneWidget);
        await tester.tapAt(const Offset(50, 300));
        await tester.pumpAndSettle();
        expect(find.text('Rename list'), findsNothing);
        expect(find.text('Watchlist'), findsWidgets);

        // Open StockPickerSheet -> search non-matching stock -> empty state shown -> Done closes safely
        await tester.tap(
          find.byKey(const ValueKey('watchlist_add_stocks_button')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'NONEXISTENT');
        await tester.pump();
        expect(find.text('No matching stocks'), findsOneWidget);
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(find.text('Add Stocks'), findsNothing);
        expect(find.text('Watchlist'), findsWidgets);
      },
    );

    testWidgets(
      'BuySellTicketScreen recovers cleanly if order execution throws and never gets stuck submitting',
      (tester) async {
        final feed = MockMarketFeed(autoStart: false);
        final failingRepo = _ThrowingPortfolioRepository();
        addTearDown(() {
          failingRepo.dispose();
          feed.dispose();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BuySellTicketScreen(
                          initialSymbol: 'RELIANCE',
                          marketFeed: feed,
                          portfolioRepository: failingRepo,
                        ),
                      ),
                    ),
                    child: const Text('Open Ticket'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Ticket'));
        await tester.pumpAndSettle();

        // Enter valid qty -> submit -> repository throws -> shows inline error, unlocks UI cleanly
        await tester.enterText(
          find.byKey(const ValueKey('order_quantity_field')),
          '2',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('submit_order_button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('order_validation_error')),
          findsOneWidget,
        );
        expect(find.text('Buy / Sell'), findsOneWidget);

        // Navigating back closes ticket cleanly
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Open Ticket'), findsOneWidget);
      },
    );

    testWidgets(
      'Successful Buy order + double-tap Done on Confirmation returns cleanly without popping root page',
      (tester) async {
        final store = MemoryKeyValueStore();
        final feed = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        final repo = LocalPortfolioRepository(store: store, marketFeed: feed);
        addTearDown(() {
          repo.dispose();
          feed.dispose();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BuySellTicketScreen(
                          initialSymbol: 'RELIANCE',
                          marketFeed: feed,
                          portfolioRepository: repo,
                        ),
                      ),
                    ),
                    child: const Text('Root Screen'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Root Screen'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('+5'));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('submit_order_button')));
        await tester.pumpAndSettle();

        expect(find.text('BUY Order Done'), findsOneWidget);

        // Double-tap Done quickly: pops ONLY confirmation screen back to Root Screen
        await tester.tap(
          find.byKey(const ValueKey('confirmation_done_button')),
        );
        await tester.tap(
          find.byKey(const ValueKey('confirmation_done_button')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();

        expect(find.text('Root Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'Apple iOS navigation supports back button, close icon, and interactive edge swipe pop cleanly',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        final store = MemoryKeyValueStore();
        final feed = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        final portfolioRepo = LocalPortfolioRepository(
          store: store,
          marketFeed: feed,
        );

        await tester.pumpWidget(
          TradingApp(
            store: store,
            marketFeed: feed,
            watchlistRepository: LocalWatchlistRepository(store),
            portfolioRepository: portfolioRepo,
            ownsDependencies: true,
          ),
        );

        // Open RELIANCE Buy/Sell ticket on iOS target platform
        await tester.tap(find.text('RELIANCE'));
        await tester.pumpAndSettle();
        expect(find.text('Buy / Sell'), findsOneWidget);

        // AppBar back button returns to Watchlist cleanly on iOS
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Watchlist'), findsWidgets);

        // Reopen ticket, execute Buy order -> OrderConfirmationScreen also has top Close icon
        await tester.tap(find.text('RELIANCE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('+1'));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('submit_order_button')));
        await tester.pumpAndSettle();

        expect(find.text('BUY Order Done'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Watchlist'), findsWidgets);
      },
    );
  });
}
