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
  String get tabSettings => 'Settings';

  @override
  String get preferencesTitle => 'Settings';

  @override
  String get preferencesTooltip => 'Settings';

  @override
  String get brandWordmark => '021 TRADE';

  @override
  String get brandPhilosophyTagline => 'Out of your way. On your side.';

  @override
  String get brandPhilosophySubtitle => 'Clarity over noise · Clean execution';

  @override
  String get executionEngineNote => '021 Execution Engine';

  @override
  String get accountSectionLabel => 'ACCOUNT';

  @override
  String get demoAccountTitle => '021 Trade Account';

  @override
  String get demoAccountSubtitle => 'Out of your way · Saved on device';

  @override
  String get holdingsCountLabel => 'Stocks You Own';

  @override
  String holdingsCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stocks',
      one: '1 stock',
      zero: 'No stocks',
    );
    return '$_temp0';
  }

  @override
  String get ordersCountLabel => 'Orders Placed';

  @override
  String ordersCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
      zero: '0 orders',
    );
    return '$_temp0';
  }

  @override
  String get marketUniverseLabel => 'Markets Engine';

  @override
  String get marketUniverseValue => '10 Stocks';

  @override
  String get appPreferencesLabel => 'PREFERENCES';

  @override
  String get appInfoLabel => 'ABOUT';

  @override
  String get storageStatusLabel => 'Saved Data';

  @override
  String get storageStatusValue => 'Stored on device';

  @override
  String get navigationPlatformLabel => 'Controls';

  @override
  String get navigationPlatformValue => 'Swipe back & smooth scroll';

  @override
  String get closeButtonTooltip => 'Close';

  @override
  String get tapToChangeStockHint => 'Switch stock';

  @override
  String accountResetSuccess(String balance) {
    return 'Account reset back to $balance.';
  }

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get tickFlashLabel => 'Price Highlight';

  @override
  String get tickFlashTrailing => 'Digits';

  @override
  String get tickFlashSoftFade => 'Glow';

  @override
  String get tickFlashOff => 'Off';

  @override
  String get tickFlashPreviewLabel => 'Live sample';

  @override
  String get odometerLabel => 'Rolling Numbers';

  @override
  String get odometerSubtitle => 'Roll digits smoothly when price moves';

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
  String get editItemsTooltip => 'Remove stocks';

  @override
  String get doneEditingTooltip => 'Done';

  @override
  String get watchlistActionsTooltip => 'List options';

  @override
  String get renameWatchlist => 'Rename list';

  @override
  String get deleteWatchlist => 'Delete list';

  @override
  String get noWatchlistsTitle => 'No Watchlists';

  @override
  String get noWatchlistsSubtitle =>
      'Create a list to save and watch your favourite stocks.';

  @override
  String get createWatchlistCta => 'Create List';

  @override
  String emptyWatchlistTitle(String name) {
    return '\"$name\" is Empty';
  }

  @override
  String get emptyWatchlistSubtitle =>
      'Add stocks to watch live prices, drag to sort, and tap any stock to trade.';

  @override
  String get watchlistReorderHint =>
      'Drag handle to sort · Swipe left to remove';

  @override
  String get removeAction => 'Remove';

  @override
  String removeStockTooltip(String symbol) {
    return 'Remove $symbol';
  }

  @override
  String get createWatchlistDialogTitle => 'New Watchlist';

  @override
  String get renameWatchlistDialogTitle => 'Rename Watchlist';

  @override
  String get watchlistNameLabel => 'List name';

  @override
  String get watchlistNameHint => 'e.g. Top Picks';

  @override
  String get createButton => 'Create';

  @override
  String get saveButton => 'Save';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String get deleteWatchlistDialogTitle => 'Delete List?';

  @override
  String deleteWatchlistDialogBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stocks',
      one: '1 stock',
    );
    return 'Remove \"$name\" ($_temp0)? You cannot undo this.';
  }

  @override
  String get watchlistErrEmpty => 'Please type a list name.';

  @override
  String watchlistErrTooLong(int max) {
    return 'Keep name under $max characters.';
  }

  @override
  String watchlistErrDuplicate(String name) {
    return 'You already have a list named \"$name\".';
  }

  @override
  String get stockPickerTitle => 'Add Stocks';

  @override
  String get doneButton => 'Done';

  @override
  String get searchStocksHint => 'Search stock name or sector...';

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
  String get marketsTitle => 'Markets';

  @override
  String get switchToListTooltip => 'List view';

  @override
  String get switchToGridTooltip => 'Grid view';

  @override
  String get feedPaused => 'Paused';

  @override
  String feedLiveStatus(int actual) {
    return 'Live · $actual/s';
  }

  @override
  String get customRateTooltip => 'Custom speed';

  @override
  String get hideCustomSliderTooltip => 'Hide slider';

  @override
  String get pauseFeedTooltip => 'Pause updates';

  @override
  String get resumeFeedTooltip => 'Start updates';

  @override
  String get feedRateLabel => 'Speed:';

  @override
  String ticksPerSecondShort(int rate) {
    return '$rate/s';
  }

  @override
  String get presetCalm => 'Slow';

  @override
  String get presetNormal => 'Normal';

  @override
  String get presetFast => 'Fast';

  @override
  String get presetStress => 'Stress';

  @override
  String get presetExtreme => 'Max';

  @override
  String get marketsHeaderSymbol => 'STOCK · NSE';

  @override
  String get marketsHeaderPrice => 'PRICE · CHANGE';

  @override
  String get marketOrderTicketTitle => 'Buy / Sell';

  @override
  String get selectStockTitle => 'Pick a Stock';

  @override
  String get availableMarginLabel => 'WALLET BALANCE';

  @override
  String get sharesHeldLabel => 'YOU OWN';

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
  String get quantityMarketOrderLabel => 'How many shares?';

  @override
  String get quantityInputHint => 'Type shares (e.g. 5)';

  @override
  String get sharesSuffix => 'SHARES';

  @override
  String maxQtyChip(int max) {
    return 'MAX ($max)';
  }

  @override
  String get clearButton => 'Clear';

  @override
  String get executionTypeLabel => 'Price Type';

  @override
  String get executionTypeMarket => 'Live Market Price';

  @override
  String get liveMarketPriceLabel => 'Current Price';

  @override
  String get projectedOrderValueLabel => 'Total Cost';

  @override
  String get projectedProceedsLabel => 'Total You Get';

  @override
  String get marginUtilizationLabel => 'Balance Used';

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
  String get orderErrEmpty => 'Please enter how many shares you want.';

  @override
  String get orderErrFractional => 'Please enter a whole number (no decimals).';

  @override
  String get orderErrInvalidNumber => 'Please enter a valid whole number.';

  @override
  String get orderErrNonPositive => 'Please enter 1 or more shares.';

  @override
  String get orderErrMaxQty => 'Max 10,00,000 shares per order.';

  @override
  String get orderErrOverflow => 'Order amount is too large.';

  @override
  String orderErrInsufficientBalance(String needed, String available) {
    return 'Not enough balance. Need $needed, you have $available.';
  }

  @override
  String orderErrNoHoldingToSell(String symbol) {
    return 'You do not own any $symbol shares to sell.';
  }

  @override
  String orderErrInsufficientHoldings(int held, int entered) {
    String _temp0 = intl.Intl.pluralLogic(
      held,
      locale: localeName,
      other: '$held shares',
      one: '1 share',
    );
    return 'Not enough shares. You own $_temp0, entered $entered.';
  }

  @override
  String orderErrUnknownSymbol(String symbol) {
    return 'Stock \"$symbol\" not found.';
  }

  @override
  String get orderErrAlreadySubmitting =>
      'Please wait, your order is going through.';

  @override
  String get orderErrInvalidGeneric => 'Please check your order details.';

  @override
  String get orderExecutedTitle => 'Order Done';

  @override
  String orderConfirmedTitle(String side) {
    return '$side Order Done';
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
  String get receiptSide => 'Action';

  @override
  String get receiptStock => 'Stock';

  @override
  String get receiptQuantity => 'Shares';

  @override
  String get receiptExecutionLtp => 'Price';

  @override
  String get receiptAmountDebited => 'Paid from Wallet';

  @override
  String get receiptProceedsCredited => 'Added to Wallet';

  @override
  String get receiptWalletAfter => 'Balance Left';

  @override
  String get receiptPositionAfter => 'Now You Own';

  @override
  String get receiptPositionClosed => '0 shares (All sold)';

  @override
  String get receiptExecutedAt => 'Time';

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
      'Buy a stock from Watchlist or Markets to see your profit and loss here.';

  @override
  String get buyStockCta => 'Buy a Stock';

  @override
  String totalPnlHeld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'TOTAL P&L ($count STOCKS)',
      one: 'TOTAL P&L (1 STOCK)',
    );
    return '$_temp0';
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
  String get sortSymbol => 'Name';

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
  String get ordersTitle => 'Orders';

  @override
  String get newOrderAction => 'New Order';

  @override
  String get availableWalletBalanceLabel => 'WALLET BALANCE';

  @override
  String get resetButton => 'Reset';

  @override
  String executedOrdersHeader(int count) {
    return 'PAST ORDERS ($count)';
  }

  @override
  String get noOrdersTitle => 'No Orders Yet';

  @override
  String get noOrdersSubtitle =>
      'Your completed Buy and Sell orders will appear here.';

  @override
  String get placeFirstOrderCta => 'Buy First Stock';

  @override
  String get resetAccountDialogTitle => 'Reset Account?';

  @override
  String resetAccountDialogBody(String balance) {
    return 'Reset wallet back to $balance and clear your holdings and past orders?';
  }

  @override
  String orderHistoryMeta(String price, String time) {
    return '@ $price · $time';
  }

  @override
  String get orderStatusExecuted => 'DONE';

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
