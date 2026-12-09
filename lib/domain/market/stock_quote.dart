import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

enum TickDirection { up, down, flat }

/// Immutable live quote snapshot for a single stock symbol.
class StockQuote extends Equatable {
  StockQuote({
    required this.symbol,
    required this.lastPrice,
    required this.previousClose,
    required this.previousTickPrice,
    required this.tickSequence,
    required this.direction,
    required this.updatedAt,
    List<int>? recentPricesPaise,
  }) : recentPricesPaise = List<int>.unmodifiable(
          recentPricesPaise ?? [previousClose.paise, lastPrice.paise],
        );

  final String symbol;
  final Money lastPrice;
  final Money previousClose;
  final Money previousTickPrice;
  final int tickSequence;
  final TickDirection direction;
  final DateTime updatedAt;
  final List<int> recentPricesPaise;

  Money get dayChange => lastPrice - previousClose;

  String get dayChangePercentFormatted =>
      Money.formatPercent(dayChange, previousClose);

  @override
  List<Object?> get props => [
        symbol,
        lastPrice,
        previousClose,
        previousTickPrice,
        tickSequence,
        direction,
        updatedAt,
        recentPricesPaise,
      ];
}
