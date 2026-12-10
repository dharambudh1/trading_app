import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/theme/app_theme.dart';
import 'package:trading_app/core/l10n/l10n_extensions.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/features/trade/presentation/buy_sell_ticket_screen.dart';
import 'package:trading_app/features/trade/presentation/order_confirmation_screen.dart';
import 'package:trading_app/l10n/app_localizations.dart';

void main() {
  group('BuySellTicketScreen validation & live execution', () {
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
      'updates projected value live, blocks invalid inputs, and confirms valid Buy',
      (tester) async {
        feed.debugEmitTick('RELIANCE', Money.parse('1000.00'));

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BuySellTicketScreen(
              initialSymbol: 'RELIANCE',
              marketFeed: feed,
              portfolioRepository: repo,
            ),
          ),
        );

        final qtyField = find.byKey(const ValueKey('order_quantity_field'));
        final submitButton = find.byKey(const ValueKey('submit_order_button'));

        // Enter valid quantity 2 -> projected ₹2,000.00
        await tester.enterText(qtyField, '2');
        await tester.pump();
        expect(find.text('₹2,000.00'), findsOneWidget);

        // Live tick moves RELIANCE to ₹1,250.00 while form stays open -> projected ₹2,500.00
        feed.debugEmitTick('RELIANCE', Money.parse('1250.00'));
        await tester.pump();
        expect(find.text('₹2,500.00'), findsOneWidget);

        // Fractional quantity blocked inline
        await tester.enterText(qtyField, '2.5');
        await tester.pump();
        expect(
          find.text('Please enter a whole number (no decimals).'),
          findsOneWidget,
        );
        await tester.tap(submitButton);
        await tester.pump();
        expect(find.byType(OrderConfirmationScreen), findsNothing);

        // Negative quantity blocked inline
        await tester.enterText(qtyField, '-3');
        await tester.pump();
        expect(find.text('Please enter 1 or more shares.'), findsOneWidget);

        // Zero quantity blocked inline
        await tester.enterText(qtyField, '0');
        await tester.pump();
        expect(find.text('Please enter 1 or more shares.'), findsOneWidget);

        // Exceeding wallet balance (100 * 1250 = 1,25,000 > 1,00,000) blocked inline
        await tester.enterText(qtyField, '100');
        await tester.pump();
        expect(find.textContaining('Not enough balance'), findsOneWidget);

        // Sell without holding blocked inline
        await tester.tap(find.byKey(const ValueKey('side_sell_button')));
        await tester.enterText(qtyField, '1');
        await tester.pump();
        expect(
          find.text('You do not own any RELIANCE shares to sell.'),
          findsOneWidget,
        );

        // Valid Buy of 4 shares @ ₹1,250.00 -> executes & navigates to confirmation
        await tester.tap(find.byKey(const ValueKey('side_buy_button')));
        await tester.enterText(qtyField, '4');
        await tester.pump();

        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(find.byType(OrderConfirmationScreen), findsOneWidget);
        expect(find.text('BUY Order Done'), findsOneWidget);
        expect(find.text('₹5,000.00'), findsOneWidget);
        expect(repo.currentSnapshot.walletBalance, Money.parse('95000.00'));
        expect(repo.currentSnapshot.heldQuantityFor('RELIANCE'), 4);
      },
    );
  });
}
