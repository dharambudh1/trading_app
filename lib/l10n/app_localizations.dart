import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'021 Trade'**
  String get appTitle;

  /// No description provided for @tabWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get tabWatchlist;

  /// No description provided for @tabMarkets.
  ///
  /// In en, this message translates to:
  /// **'Markets'**
  String get tabMarkets;

  /// No description provided for @tabHoldings.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get tabHoldings;

  /// No description provided for @tabOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get tabOrders;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @preferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get preferencesTitle;

  /// No description provided for @preferencesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get preferencesTooltip;

  /// No description provided for @brandWordmark.
  ///
  /// In en, this message translates to:
  /// **'021 TRADE'**
  String get brandWordmark;

  /// No description provided for @brandPhilosophyTagline.
  ///
  /// In en, this message translates to:
  /// **'Out of your way. On your side.'**
  String get brandPhilosophyTagline;

  /// No description provided for @brandPhilosophySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clarity over noise · Clean execution'**
  String get brandPhilosophySubtitle;

  /// No description provided for @executionEngineNote.
  ///
  /// In en, this message translates to:
  /// **'021 Execution Engine'**
  String get executionEngineNote;

  /// No description provided for @accountSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get accountSectionLabel;

  /// No description provided for @demoAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'021 Trade Account'**
  String get demoAccountTitle;

  /// No description provided for @demoAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Out of your way · Saved on device'**
  String get demoAccountSubtitle;

  /// No description provided for @holdingsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Stocks You Own'**
  String get holdingsCountLabel;

  /// No description provided for @holdingsCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No stocks} =1{1 stock} other{{count} stocks}}'**
  String holdingsCountValue(int count);

  /// No description provided for @ordersCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Orders Placed'**
  String get ordersCountLabel;

  /// No description provided for @ordersCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 orders} =1{1 order} other{{count} orders}}'**
  String ordersCountValue(int count);

  /// No description provided for @marketUniverseLabel.
  ///
  /// In en, this message translates to:
  /// **'Markets Engine'**
  String get marketUniverseLabel;

  /// No description provided for @marketUniverseValue.
  ///
  /// In en, this message translates to:
  /// **'10 Stocks'**
  String get marketUniverseValue;

  /// No description provided for @appPreferencesLabel.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get appPreferencesLabel;

  /// No description provided for @appInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get appInfoLabel;

  /// No description provided for @storageStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved Data'**
  String get storageStatusLabel;

  /// No description provided for @storageStatusValue.
  ///
  /// In en, this message translates to:
  /// **'Stored on device'**
  String get storageStatusValue;

  /// No description provided for @navigationPlatformLabel.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get navigationPlatformLabel;

  /// No description provided for @navigationPlatformValue.
  ///
  /// In en, this message translates to:
  /// **'Swipe back & smooth scroll'**
  String get navigationPlatformValue;

  /// No description provided for @closeButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButtonTooltip;

  /// No description provided for @tapToChangeStockHint.
  ///
  /// In en, this message translates to:
  /// **'Switch stock'**
  String get tapToChangeStockHint;

  /// No description provided for @accountResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account reset back to {balance}.'**
  String accountResetSuccess(String balance);

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeSystem;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @tickFlashLabel.
  ///
  /// In en, this message translates to:
  /// **'Price Highlight'**
  String get tickFlashLabel;

  /// No description provided for @tickFlashTrailing.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get tickFlashTrailing;

  /// No description provided for @tickFlashSoftFade.
  ///
  /// In en, this message translates to:
  /// **'Glow'**
  String get tickFlashSoftFade;

  /// No description provided for @tickFlashOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get tickFlashOff;

  /// No description provided for @tickFlashPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Live sample'**
  String get tickFlashPreviewLabel;

  /// No description provided for @odometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Rolling Numbers'**
  String get odometerLabel;

  /// No description provided for @odometerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Roll digits smoothly when price moves'**
  String get odometerSubtitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// No description provided for @watchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get watchlistTitle;

  /// No description provided for @addStocks.
  ///
  /// In en, this message translates to:
  /// **'Add Stocks'**
  String get addStocks;

  /// No description provided for @newWatchlist.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newWatchlist;

  /// No description provided for @editItemsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove stocks'**
  String get editItemsTooltip;

  /// No description provided for @doneEditingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneEditingTooltip;

  /// No description provided for @watchlistActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'List options'**
  String get watchlistActionsTooltip;

  /// No description provided for @renameWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Rename list'**
  String get renameWatchlist;

  /// No description provided for @deleteWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get deleteWatchlist;

  /// No description provided for @noWatchlistsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Watchlists'**
  String get noWatchlistsTitle;

  /// No description provided for @noWatchlistsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a list to save and watch your favourite stocks.'**
  String get noWatchlistsSubtitle;

  /// No description provided for @createWatchlistCta.
  ///
  /// In en, this message translates to:
  /// **'Create List'**
  String get createWatchlistCta;

  /// No description provided for @emptyWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is Empty'**
  String emptyWatchlistTitle(String name);

  /// No description provided for @emptyWatchlistSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add stocks to watch live prices, drag to sort, and tap any stock to trade.'**
  String get emptyWatchlistSubtitle;

  /// No description provided for @watchlistReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag handle to sort · Swipe left to remove'**
  String get watchlistReorderHint;

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @removeStockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove {symbol}'**
  String removeStockTooltip(String symbol);

  /// No description provided for @createWatchlistDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'New Watchlist'**
  String get createWatchlistDialogTitle;

  /// No description provided for @renameWatchlistDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename Watchlist'**
  String get renameWatchlistDialogTitle;

  /// No description provided for @watchlistNameLabel.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get watchlistNameLabel;

  /// No description provided for @watchlistNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Top Picks'**
  String get watchlistNameHint;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createButton;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @deleteWatchlistDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete List?'**
  String get deleteWatchlistDialogTitle;

  /// No description provided for @deleteWatchlistDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" ({count, plural, =1{1 stock} other{{count} stocks}})? You cannot undo this.'**
  String deleteWatchlistDialogBody(String name, int count);

  /// No description provided for @watchlistErrEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please type a list name.'**
  String get watchlistErrEmpty;

  /// No description provided for @watchlistErrTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep name under {max} characters.'**
  String watchlistErrTooLong(int max);

  /// No description provided for @watchlistErrDuplicate.
  ///
  /// In en, this message translates to:
  /// **'You already have a list named \"{name}\".'**
  String watchlistErrDuplicate(String name);

  /// No description provided for @stockPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Stocks'**
  String get stockPickerTitle;

  /// No description provided for @doneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// No description provided for @searchStocksHint.
  ///
  /// In en, this message translates to:
  /// **'Search stock name or sector...'**
  String get searchStocksHint;

  /// No description provided for @noMatchingStocks.
  ///
  /// In en, this message translates to:
  /// **'No matching stocks'**
  String get noMatchingStocks;

  /// No description provided for @actionFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get actionFailedGeneric;

  /// No description provided for @exchangeNse.
  ///
  /// In en, this message translates to:
  /// **'NSE'**
  String get exchangeNse;

  /// No description provided for @sectorEnergyRetail.
  ///
  /// In en, this message translates to:
  /// **'Energy & Retail'**
  String get sectorEnergyRetail;

  /// No description provided for @sectorItServices.
  ///
  /// In en, this message translates to:
  /// **'IT Services'**
  String get sectorItServices;

  /// No description provided for @sectorBanking.
  ///
  /// In en, this message translates to:
  /// **'Banking'**
  String get sectorBanking;

  /// No description provided for @sectorFmcg.
  ///
  /// In en, this message translates to:
  /// **'FMCG'**
  String get sectorFmcg;

  /// No description provided for @sectorInfrastructure.
  ///
  /// In en, this message translates to:
  /// **'Infrastructure'**
  String get sectorInfrastructure;

  /// No description provided for @sectorTelecom.
  ///
  /// In en, this message translates to:
  /// **'Telecom'**
  String get sectorTelecom;

  /// No description provided for @marketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Markets'**
  String get marketsTitle;

  /// No description provided for @switchToListTooltip.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get switchToListTooltip;

  /// No description provided for @switchToGridTooltip.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get switchToGridTooltip;

  /// No description provided for @feedPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get feedPaused;

  /// No description provided for @feedLiveStatus.
  ///
  /// In en, this message translates to:
  /// **'Live · {actual}/s'**
  String feedLiveStatus(int actual);

  /// No description provided for @customRateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Custom speed'**
  String get customRateTooltip;

  /// No description provided for @hideCustomSliderTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide slider'**
  String get hideCustomSliderTooltip;

  /// No description provided for @pauseFeedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pause updates'**
  String get pauseFeedTooltip;

  /// No description provided for @resumeFeedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Start updates'**
  String get resumeFeedTooltip;

  /// No description provided for @feedRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Speed:'**
  String get feedRateLabel;

  /// No description provided for @ticksPerSecondShort.
  ///
  /// In en, this message translates to:
  /// **'{rate}/s'**
  String ticksPerSecondShort(int rate);

  /// No description provided for @presetCalm.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get presetCalm;

  /// No description provided for @presetNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get presetNormal;

  /// No description provided for @presetFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get presetFast;

  /// No description provided for @presetStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get presetStress;

  /// No description provided for @presetExtreme.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get presetExtreme;

  /// No description provided for @marketsHeaderSymbol.
  ///
  /// In en, this message translates to:
  /// **'STOCK · NSE'**
  String get marketsHeaderSymbol;

  /// No description provided for @marketsHeaderPrice.
  ///
  /// In en, this message translates to:
  /// **'PRICE · CHANGE'**
  String get marketsHeaderPrice;

  /// No description provided for @marketOrderTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy / Sell'**
  String get marketOrderTicketTitle;

  /// No description provided for @selectStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a Stock'**
  String get selectStockTitle;

  /// No description provided for @availableMarginLabel.
  ///
  /// In en, this message translates to:
  /// **'WALLET BALANCE'**
  String get availableMarginLabel;

  /// No description provided for @sharesHeldLabel.
  ///
  /// In en, this message translates to:
  /// **'YOU OWN'**
  String get sharesHeldLabel;

  /// No description provided for @zeroShares.
  ///
  /// In en, this message translates to:
  /// **'0 shares'**
  String get zeroShares;

  /// No description provided for @sharesAtAvg.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share} other{{count} shares}} @ {avg}'**
  String sharesAtAvg(int count, String avg);

  /// No description provided for @sideBuy.
  ///
  /// In en, this message translates to:
  /// **'BUY'**
  String get sideBuy;

  /// No description provided for @sideSell.
  ///
  /// In en, this message translates to:
  /// **'SELL'**
  String get sideSell;

  /// No description provided for @quantityMarketOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'How many shares?'**
  String get quantityMarketOrderLabel;

  /// No description provided for @quantityInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type shares (e.g. 5)'**
  String get quantityInputHint;

  /// No description provided for @sharesSuffix.
  ///
  /// In en, this message translates to:
  /// **'SHARES'**
  String get sharesSuffix;

  /// No description provided for @maxQtyChip.
  ///
  /// In en, this message translates to:
  /// **'MAX ({max})'**
  String maxQtyChip(int max);

  /// No description provided for @clearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearButton;

  /// No description provided for @executionTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Price Type'**
  String get executionTypeLabel;

  /// No description provided for @executionTypeMarket.
  ///
  /// In en, this message translates to:
  /// **'Live Market Price'**
  String get executionTypeMarket;

  /// No description provided for @liveMarketPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Price'**
  String get liveMarketPriceLabel;

  /// No description provided for @projectedOrderValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get projectedOrderValueLabel;

  /// No description provided for @projectedProceedsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total You Get'**
  String get projectedProceedsLabel;

  /// No description provided for @marginUtilizationLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance Used'**
  String get marginUtilizationLabel;

  /// No description provided for @submitOrderWithSummary.
  ///
  /// In en, this message translates to:
  /// **'{side} {qty} {symbol} · {value}'**
  String submitOrderWithSummary(
    String side,
    int qty,
    String symbol,
    String value,
  );

  /// No description provided for @submitOrderPlain.
  ///
  /// In en, this message translates to:
  /// **'{side} {symbol}'**
  String submitOrderPlain(String side, String symbol);

  /// No description provided for @orderErrEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter how many shares you want.'**
  String get orderErrEmpty;

  /// No description provided for @orderErrFractional.
  ///
  /// In en, this message translates to:
  /// **'Please enter a whole number (no decimals).'**
  String get orderErrFractional;

  /// No description provided for @orderErrInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid whole number.'**
  String get orderErrInvalidNumber;

  /// No description provided for @orderErrNonPositive.
  ///
  /// In en, this message translates to:
  /// **'Please enter 1 or more shares.'**
  String get orderErrNonPositive;

  /// No description provided for @orderErrMaxQty.
  ///
  /// In en, this message translates to:
  /// **'Max 10,00,000 shares per order.'**
  String get orderErrMaxQty;

  /// No description provided for @orderErrOverflow.
  ///
  /// In en, this message translates to:
  /// **'Order amount is too large.'**
  String get orderErrOverflow;

  /// No description provided for @orderErrInsufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Not enough balance. Need {needed}, you have {available}.'**
  String orderErrInsufficientBalance(String needed, String available);

  /// No description provided for @orderErrNoHoldingToSell.
  ///
  /// In en, this message translates to:
  /// **'You do not own any {symbol} shares to sell.'**
  String orderErrNoHoldingToSell(String symbol);

  /// No description provided for @orderErrInsufficientHoldings.
  ///
  /// In en, this message translates to:
  /// **'Not enough shares. You own {held, plural, =1{1 share} other{{held} shares}}, entered {entered}.'**
  String orderErrInsufficientHoldings(int held, int entered);

  /// No description provided for @orderErrUnknownSymbol.
  ///
  /// In en, this message translates to:
  /// **'Stock \"{symbol}\" not found.'**
  String orderErrUnknownSymbol(String symbol);

  /// No description provided for @orderErrAlreadySubmitting.
  ///
  /// In en, this message translates to:
  /// **'Please wait, your order is going through.'**
  String get orderErrAlreadySubmitting;

  /// No description provided for @orderErrInvalidGeneric.
  ///
  /// In en, this message translates to:
  /// **'Please check your order details.'**
  String get orderErrInvalidGeneric;

  /// No description provided for @orderExecutedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Done'**
  String get orderExecutedTitle;

  /// No description provided for @orderConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'{side} Order Done'**
  String orderConfirmedTitle(String side);

  /// No description provided for @orderConfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share} other{{count} shares}} of {symbol} @ {price}'**
  String orderConfirmedSubtitle(int count, String symbol, String price);

  /// No description provided for @receiptOrderId.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get receiptOrderId;

  /// No description provided for @receiptSide.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get receiptSide;

  /// No description provided for @receiptStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get receiptStock;

  /// No description provided for @receiptQuantity.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get receiptQuantity;

  /// No description provided for @receiptExecutionLtp.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get receiptExecutionLtp;

  /// No description provided for @receiptAmountDebited.
  ///
  /// In en, this message translates to:
  /// **'Paid from Wallet'**
  String get receiptAmountDebited;

  /// No description provided for @receiptProceedsCredited.
  ///
  /// In en, this message translates to:
  /// **'Added to Wallet'**
  String get receiptProceedsCredited;

  /// No description provided for @receiptWalletAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance Left'**
  String get receiptWalletAfter;

  /// No description provided for @receiptPositionAfter.
  ///
  /// In en, this message translates to:
  /// **'Now You Own'**
  String get receiptPositionAfter;

  /// No description provided for @receiptPositionClosed.
  ///
  /// In en, this message translates to:
  /// **'0 shares (All sold)'**
  String get receiptPositionClosed;

  /// No description provided for @receiptExecutedAt.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get receiptExecutedAt;

  /// No description provided for @shareCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share} other{{count} shares}}'**
  String shareCountLabel(int count);

  /// No description provided for @holdingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get holdingsTitle;

  /// No description provided for @tradeAction.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get tradeAction;

  /// No description provided for @noHoldingsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Holdings Yet'**
  String get noHoldingsTitle;

  /// No description provided for @noHoldingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy a stock from Watchlist or Markets to see your profit and loss here.'**
  String get noHoldingsSubtitle;

  /// No description provided for @buyStockCta.
  ///
  /// In en, this message translates to:
  /// **'Buy a Stock'**
  String get buyStockCta;

  /// No description provided for @totalPnlHeld.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{TOTAL P&L (1 STOCK)} other{TOTAL P&L ({count} STOCKS)}}'**
  String totalPnlHeld(int count);

  /// No description provided for @investedLabel.
  ///
  /// In en, this message translates to:
  /// **'Invested'**
  String get investedLabel;

  /// No description provided for @currentValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Value'**
  String get currentValueLabel;

  /// No description provided for @sortByLabel.
  ///
  /// In en, this message translates to:
  /// **'SORT BY'**
  String get sortByLabel;

  /// No description provided for @sortPnl.
  ///
  /// In en, this message translates to:
  /// **'P&L'**
  String get sortPnl;

  /// No description provided for @sortValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get sortValue;

  /// No description provided for @sortSymbol.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortSymbol;

  /// No description provided for @qtyPill.
  ///
  /// In en, this message translates to:
  /// **'{qty} Qty'**
  String qtyPill(int qty);

  /// No description provided for @avgLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get avgLabel;

  /// No description provided for @ltpLabel.
  ///
  /// In en, this message translates to:
  /// **'LTP'**
  String get ltpLabel;

  /// No description provided for @valueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get valueLabel;

  /// No description provided for @ordersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTitle;

  /// No description provided for @newOrderAction.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get newOrderAction;

  /// No description provided for @availableWalletBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'WALLET BALANCE'**
  String get availableWalletBalanceLabel;

  /// No description provided for @resetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetButton;

  /// No description provided for @executedOrdersHeader.
  ///
  /// In en, this message translates to:
  /// **'PAST ORDERS ({count})'**
  String executedOrdersHeader(int count);

  /// No description provided for @noOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'No Orders Yet'**
  String get noOrdersTitle;

  /// No description provided for @noOrdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your completed Buy and Sell orders will appear here.'**
  String get noOrdersSubtitle;

  /// No description provided for @placeFirstOrderCta.
  ///
  /// In en, this message translates to:
  /// **'Buy First Stock'**
  String get placeFirstOrderCta;

  /// No description provided for @resetAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Account?'**
  String get resetAccountDialogTitle;

  /// No description provided for @resetAccountDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Reset wallet back to {balance} and clear your holdings and past orders?'**
  String resetAccountDialogBody(String balance);

  /// No description provided for @orderHistoryMeta.
  ///
  /// In en, this message translates to:
  /// **'@ {price} · {time}'**
  String orderHistoryMeta(String price, String time);

  /// No description provided for @orderStatusExecuted.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get orderStatusExecuted;

  /// No description provided for @orderHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'{symbol} · {count, plural, =1{1 share} other{{count} shares}}'**
  String orderHistoryTitle(String symbol, int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
