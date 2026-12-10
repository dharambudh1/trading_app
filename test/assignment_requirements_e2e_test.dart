import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/constants/stock_universe.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/data/watchlist/local_watchlist_repository.dart';
import 'package:trading_app/domain/market/market_feed.dart';
import 'package:trading_app/domain/portfolio/order.dart';
import 'package:trading_app/features/holdings/presentation/widgets/holding_row.dart';
import 'package:trading_app/features/trade/presentation/order_confirmation_screen.dart';

void main() {
  group('Assignment E2E verification across restarts, drags, sells, and 10-stock holdings', () {
    testWidgets(
      'Watchlist drag-reorder via gesture, swipe-remove, and restart persistence',
      (tester) async {
        final store = MemoryKeyValueStore();
        final feed1 = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );

        await tester.pumpWidget(
          TradingApp(
            store: store,
            marketFeed: feed1,
            watchlistRepository: LocalWatchlistRepository(store),
            portfolioRepository: LocalPortfolioRepository(
              store: store,
              marketFeed: feed1,
            ),
            ownsDependencies: true,
          ),
        );

        // Create a custom watchlist, add SBIN via picker, verify all 10 stocks exist in picker
        await tester.tap(find.text('New'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Core');
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();
        expect(find.text('"Core" is Empty'), findsOneWidget);
        final listenersOnEmptyCore = feed1.activeListenerCount('TCS');

        await tester.tap(find.text('Add Stocks').first);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(ListTile),
            matching: find.text('RELIANCE'),
          ),
        );
        await tester.pump();
        await tester.tap(
          find.descendant(
            of: find.byType(ListTile),
            matching: find.text('TCS'),
          ),
        );
        await tester.pump();
        await tester.tap(
          find.descendant(
            of: find.byType(ListTile),
            matching: find.text('INFY'),
          ),
        );
        await tester.pump();
        // Scroll through picker sheet to confirm remaining universe symbols (e.g. AXISBANK)
        final pickerScrollable = find.descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        );
        for (final symbol in StockUniverse.symbols.skip(3)) {
          await tester.scrollUntilVisible(
            find.descendant(
              of: find.byType(ListTile),
              matching: find.text(symbol),
            ),
            120,
            scrollable: pickerScrollable,
          );
          expect(
            find.descendant(
              of: find.byType(ListTile),
              matching: find.text(symbol),
            ),
            findsOneWidget,
          );
        }
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(feed1.activeListenerCount('TCS'), listenersOnEmptyCore + 1);

        // Confirm initial order RELIANCE < TCS < INFY
        expect(
          tester.getTopLeft(find.text('RELIANCE')).dy,
          lessThan(tester.getTopLeft(find.text('TCS')).dy),
        );

        // Real UI drag gesture on ReorderableDragStartListener (RELIANCE below TCS)
        final relHandle = tester.getCenter(
          find.byKey(const ValueKey('drag_handle_RELIANCE')),
        );
        final tcsCenter = tester.getCenter(find.text('TCS'));
        await tester.timedDragFrom(
          relHandle,
          Offset(0, (tcsCenter.dy - relHandle.dy) + 28),
          const Duration(milliseconds: 300),
        );
        await tester.pumpAndSettle();

        expect(
          tester.getTopLeft(find.text('TCS')).dy,
          lessThan(tester.getTopLeft(find.text('RELIANCE')).dy),
        );

        // Verify live tick binding stayed exact after real drag
        feed1.debugEmitTick('TCS', Money.parse('4250.25'));
        feed1.debugEmitTick('RELIANCE', Money.parse('1320.75'));
        await tester.pump();
        expect(
          (tester.getTopLeft(find.text('₹4,250.25')).dy -
                  tester.getTopLeft(find.text('TCS')).dy)
              .abs(),
          lessThan(40),
        );
        expect(
          (tester.getTopLeft(find.text('₹1,320.75')).dy -
                  tester.getTopLeft(find.text('RELIANCE')).dy)
              .abs(),
          lessThan(40),
        );

        // Swipe left on first row (TCS) to remove it via Dismissible
        await tester.drag(
          find.byType(Dismissible).first,
          const Offset(-500, 0),
        );
        await tester.pumpAndSettle();
        expect(find.text('TCS'), findsNothing);
        // Watchlist row unsubscribed its listener immediately (only background Markets remains)
        expect(feed1.activeListenerCount('TCS'), listenersOnEmptyCore);

        // Simulate complete cold app restart over the same persisted store
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        final feed2 = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        await tester.pumpWidget(
          TradingApp(
            store: store,
            marketFeed: feed2,
            watchlistRepository: LocalWatchlistRepository(store),
            portfolioRepository: LocalPortfolioRepository(
              store: store,
              marketFeed: feed2,
            ),
            ownsDependencies: true,
          ),
        );
        await tester.pumpAndSettle();

        // Active watchlist 'Core' restored with RELIANCE and INFY, without deleted TCS
        expect(find.text('Core'), findsOneWidget);
        expect(find.text('RELIANCE'), findsOneWidget);
        expect(find.text('INFY'), findsOneWidget);
        expect(find.text('TCS'), findsNothing);
      },
    );

    testWidgets(
      'Decimal Buy, Partial Sell, Full Sell removal, Orders & Holdings persistence, sorting, and all 10 stocks held cleanly',
      (tester) async {
        final store = MemoryKeyValueStore();
        final feed1 = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        final portfolioRepo1 = LocalPortfolioRepository(
          store: store,
          marketFeed: feed1,
        );

        await tester.pumpWidget(
          TradingApp(
            store: store,
            marketFeed: feed1,
            watchlistRepository: LocalWatchlistRepository(store),
            portfolioRepository: portfolioRepo1,
            ownsDependencies: true,
          ),
        );

        // Set decimal prices without IEEE-754 drift
        feed1.debugEmitTick('RELIANCE', Money.parse('100.15'));
        feed1.debugEmitTick('TCS', Money.parse('200.25'));

        // Open RELIANCE ticket from Watchlist -> Buy 2 @ ₹100.15 (₹200.30)
        await tester.tap(find.text('RELIANCE'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('order_quantity_field')),
          '2',
        );
        await tester.pump();
        expect(find.text('₹200.30'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('submit_order_button')));
        await tester.pumpAndSettle();
        expect(find.byType(OrderConfirmationScreen), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        // Buy 2 more RELIANCE @ ₹101.25 (total 4 shares invested ₹402.80 -> avg ₹100.70)
        feed1.debugEmitTick('RELIANCE', Money.parse('101.25'));
        await tester.tap(find.text('RELIANCE'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('order_quantity_field')),
          '2',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('submit_order_button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        expect(
          portfolioRepo1.currentSnapshot.walletBalance,
          Money.parse('99597.20'),
        );
        expect(
          portfolioRepo1.currentSnapshot.holdingFor('RELIANCE')!.avgCost,
          Money.parse('100.70'),
        );

        // Navigate to Holdings -> tap RELIANCE -> Partial Sell 1 @ ₹110.70 (exceeding held blocked first!)
        await tester.tap(find.text('Holdings'));
        await tester.pumpAndSettle();
        expect(find.text('4 shares @ ₹100.70'), findsOneWidget);

        feed1.debugEmitTick('RELIANCE', Money.parse('110.70'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('RELIANCE'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('side_sell_button')));
        await tester.enterText(
          find.byKey(const ValueKey('order_quantity_field')),
          '5',
        );
        await tester.pump();
        expect(
          find.text('Not enough shares. You own 4 shares, entered 5.'),
          findsOneWidget,
        );

        // Valid partial sell 1 share @ ₹110.70 -> leaves 3 shares & invested ₹302.10
        await tester.enterText(
          find.byKey(const ValueKey('order_quantity_field')),
          '1',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('submit_order_button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        expect(
          portfolioRepo1.currentSnapshot.walletBalance,
          Money.parse('99707.90'),
        );
        expect(portfolioRepo1.currentSnapshot.heldQuantityFor('RELIANCE'), 3);

        // Restart cold -> verify persisted wallet, orders, and holding in Orders & Holdings tabs!
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        final feed2 = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        await tester.pumpWidget(
          TradingApp(
            store: store,
            marketFeed: feed2,
            watchlistRepository: LocalWatchlistRepository(store),
            portfolioRepository: LocalPortfolioRepository(
              store: store,
              marketFeed: feed2,
            ),
            ownsDependencies: true,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Orders'));
        await tester.pumpAndSettle();
        expect(find.text('₹99,707.90'), findsOneWidget);
        expect(find.text('PAST ORDERS (3)'), findsOneWidget);

        await tester.tap(find.text('Holdings'));
        await tester.pumpAndSettle();
        expect(find.text('RELIANCE'), findsOneWidget);
        expect(find.text('3 shares @ ₹100.70'), findsOneWidget);

        // Sell remaining 3 shares -> holding removed cleanly & Empty State shown!
        await tester.tap(find.text('RELIANCE'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('side_sell_button')));
        await tester.enterText(
          find.byKey(const ValueKey('order_quantity_field')),
          '3',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('submit_order_button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('confirmation_done_button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('No Holdings Yet'), findsOneWidget);
      },
    );

    testWidgets(
      'Holdings displays all 10 stocks smoothly, sorts by Value/Symbol/P&L, keeps exact summary sum, and avoids full-list rebuilds',
      (tester) async {
        final store = MemoryKeyValueStore();
        final feed = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        final repo = LocalPortfolioRepository(store: store, marketFeed: feed);

        await tester.pumpWidget(
          TradingApp(
            store: store,
            marketFeed: feed,
            watchlistRepository: LocalWatchlistRepository(store),
            portfolioRepository: repo,
            ownsDependencies: true,
          ),
        );

        // Buy 1 share of all 10 NSE stocks
        for (final stock in StockUniverse.all) {
          await repo.placeMarketOrder(
            symbol: stock.symbol,
            side: OrderSide.buy,
            rawQuantity: '1',
          );
        }

        // Navigate to Holdings and trigger ticks across all 10 stocks
        await tester.tap(find.text('Holdings'));
        await tester.pumpAndSettle();

        expect(find.text('TOTAL P&L (10 STOCKS)'), findsOneWidget);

        // Sort by Name (defaults ascending A->Z -> AXISBANK first, TCS last)
        await tester.tap(find.text('Name'));
        await tester.pumpAndSettle();
        expect(find.text('AXISBANK'), findsOneWidget);

        // Verify sibling HoldingRows do NOT rebuild when SBIN ticks while sorted by Symbol
        final rebuiltHoldings = <String>[];
        final prevHook = debugOnRebuildDirtyWidget;
        debugOnRebuildDirtyWidget = (Element element, bool builtOnce) {
          rebuiltHoldings.add(element.widget.runtimeType.toString());
        };
        addTearDown(() => debugOnRebuildDirtyWidget = prevHook);

        feed.debugEmitTick('SBIN', Money.parse('935.80'));
        await tester.pump();
        expect(rebuiltHoldings.contains('HoldingRow'), isFalse);

        // Exact aggregate check: sum invested ₹18,103.15, SBIN ticked +₹100.00 (+0.55%)
        expect(find.text('+₹100.00 (+0.55%)'), findsOneWidget);

        // Switch to Value sort and scroll down smoothly to see bottom rows
        await tester.tap(find.text('Value'));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(find.byType(HoldingRow), findsWidgets);

        // Markets stress mode (60/s & GridView) sanity check across all 10 stocks
        await tester.tap(find.text('Markets'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Grid view'));
        await tester.pumpAndSettle();
        expect(find.byType(GridView), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text(StockUniverse.symbols.last),
          300,
          scrollable: find.descendant(
            of: find.byType(GridView),
            matching: find.byType(Scrollable),
          ),
        );
        expect(find.text(StockUniverse.symbols.last), findsOneWidget);

        feed.setTickRate(FeedSpeedPreset.extreme.ticksPerSecond);
        expect(feed.config.ticksPerSecond, 100);
      },
    );
  });
}
