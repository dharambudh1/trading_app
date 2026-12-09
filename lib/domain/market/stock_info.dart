import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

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
  final String sector;
  final Money startingPrice;

  @override
  List<Object?> get props => [symbol, companyName, sector, startingPrice];
}
