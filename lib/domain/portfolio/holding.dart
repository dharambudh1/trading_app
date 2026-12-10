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

  // Computes current market value of this holding at the given LTP.
  Money currentValue(Money ltp) => ltp * quantity;

  // Computes unrealized profit or loss relative to total invested cost.
  Money pnl(Money ltp) => currentValue(ltp) - totalInvested;

  // Formats unrealized P&L as a signed percentage over total invested cost.
  String pnlPercentFormatted(Money ltp) =>
      Money.formatPercent(pnl(ltp), totalInvested);

  // Returns an updated copy of this holding with overridden fields.
  Holding copyWith({String? symbol, int? quantity, Money? totalInvested}) {
    return Holding(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      totalInvested: totalInvested ?? this.totalInvested,
    );
  }

  // Serializes this holding to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'totalInvestedPaise': totalInvested.paise,
  };

  // Reconstructs a Holding instance from persisted JSON data.
  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      totalInvested: Money.fromPaise(json['totalInvestedPaise'] as int),
    );
  }

  // Returns Equatable value properties for Holding comparison.
  @override
  List<Object?> get props => [symbol, quantity, totalInvested];
}
