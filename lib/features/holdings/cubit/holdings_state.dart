import 'package:equatable/equatable.dart';

import '../../../core/money/money.dart';
import '../../../domain/portfolio/holding.dart';

enum HoldingSortField {
  pnl('P&L'),
  currentValue('Value'),
  symbol('Symbol');

  const HoldingSortField(this.label);
  final String label;
}

class PortfolioSummary extends Equatable {
  const PortfolioSummary({
    required this.totalInvested,
    required this.totalCurrentValue,
    required this.totalPnl,
    required this.holdingCount,
  });

  static const PortfolioSummary empty = PortfolioSummary(
    totalInvested: Money.zero,
    totalCurrentValue: Money.zero,
    totalPnl: Money.zero,
    holdingCount: 0,
  );

  final Money totalInvested;
  final Money totalCurrentValue;
  final Money totalPnl;
  final int holdingCount;

  String get totalPnlPercentFormatted =>
      Money.formatPercent(totalPnl, totalInvested);

  @override
  List<Object?> get props => [
        totalInvested,
        totalCurrentValue,
        totalPnl,
        holdingCount,
      ];
}

class HoldingsState extends Equatable {
  HoldingsState({
    required Map<String, Holding> holdings,
    required List<String> orderedSymbols,
    this.sortBy = HoldingSortField.pnl,
    this.sortAscending = false,
  })  : holdings = Map<String, Holding>.unmodifiable(holdings),
        orderedSymbols = List<String>.unmodifiable(orderedSymbols);

  final Map<String, Holding> holdings;
  final List<String> orderedSymbols;
  final HoldingSortField sortBy;
  final bool sortAscending;

  bool get isEmpty => orderedSymbols.isEmpty;

  HoldingsState copyWith({
    Map<String, Holding>? holdings,
    List<String>? orderedSymbols,
    HoldingSortField? sortBy,
    bool? sortAscending,
  }) {
    return HoldingsState(
      holdings: holdings ?? this.holdings,
      orderedSymbols: orderedSymbols ?? this.orderedSymbols,
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }

  @override
  List<Object?> get props => [holdings, orderedSymbols, sortBy, sortAscending];
}
