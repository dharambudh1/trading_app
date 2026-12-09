import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

enum StockSector {
  energyRetail,
  itServices,
  banking,
  fmcg,
  infrastructure,
  telecom,
}

/// Immutable static metadata for one of the supported NSE equities.
class StockInfo extends Equatable {
  const StockInfo({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.startingPrice,
  });

  final String symbol;
  final String companyName;
  final StockSector sector;
  final Money startingPrice;

  String get monogram =>
      symbol.length >= 2 ? symbol.substring(0, 2) : symbol;

  @override
  List<Object?> get props => [symbol, companyName, sector, startingPrice];
}
