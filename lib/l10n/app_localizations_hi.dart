// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => '021 ट्रेड';

  @override
  String get tabWatchlist => 'वॉचलिस्ट';

  @override
  String get tabMarkets => 'बाज़ार';

  @override
  String get tabHoldings => 'होल्डिंग्स';

  @override
  String get tabOrders => 'ऑर्डर';

  @override
  String get tabSettings => 'सेटिंग्स';

  @override
  String get preferencesTitle => 'सेटिंग्स';

  @override
  String get preferencesTooltip => 'सेटिंग्स';

  @override
  String get brandWordmark => '021 ट्रेड';

  @override
  String get brandPhilosophyTagline => 'बिना शोर के। हमेशा आपके साथ।';

  @override
  String get brandPhilosophySubtitle => 'सरल, स्पष्ट और तेज़ ट्रेडिंग अनुभव';

  @override
  String get executionEngineNote => '021 निष्पादन इंजन';

  @override
  String get accountSectionLabel => 'खाता';

  @override
  String get demoAccountTitle => '021 ट्रेड खाता';

  @override
  String get demoAccountSubtitle => 'डेमो बैलेंस · डिवाइस पर सुरक्षित';

  @override
  String get holdingsCountLabel => 'आपके शेयर';

  @override
  String holdingsCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्टॉक्स',
      one: '1 स्टॉक',
      zero: 'कोई शेयर नहीं',
    );
    return '$_temp0';
  }

  @override
  String get ordersCountLabel => 'कुल ऑर्डर';

  @override
  String ordersCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ऑर्डर',
      one: '1 ऑर्डर',
      zero: '0 ऑर्डर',
    );
    return '$_temp0';
  }

  @override
  String get marketUniverseLabel => 'बाज़ार इंजन';

  @override
  String get marketUniverseValue => '10 NSE शेयर';

  @override
  String get appPreferencesLabel => 'ऐप सेटिंग्स';

  @override
  String get appInfoLabel => 'ऐप जानकारी';

  @override
  String get storageStatusLabel => 'सहेजा गया डेटा';

  @override
  String get storageStatusValue => 'डिवाइस पर सुरक्षित';

  @override
  String get navigationPlatformLabel => 'कंट्रोल';

  @override
  String get navigationPlatformValue => 'स्वाइप बैक और स्मूथ स्क्रॉल';

  @override
  String get closeButtonTooltip => 'बंद करें';

  @override
  String get tapToChangeStockHint => 'स्टॉक बदलने को टैप करें';

  @override
  String accountResetSuccess(String balance) {
    return 'खाता $balance पर रीसेट हो गया।';
  }

  @override
  String get themeLabel => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeLight => 'लाइट';

  @override
  String get tickFlashLabel => 'कीमत फ़्लैश';

  @override
  String get tickFlashTrailing => 'अंक';

  @override
  String get tickFlashSoftFade => 'हल्का';

  @override
  String get tickFlashOff => 'बंद';

  @override
  String get tickFlashPreviewLabel => 'पूर्वावलोकन';

  @override
  String get odometerLabel => 'ओडोमीटर स्पिनर';

  @override
  String get odometerSubtitle => 'कीमत बदलने पर अंक स्मूथ रोल हों';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get watchlistTitle => 'वॉचलिस्ट';

  @override
  String get addStocks => 'स्टॉक जोड़ें';

  @override
  String get newWatchlist => 'नया';

  @override
  String get editItemsTooltip => 'सूची संपादित करें';

  @override
  String get doneEditingTooltip => 'संपादन पूरा';

  @override
  String get watchlistActionsTooltip => 'वॉचलिस्ट विकल्प';

  @override
  String get renameWatchlist => 'नाम बदलें';

  @override
  String get deleteWatchlist => 'वॉचलिस्ट हटाएँ';

  @override
  String get noWatchlistsTitle => 'कोई वॉचलिस्ट नहीं';

  @override
  String get noWatchlistsSubtitle =>
      'स्टॉक्स व्यवस्थित करने और लाइव कीमतें देखने के लिए वॉचलिस्ट बनाएँ।';

  @override
  String get createWatchlistCta => 'वॉचलिस्ट बनाएँ';

  @override
  String emptyWatchlistTitle(String name) {
    return '\"$name\" खाली है';
  }

  @override
  String get emptyWatchlistSubtitle =>
      'लाइव टिक देखने, क्रम बदलने और एक टैप में ट्रेड करने के लिए 10 NSE स्टॉक्स में से चुनें।';

  @override
  String get watchlistReorderHint =>
      'क्रम बदलने को खींचें · हटाने को बाएँ स्वाइप करें';

  @override
  String get removeAction => 'हटाएँ';

  @override
  String removeStockTooltip(String symbol) {
    return '$symbol हटाएँ';
  }

  @override
  String get createWatchlistDialogTitle => 'नई वॉचलिस्ट बनाएँ';

  @override
  String get renameWatchlistDialogTitle => 'वॉचलिस्ट का नाम बदलें';

  @override
  String get watchlistNameLabel => 'वॉचलिस्ट का नाम';

  @override
  String get watchlistNameHint => 'उदा. मोमेंटम स्टॉक्स';

  @override
  String get createButton => 'बनाएँ';

  @override
  String get saveButton => 'सहेजें';

  @override
  String get cancelButton => 'रद्द करें';

  @override
  String get deleteButton => 'हटाएँ';

  @override
  String get deleteWatchlistDialogTitle => 'वॉचलिस्ट हटाएँ?';

  @override
  String deleteWatchlistDialogBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्टॉक',
      one: '1 स्टॉक',
    );
    return '\"$name\" ($_temp0) हटाएँ? यह वापस नहीं हो सकता।';
  }

  @override
  String get watchlistErrEmpty => 'वॉचलिस्ट का नाम खाली नहीं हो सकता।';

  @override
  String watchlistErrTooLong(int max) {
    return 'नाम अधिकतम $max अक्षरों का होना चाहिए।';
  }

  @override
  String watchlistErrDuplicate(String name) {
    return '\"$name\" नाम की वॉचलिस्ट पहले से मौजूद है।';
  }

  @override
  String get stockPickerTitle => 'वॉचलिस्ट में स्टॉक जोड़ें';

  @override
  String get doneButton => 'हो गया';

  @override
  String get searchStocksHint => 'सिंबल, कंपनी या सेक्टर खोजें...';

  @override
  String get noMatchingStocks => 'कोई मिलता-जुलता स्टॉक नहीं';

  @override
  String get actionFailedGeneric => 'कुछ गलत हो गया। कृपया पुनः प्रयास करें।';

  @override
  String get exchangeNse => 'NSE';

  @override
  String get sectorEnergyRetail => 'ऊर्जा और रिटेल';

  @override
  String get sectorItServices => 'आईटी सेवाएँ';

  @override
  String get sectorBanking => 'बैंकिंग';

  @override
  String get sectorFmcg => 'एफएमसीजी';

  @override
  String get sectorInfrastructure => 'इन्फ्रास्ट्रक्चर';

  @override
  String get sectorTelecom => 'टेलीकॉम';

  @override
  String get marketsTitle => 'बाज़ार';

  @override
  String get switchToListTooltip => 'सूची दृश्य में बदलें';

  @override
  String get switchToGridTooltip => 'ग्रिड दृश्य में बदलें';

  @override
  String get feedPaused => 'रुका हुआ';

  @override
  String feedLiveStatus(int actual) {
    return 'लाइव · $actual/से';
  }

  @override
  String get customRateTooltip => 'कस्टम गति';

  @override
  String get hideCustomSliderTooltip => 'स्लाइडर छिपाएँ';

  @override
  String get pauseFeedTooltip => 'फ़ीड रोकें';

  @override
  String get resumeFeedTooltip => 'फ़ीड चालू करें';

  @override
  String get feedRateLabel => 'गति:';

  @override
  String ticksPerSecondShort(int rate) {
    return '$rate/से';
  }

  @override
  String get presetCalm => 'धीमा';

  @override
  String get presetNormal => 'सामान्य';

  @override
  String get presetFast => 'तेज़';

  @override
  String get presetStress => 'स्ट्रेस';

  @override
  String get presetExtreme => 'अधिकतम';

  @override
  String get marketsHeaderSymbol => 'सिंबल · NSE';

  @override
  String get marketsHeaderPrice => 'LTP · दैनिक बदलाव';

  @override
  String get marketOrderTicketTitle => 'मार्केट ऑर्डर टिकट';

  @override
  String get selectStockTitle => 'स्टॉक चुनें';

  @override
  String get availableMarginLabel => 'उपलब्ध बैलेंस';

  @override
  String get sharesHeldLabel => 'उपलब्ध शेयर';

  @override
  String get zeroShares => '0 शेयर';

  @override
  String sharesAtAvg(int count, String avg) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शेयर',
      one: '1 शेयर',
    );
    return '$_temp0 @ $avg';
  }

  @override
  String get sideBuy => 'खरीदें';

  @override
  String get sideSell => 'बेचें';

  @override
  String get quantityMarketOrderLabel => 'मात्रा (मार्केट ऑर्डर)';

  @override
  String get quantityInputHint => 'शेयर दर्ज करें (उदा. 5)';

  @override
  String get sharesSuffix => 'शेयर';

  @override
  String maxQtyChip(int max) {
    return 'अधिकतम ($max)';
  }

  @override
  String get clearButton => 'साफ़ करें';

  @override
  String get executionTypeLabel => 'ऑर्डर प्रकार';

  @override
  String get executionTypeMarket => 'मार्केट (तत्काल LTP)';

  @override
  String get liveMarketPriceLabel => 'लाइव बाज़ार कीमत';

  @override
  String get projectedOrderValueLabel => 'अनुमानित ऑर्डर मूल्य';

  @override
  String get projectedProceedsLabel => 'अनुमानित प्राप्ति';

  @override
  String get marginUtilizationLabel => 'बैलेंस उपयोग';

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
  String get orderErrEmpty => 'ऑर्डर देने के लिए मात्रा दर्ज करें।';

  @override
  String get orderErrFractional => 'आंशिक (दशमलव) मात्रा मान्य नहीं है।';

  @override
  String get orderErrInvalidNumber => 'कृपया एक सही पूर्ण संख्या दर्ज करें।';

  @override
  String get orderErrNonPositive =>
      'मात्रा शून्य से अधिक पूर्ण संख्या होनी चाहिए।';

  @override
  String get orderErrMaxQty => 'अधिकतम ऑर्डर मात्रा 10,00,000 शेयर है।';

  @override
  String get orderErrOverflow => 'ऑर्डर मूल्य समर्थित सीमा से अधिक है।';

  @override
  String orderErrInsufficientBalance(String needed, String available) {
    return 'पर्याप्त बैलेंस नहीं। आवश्यक $needed, उपलब्ध $available।';
  }

  @override
  String orderErrNoHoldingToSell(String symbol) {
    return 'बेचने के लिए आपके पास $symbol के कोई शेयर नहीं हैं।';
  }

  @override
  String orderErrInsufficientHoldings(int held, int entered) {
    String _temp0 = intl.Intl.pluralLogic(
      held,
      locale: localeName,
      other: '$held शेयर',
      one: '1 शेयर',
    );
    return 'पर्याप्त शेयर नहीं। उपलब्ध $_temp0, दर्ज $entered।';
  }

  @override
  String orderErrUnknownSymbol(String symbol) {
    return 'अज्ञात स्टॉक सिंबल \"$symbol\"।';
  }

  @override
  String get orderErrAlreadySubmitting => 'ऑर्डर पहले से प्रक्रिया में है।';

  @override
  String get orderErrInvalidGeneric => 'अमान्य ऑर्डर विवरण।';

  @override
  String get orderExecutedTitle => 'ऑर्डर पूर्ण';

  @override
  String orderConfirmedTitle(String side) {
    return '$side ऑर्डर सफल';
  }

  @override
  String orderConfirmedSubtitle(int count, String symbol, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शेयर',
      one: '1 शेयर',
    );
    return '$symbol के $_temp0 @ $price';
  }

  @override
  String get receiptOrderId => 'ऑर्डर आईडी';

  @override
  String get receiptSide => 'प्रकार';

  @override
  String get receiptStock => 'स्टॉक';

  @override
  String get receiptQuantity => 'मात्रा';

  @override
  String get receiptExecutionLtp => 'निष्पादन LTP';

  @override
  String get receiptAmountDebited => 'डेबिट राशि';

  @override
  String get receiptProceedsCredited => 'क्रेडिट राशि';

  @override
  String get receiptWalletAfter => 'शेष वॉलेट बैलेंस';

  @override
  String get receiptPositionAfter => 'अपडेटेड पोजीशन';

  @override
  String get receiptPositionClosed => '0 शेयर (बंद)';

  @override
  String get receiptExecutedAt => 'निष्पादन समय';

  @override
  String shareCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शेयर',
      one: '1 शेयर',
    );
    return '$_temp0';
  }

  @override
  String get holdingsTitle => 'होल्डिंग्स';

  @override
  String get tradeAction => 'ट्रेड';

  @override
  String get noHoldingsTitle => 'अभी कोई होल्डिंग नहीं';

  @override
  String get noHoldingsSubtitle =>
      'लाइव पोर्टफोलियो लाभ/हानि देखने के लिए वॉचलिस्ट, बाज़ार या ट्रेड से मार्केट खरीद ऑर्डर दें।';

  @override
  String get buyStockCta => 'स्टॉक खरीदें';

  @override
  String totalPnlHeld(int count) {
    return 'कुल लाभ/हानि ($count होल्डिंग्स)';
  }

  @override
  String get investedLabel => 'निवेशित';

  @override
  String get currentValueLabel => 'वर्तमान मूल्य';

  @override
  String get sortByLabel => 'क्रमबद्ध करें';

  @override
  String get sortPnl => 'लाभ/हानि';

  @override
  String get sortValue => 'मूल्य';

  @override
  String get sortSymbol => 'सिंबल';

  @override
  String qtyPill(int qty) {
    return '$qty शेयर';
  }

  @override
  String get avgLabel => 'औसत';

  @override
  String get ltpLabel => 'LTP';

  @override
  String get valueLabel => 'मूल्य';

  @override
  String get ordersTitle => 'ऑर्डर';

  @override
  String get newOrderAction => 'नया ऑर्डर';

  @override
  String get availableWalletBalanceLabel => 'उपलब्ध वॉलेट बैलेंस';

  @override
  String get resetButton => 'रीसेट';

  @override
  String executedOrdersHeader(int count) {
    return 'पूर्ण ऑर्डर ($count)';
  }

  @override
  String get noOrdersTitle => 'अभी कोई ऑर्डर नहीं';

  @override
  String get noOrdersSubtitle =>
      'वॉचलिस्ट, बाज़ार या होल्डिंग्स से दिए गए मार्केट ऑर्डर यहाँ सहेजे जाते हैं।';

  @override
  String get placeFirstOrderCta => 'पहला ऑर्डर दें';

  @override
  String get resetAccountDialogTitle => 'डेमो खाता रीसेट करें?';

  @override
  String resetAccountDialogBody(String balance) {
    return 'इससे वॉलेट बैलेंस $balance पर रीसेट हो जाएगा और होल्डिंग्स व ऑर्डर इतिहास साफ़ हो जाएगा।';
  }

  @override
  String orderHistoryMeta(String price, String time) {
    return '@ $price · $time';
  }

  @override
  String get orderStatusExecuted => 'पूर्ण';

  @override
  String orderHistoryTitle(String symbol, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शेयर',
      one: '1 शेयर',
    );
    return '$symbol · $_temp0';
  }
}
