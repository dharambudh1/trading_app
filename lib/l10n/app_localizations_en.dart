// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => '021 Trade';

  @override
  String get tabWatchlist => 'Watchlist';

  @override
  String get tabMarkets => 'Markets';

  @override
  String get tabHoldings => 'Holdings';

  @override
  String get tabOrders => 'Orders';

  @override
  String get preferencesTitle => 'Appearance & Language';

  @override
  String get preferencesTooltip => 'Preferences';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get tickFlashLabel => 'Price Flash';

  @override
  String get tickFlashTrailing => 'Digits';

  @override
  String get tickFlashSoftFade => 'Glow';

  @override
  String get tickFlashOff => 'Off';

  @override
  String get tickFlashPreviewLabel => 'Preview';

  @override
  String get odometerLabel => 'Odometer Spinner';

  @override
  String get odometerSubtitle => 'Roll digits smoothly on price change';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get watchlistTitle => 'Watchlist';

  @override
  String get addStocks => 'Add Stocks';

  @override
  String get newWatchlist => 'New';

  @override
  String get editItemsTooltip => 'Edit items';

  @override
  String get doneEditingTooltip => 'Done editing';

  @override
  String get watchlistActionsTooltip => 'Watchlist actions';

  @override
  String get renameWatchlist => 'Rename watchlist';

  @override
  String get deleteWatchlist => 'Delete watchlist';

  @override
  String get noWatchlistsTitle => 'No Watchlists Yet';

  @override
  String get noWatchlistsSubtitle =>
      'Create a watchlist to organize stocks and monitor live prices.';

  @override
  String get createWatchlistCta => 'Create Watchlist';

  @override
  String emptyWatchlistTitle(String name) {
    return '\"$name\" is Empty';
  }

  @override
  String get emptyWatchlistSubtitle =>
      'Pick from the 10 NSE stocks to track live ticks, reorder rows, and trade with a tap.';

  @override
  String get watchlistReorderHint =>
      'Drag handle to reorder · Swipe left to remove';

  @override
  String get removeAction => 'Remove';

  @override
  String removeStockTooltip(String symbol) {
    return 'Remove $symbol';
  }

  @override
  String get createWatchlistDialogTitle => 'Create Watchlist';

  @override
  String get renameWatchlistDialogTitle => 'Rename Watchlist';

  @override
  String get watchlistNameLabel => 'Watchlist name';

  @override
  String get watchlistNameHint => 'e.g. Momentum Picks';

  @override
  String get createButton => 'Create';

  @override
  String get saveButton => 'Save';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String get deleteWatchlistDialogTitle => 'Delete Watchlist?';

  @override
  String deleteWatchlistDialogBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stocks',
      one: '1 stock',
    );
    return 'Remove \"$name\" ($_temp0)? This cannot be undone.';
  }

  @override
  String get watchlistErrEmpty => 'Watchlist name cannot be empty.';

  @override
  String watchlistErrTooLong(int max) {
    return 'Name must be at most $max characters.';
  }

  @override
  String watchlistErrDuplicate(String name) {
    return 'A watchlist named \"$name\" already exists.';
  }

  @override
  String get stockPickerTitle => 'Add Stocks to Watchlist';

  @override
  String get doneButton => 'Done';

  @override
  String get searchStocksHint => 'Search symbol, company, or sector...';

  @override
  String get noMatchingStocks => 'No matching stocks';

  @override
  String get actionFailedGeneric => 'Something went wrong. Please try again.';

  @override
  String get exchangeNse => 'NSE';

  @override
  String get sectorEnergyRetail => 'Energy & Retail';

  @override
  String get sectorItServices => 'IT Services';

  @override
  String get sectorBanking => 'Banking';

  @override
  String get sectorFmcg => 'FMCG';

  @override
  String get sectorInfrastructure => 'Infrastructure';

  @override
  String get sectorTelecom => 'Telecom';

  @override
  String get marketsTitle => 'Live Markets';

  @override
  String get switchToListTooltip => 'Switch to list view';

  @override
  String get switchToGridTooltip => 'Switch to grid view';

  @override
  String get feedPaused => 'PAUSED';

  @override
  String feedLiveStatus(int actual, int target) {
    return 'LIVE · $actual/s (target $target/s)';
  }

  @override
  String get customRateTooltip => 'Custom rate';

  @override
  String get hideCustomSliderTooltip => 'Hide custom slider';

  @override
  String get pauseFeedTooltip => 'Pause feed';

  @override
  String get resumeFeedTooltip => 'Resume feed';

  @override
  String get feedRateLabel => 'Rate:';

  @override
  String ticksPerSecondShort(int rate) {
    return '$rate/s';
  }

  @override
  String get presetCalm => 'Calm';

  @override
  String get presetNormal => 'Normal';

  @override
  String get presetFast => 'Fast';

  @override
  String get presetStress => 'Stress';

  @override
  String get presetExtreme => 'Extreme';

  @override
  String get marketsHeaderSymbol => 'SYMBOL · NSE';

  @override
  String get marketsHeaderPrice => 'LTP · DAY CHANGE';

  @override
  String get marketOrderTicketTitle => 'Market Order Ticket';

  @override
  String get selectStockTitle => 'Select Stock';

  @override
  String get availableMarginLabel => 'AVAILABLE MARGIN';

  @override
  String get sharesHeldLabel => 'SHARES HELD';

  @override
  String get zeroShares => '0 shares';

  @override
  String sharesAtAvg(int count, String avg) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '1 share',
    );
    return '$_temp0 @ $avg';
  }

  @override
  String get sideBuy => 'BUY';

  @override
  String get sideSell => 'SELL';

  @override
  String get quantityMarketOrderLabel => 'Quantity (Market Order)';

  @override
  String get quantityInputHint => 'Enter shares (e.g. 5)';

  @override
  String get sharesSuffix => 'SHARES';

  @override
  String maxQtyChip(int max) {
    return 'MAX ($max)';
  }

  @override
  String get clearButton => 'Clear';

  @override
  String get executionTypeLabel => 'Execution Type';

  @override
  String get executionTypeMarket => 'Market (Instant LTP)';

  @override
  String get liveMarketPriceLabel => 'Live Market Price';

  @override
  String get projectedOrderValueLabel => 'Projected Order Value';

  @override
  String get projectedProceedsLabel => 'Projected Proceeds';

  @override
  String get marginUtilizationLabel => 'Margin Usage';

  @override
  String submitOrderWithSummary(
    String side,
    int qty,
    String symbol,
    String value,
  ) {
    return '$side $qty $symbol · $value';
  }

  @override
  String submitOrderPlain(String side, String symbol) {
    return '$side $symbol';
  }

  @override
  String get orderErrEmpty => 'Enter quantity to place an order.';

  @override
  String get orderErrFractional => 'Fractional quantities are not allowed.';

  @override
  String get orderErrInvalidNumber => 'Enter a valid whole number quantity.';

  @override
  String get orderErrNonPositive => 'Quantity must be a positive whole number.';

  @override
  String get orderErrMaxQty => 'Maximum order quantity is 10,00,000 shares.';

  @override
  String get orderErrOverflow => 'Order value exceeds supported range.';

  @override
  String orderErrInsufficientBalance(String needed, String available) {
    return 'Insufficient balance. Needed $needed, available $available.';
  }

  @override
  String orderErrNoHoldingToSell(String symbol) {
    return 'You do not hold any $symbol shares to sell.';
  }

  @override
  String orderErrInsufficientHoldings(int held, int entered) {
    String _temp0 = intl.Intl.pluralLogic(
      held,
      locale: localeName,
      other: '$held shares',
      one: '1 share',
    );
    return 'Insufficient holdings. Held $_temp0, entered $entered.';
  }

  @override
  String orderErrUnknownSymbol(String symbol) {
    return 'Unknown stock symbol \"$symbol\".';
  }

  @override
  String get orderErrAlreadySubmitting =>
      'Order submission already in progress.';

  @override
  String get orderErrInvalidGeneric => 'Invalid order parameters.';

  @override
  String get orderExecutedTitle => 'Order Executed';

  @override
  String orderConfirmedTitle(String side) {
    return '$side Order Confirmed';
  }

  @override
  String orderConfirmedSubtitle(int count, String symbol, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '1 share',
    );
    return '$_temp0 of $symbol @ $price';
  }

  @override
  String get receiptOrderId => 'Order ID';

  @override
  String get receiptSide => 'Side';

  @override
  String get receiptStock => 'Stock';

  @override
  String get receiptQuantity => 'Quantity';

  @override
  String get receiptExecutionLtp => 'Execution LTP';

  @override
  String get receiptAmountDebited => 'Amount Debited';

  @override
  String get receiptProceedsCredited => 'Proceeds Credited';

  @override
  String get receiptWalletAfter => 'Wallet Balance After';

  @override
  String get receiptPositionAfter => 'Position After';

  @override
  String get receiptPositionClosed => '0 shares (Closed)';

  @override
  String get receiptExecutedAt => 'Executed At';

  @override
  String shareCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '1 share',
    );
    return '$_temp0';
  }

  @override
  String get holdingsTitle => 'Holdings';

  @override
  String get tradeAction => 'Trade';

  @override
  String get noHoldingsTitle => 'No Holdings Yet';

  @override
  String get noHoldingsSubtitle =>
      'Place a market Buy order from Watchlist, Markets, or Trade to track live portfolio P&L.';

  @override
  String get buyStockCta => 'Buy a Stock';

  @override
  String totalPnlHeld(int count) {
    return 'TOTAL P&L ($count HELD)';
  }

  @override
  String get investedLabel => 'Invested';

  @override
  String get currentValueLabel => 'Current Value';

  @override
  String get sortByLabel => 'SORT BY';

  @override
  String get sortPnl => 'P&L';

  @override
  String get sortValue => 'Value';

  @override
  String get sortSymbol => 'Symbol';

  @override
  String qtyPill(int qty) {
    return '$qty Qty';
  }

  @override
  String get avgLabel => 'Avg';

  @override
  String get ltpLabel => 'LTP';

  @override
  String get valueLabel => 'Value';

  @override
  String get ordersTitle => 'Orders & Wallet';

  @override
  String get newOrderAction => 'New Order';

  @override
  String get availableWalletBalanceLabel => 'AVAILABLE WALLET BALANCE';

  @override
  String get resetButton => 'Reset';

  @override
  String executedOrdersHeader(int count) {
    return 'EXECUTED ORDERS ($count)';
  }

  @override
  String get noOrdersTitle => 'No Orders Placed Yet';

  @override
  String get noOrdersSubtitle =>
      'Market orders executed from Watchlist, Markets, or Holdings are recorded here and saved across restarts.';

  @override
  String get placeFirstOrderCta => 'Place First Order';

  @override
  String get resetAccountDialogTitle => 'Reset Demo Account?';

  @override
  String resetAccountDialogBody(String balance) {
    return 'This restores wallet balance to $balance and clears holdings and order history.';
  }

  @override
  String orderHistoryMeta(String price, String time) {
    return '@ $price · $time';
  }

  @override
  String get orderStatusExecuted => 'EXECUTED';

  @override
  String orderHistoryTitle(String symbol, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '1 share',
    );
    return '$symbol · $_temp0';
  }
}
