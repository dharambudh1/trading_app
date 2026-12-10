import 'package:material_ui/material_ui.dart';

import '../../domain/market/market_feed.dart';
import '../../domain/market/stock_info.dart';
import '../../domain/portfolio/order.dart';
import '../../domain/portfolio/order_validation.dart';
import '../../features/holdings/cubit/holdings_state.dart';
import '../../features/watchlist/cubit/watchlist_cubit.dart';
import '../../l10n/app_localizations.dart';

/// Combined delegates pairing [AppLocalizations.delegate] with `material_ui`'s
/// [GlobalMaterialLocalizations.delegates] (Material, Cupertino, and Widgets).
final List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension AppLocalizationsContextX on BuildContext {
  // Returns the active localized strings for this BuildContext.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension OrderSideL10nX on OrderSide {
  // Returns the localized label for buy or sell order side.
  String localize(AppLocalizations l10n) =>
      this == OrderSide.buy ? l10n.sideBuy : l10n.sideSell;
}

extension StockSectorL10nX on StockSector {
  // Returns the localized sector label for a stock category.
  String localize(AppLocalizations l10n) => switch (this) {
    StockSector.energyRetail => l10n.sectorEnergyRetail,
    StockSector.itServices => l10n.sectorItServices,
    StockSector.banking => l10n.sectorBanking,
    StockSector.fmcg => l10n.sectorFmcg,
    StockSector.infrastructure => l10n.sectorInfrastructure,
    StockSector.telecom => l10n.sectorTelecom,
  };
}

extension FeedSpeedPresetL10nX on FeedSpeedPreset {
  // Returns the localized label for a market feed speed preset.
  String localize(AppLocalizations l10n) => switch (this) {
    FeedSpeedPreset.calm => l10n.presetCalm,
    FeedSpeedPreset.normal => l10n.presetNormal,
    FeedSpeedPreset.fast => l10n.presetFast,
    FeedSpeedPreset.stress => l10n.presetStress,
    FeedSpeedPreset.extreme => l10n.presetExtreme,
  };
}

extension HoldingSortFieldL10nX on HoldingSortField {
  // Returns the localized label for a holdings sort option.
  String localize(AppLocalizations l10n) => switch (this) {
    HoldingSortField.pnl => l10n.sortPnl,
    HoldingSortField.currentValue => l10n.sortValue,
    HoldingSortField.symbol => l10n.sortSymbol,
  };
}

extension OrderValidationFailureL10nX on OrderValidationFailure {
  // Maps an order validation failure code into an easy-English user message.
  String localize(AppLocalizations l10n) => switch (code) {
    OrderValidationCode.empty => l10n.orderErrEmpty,
    OrderValidationCode.fractional => l10n.orderErrFractional,
    OrderValidationCode.invalidNumber => l10n.orderErrInvalidNumber,
    OrderValidationCode.nonPositive => l10n.orderErrNonPositive,
    OrderValidationCode.maxQtyExceeded => l10n.orderErrMaxQty,
    OrderValidationCode.valueOverflow => l10n.orderErrOverflow,
    OrderValidationCode.insufficientBalance => l10n.orderErrInsufficientBalance(
      needed?.formatInr() ?? '',
      available?.formatInr() ?? '',
    ),
    OrderValidationCode.noHoldingToSell => l10n.orderErrNoHoldingToSell(
      symbol ?? '',
    ),
    OrderValidationCode.insufficientHoldings =>
      l10n.orderErrInsufficientHoldings(held ?? 0, entered ?? 0),
    OrderValidationCode.unknownSymbol => l10n.orderErrUnknownSymbol(
      symbol ?? '',
    ),
    OrderValidationCode.alreadySubmitting => l10n.orderErrAlreadySubmitting,
    OrderValidationCode.generic => l10n.orderErrInvalidGeneric,
  };
}

extension WatchlistNameFailureL10nX on WatchlistNameFailure {
  // Maps a watchlist name failure code into an easy-English error message.
  String localize(AppLocalizations l10n) => switch (code) {
    WatchlistNameCode.empty => l10n.watchlistErrEmpty,
    WatchlistNameCode.tooLong => l10n.watchlistErrTooLong(
      maxLength ?? WatchlistCubit.maxNameLength,
    ),
    WatchlistNameCode.duplicate => l10n.watchlistErrDuplicate(name ?? ''),
    WatchlistNameCode.saveFailed => l10n.actionFailedGeneric,
  };
}
