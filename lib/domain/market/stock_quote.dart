import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

enum TickDirection { up, down, flat }

/// Immutable live quote snapshot for a single stock symbol.
class StockQuote extends Equatable {
  const StockQuote({
    required this.symbol,
    required this.lastPrice,
    required this.previousClose,
    required this.previousTickPrice,
    required this.tickSequence,
    required this.direction,
    required this.updatedAt,
  });

  final String symbol;
  final Money lastPrice;
  final Money previousClose;
  final Money previousTickPrice;
  final int tickSequence;
  final TickDirection direction;
  final DateTime updatedAt;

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
      ];
}
