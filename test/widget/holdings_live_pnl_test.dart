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
import 'package:trading_app/domain/portfolio/order.dart';
import 'package:trading_app/features/holdings/cubit/holdings_cubit.dart';
import 'package:trading_app/features/holdings/presentation/holdings_screen.dart';
import 'package:trading_app/features/trade/presentation/buy_sell_ticket_screen.dart';
import 'package:trading_app/l10n/app_localizations.dart';

void main() {
  group('HoldingsScreen live P&L, summary, and dynamic sorting', () {
    late MemoryKeyValueStore store;
    late MockMarketFeed feed;
    late LocalPortfolioRepository repo;

    setUp(() {
      store = MemoryKeyValueStore();
      feed = MockMarketFeed(autoStart: false, applyInitialSpread: false);
      repo = LocalPortfolioRepository(store: store, marketFeed: feed);
    });

    tearDown(() {
      repo.dispose();
      feed.dispose();
    });

    testWidgets(
      'updates P&L, reorders on crossing, matches summary, and opens ticket on tap',
      (tester) async {
        final cubit = HoldingsCubit(
          portfolioRepository: repo,
          marketFeed: feed,
        );
        addTearDown(cubit.close);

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
              home: Builder(
                builder: (context) => HoldingsScreen(
                  marketFeed: feed,
                  onOpenTicket: (symbol) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BuySellTicketScreen(
                          initialSymbol: symbol,
                          marketFeed: feed,
                          portfolioRepository: repo,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        // Initially empty
        expect(find.text('No Holdings Yet'), findsOneWidget);

        // Buy 2 RELIANCE @ 1000 and 2 INFY @ 1000
        feed.debugEmitTick('RELIANCE', Money.parse('1000.00'));
        feed.debugEmitTick('INFY', Money.parse('1000.00'));
        await repo.placeMarketOrder(
          symbol: 'RELIANCE',
          side: OrderSide.buy,
          rawQuantity: '2',
        );
        await repo.placeMarketOrder(
          symbol: 'INFY',
          side: OrderSide.buy,
          rawQuantity: '2',
        );

        // RELIANCE +100, INFY -50 -> Total P&L = +50
        feed.debugEmitTick('RELIANCE', Money.parse('1050.00'));
        feed.debugEmitTick('INFY', Money.parse('975.00'));
        await tester.pump();
        await tester.pump();

        expect(find.text('+₹50.00 (+1.25%)'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('RELIANCE')).dy,
          lessThan(tester.getTopLeft(find.text('INFY')).dy),
        );

        // INFY crosses from loss (-50) to gain (+200) -> Total P&L = +300 & INFY moves above RELIANCE
        feed.debugEmitTick('INFY', Money.parse('1100.00'));
        await tester.pump();
        await tester.pump();

        expect(find.text('+₹300.00 (+7.50%)'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('INFY')).dy,
          lessThan(tester.getTopLeft(find.text('RELIANCE')).dy),
        );

        // Tapping INFY row opens Buy/Sell ticket pre-filled with INFY
        await tester.tap(find.text('INFY'));
        await tester.pumpAndSettle();
        expect(find.text('Buy / Sell'), findsOneWidget);
        expect(find.text('BUY INFY'), findsOneWidget);
      },
    );
  });
}
