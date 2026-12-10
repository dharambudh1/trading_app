import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/money/money.dart';
import '../../../domain/market/market_feed.dart';
import '../../../domain/market/stock_quote.dart';
import '../../../domain/portfolio/holding.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import 'holdings_state.dart';

/// Orchestrates portfolio summary aggregation and rank-diffed sorting without
/// rebuilding unaffected list rows on every market tick.
class HoldingsCubit extends Cubit<HoldingsState> {
  HoldingsCubit({
    required PortfolioRepository portfolioRepository,
    required MarketFeed marketFeed,
  }) : _portfolioRepository = portfolioRepository,
       _marketFeed = marketFeed,
       _summaryNotifier = ValueNotifier<PortfolioSummary>(
         _computeSummary(
           portfolioRepository.currentSnapshot.holdings,
           marketFeed,
         ),
       ),
       super(
         HoldingsState(
           holdings: portfolioRepository.currentSnapshot.holdings,
           orderedSymbols: _sortSymbols(
             portfolioRepository.currentSnapshot.holdings,
             marketFeed,
             HoldingSortField.pnl,
             false,
           ),
         ),
       ) {
    _portfolioRepository.snapshotListenable.addListener(_onPortfolioChanged);
    _tickSub = _marketFeed.ticks.listen(_onMarketTick);
  }

  final PortfolioRepository _portfolioRepository;
  final MarketFeed _marketFeed;
  final ValueNotifier<PortfolioSummary> _summaryNotifier;
  late final StreamSubscription<StockQuote> _tickSub;

  // Exposes live aggregate portfolio totals without rebuilding individual rows.
  ValueListenable<PortfolioSummary> get summaryListenable => _summaryNotifier;

  // Updates active sort field or toggles ascending direction when re-tapped.
  void setSort(HoldingSortField field) {
    if (isClosed) return;
    final bool nextAscending;
    if (state.sortBy == field) {
      nextAscending = !state.sortAscending;
    } else {
      // Symbol defaults A->Z; monetary fields default highest first.
      nextAscending = field == HoldingSortField.symbol;
    }

    final sorted = _sortSymbols(
      state.holdings,
      _marketFeed,
      field,
      nextAscending,
    );

    emit(
      state.copyWith(
        sortBy: field,
        sortAscending: nextAscending,
        orderedSymbols: sorted,
      ),
    );
  }

  // Recomputes portfolio summary and re-sorts holdings after trades or resets.
  void _onPortfolioChanged() {
    if (isClosed) return;
    final holdings = _portfolioRepository.currentSnapshot.holdings;
    _summaryNotifier.value = _computeSummary(holdings, _marketFeed);

    final sorted = _sortSymbols(
      holdings,
      _marketFeed,
      state.sortBy,
      state.sortAscending,
    );

    emit(state.copyWith(holdings: holdings, orderedSymbols: sorted));
  }

  // Updates top summary on held-stock ticks and re-sorts only when rank changes.
  void _onMarketTick(StockQuote tick) {
    if (isClosed) return;
    final holdings = _portfolioRepository.currentSnapshot.holdings;
    if (!holdings.containsKey(tick.symbol)) return;

    // Always keep top aggregate summary exact at every tick.
    _summaryNotifier.value = _computeSummary(holdings, _marketFeed);

    // Symbol sorting is independent of live prices.
    if (state.sortBy == HoldingSortField.symbol || holdings.length < 2) {
      return;
    }

    final nextOrder = _sortSymbols(
      holdings,
      _marketFeed,
      state.sortBy,
      state.sortAscending,
    );

    // Only emit to the list when the relative ranking actually changes.
    if (!listEquals(nextOrder, state.orderedSymbols)) {
      emit(state.copyWith(orderedSymbols: nextOrder));
    }
  }

  // Aggregates total invested cost, current market value, and net P&L across holdings.
  static PortfolioSummary _computeSummary(
    Map<String, Holding> holdings,
    MarketFeed feed,
  ) {
    if (holdings.isEmpty) return PortfolioSummary.empty;

    var totalInvested = Money.zero;
    var totalCurrent = Money.zero;

    for (final holding in holdings.values) {
      final ltp = feed.currentQuote(holding.symbol).lastPrice;
      totalInvested = totalInvested + holding.totalInvested;
      totalCurrent = totalCurrent + holding.currentValue(ltp);
    }

    return PortfolioSummary(
      totalInvested: totalInvested,
      totalCurrentValue: totalCurrent,
      totalPnl: totalCurrent - totalInvested,
      holdingCount: holdings.length,
    );
  }

  // Sorts holding symbols by P&L, current value, or name with deterministic tie-breaking.
  static List<String> _sortSymbols(
    Map<String, Holding> holdings,
    MarketFeed feed,
    HoldingSortField sortBy,
    bool ascending,
  ) {
    final list = holdings.values.toList();
    // Compares two holdings using the selected metric and symbol tie-breaker.
    list.sort((a, b) {
      int cmp;
      switch (sortBy) {
        case HoldingSortField.pnl:
          final pnlA = a.pnl(feed.currentQuote(a.symbol).lastPrice);
          final pnlB = b.pnl(feed.currentQuote(b.symbol).lastPrice);
          cmp = pnlA.compareTo(pnlB);
        case HoldingSortField.currentValue:
          final valA = a.currentValue(feed.currentQuote(a.symbol).lastPrice);
          final valB = b.currentValue(feed.currentQuote(b.symbol).lastPrice);
          cmp = valA.compareTo(valB);
        case HoldingSortField.symbol:
          cmp = a.symbol.compareTo(b.symbol);
      }

      if (!ascending) {
        cmp = -cmp;
      }

      // Deterministic symbol tie-breaker avoids row oscillation on equal P&L.
      if (cmp != 0) return cmp;
      return a.symbol.compareTo(b.symbol);
    });

    return [for (final h in list) h.symbol];
  }

  // Unregisters listeners, cancels feed subscription, and closes summary notifier.
  @override
  Future<void> close() async {
    _portfolioRepository.snapshotListenable.removeListener(_onPortfolioChanged);
    await _tickSub.cancel();
    _summaryNotifier.dispose();
    return super.close();
  }
}
