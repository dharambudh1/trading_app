import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

/// Represents an open equity position for a single symbol.
///
/// Stores exact [totalInvested] in paise rather than a rounded average price so
/// that wallet cash conservation and portfolio-wide P&L sums remain exact to
/// the paisa at every tick.
class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.totalInvested,
  });

  final String symbol;
  final int quantity;
  final Money totalInvested;

  /// Average cost per share rounded half-up to nearest paisa for display.
  Money get avgCost => totalInvested.divideHalfUp(quantity);

  Money currentValue(Money ltp) => ltp * quantity;

  Money pnl(Money ltp) => currentValue(ltp) - totalInvested;

  String pnlPercentFormatted(Money ltp) =>
      Money.formatPercent(pnl(ltp), totalInvested);

  Holding copyWith({
    String? symbol,
    int? quantity,
    Money? totalInvested,
  }) {
    return Holding(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      totalInvested: totalInvested ?? this.totalInvested,
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'totalInvestedPaise': totalInvested.paise,
      };

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      totalInvested: Money.fromPaise(json['totalInvestedPaise'] as int),
    );
  }

  @override
  List<Object?> get props => [symbol, quantity, totalInvested];
}
