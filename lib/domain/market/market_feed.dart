import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'stock_quote.dart';

enum FeedSpeedPreset {
  calm(ticksPerSecond: 5, label: 'Calm', detail: '5/s'),
  normal(ticksPerSecond: 15, label: 'Normal', detail: '15/s'),
  fast(ticksPerSecond: 30, label: 'Fast', detail: '30/s'),
  stress(ticksPerSecond: 60, label: 'Stress', detail: '60/s'),
  extreme(ticksPerSecond: 100, label: 'Extreme', detail: '100/s');

  const FeedSpeedPreset({
    required this.ticksPerSecond,
    required this.label,
    required this.detail,
  });

  final int ticksPerSecond;
  final String label;
  final String detail;
}

class FeedConfig extends Equatable {
  const FeedConfig({
    this.ticksPerSecond = 15,
    this.isPaused = false,
  });

  static const int minTicksPerSecond = 1;
  static const int maxTicksPerSecond = 120;

  final int ticksPerSecond;
  final bool isPaused;

  FeedSpeedPreset? get matchingPreset {
    for (final preset in FeedSpeedPreset.values) {
      if (preset.ticksPerSecond == ticksPerSecond) return preset;
    }
    return null;
  }

  FeedConfig copyWith({
    int? ticksPerSecond,
    bool? isPaused,
  }) {
    return FeedConfig(
      ticksPerSecond: (ticksPerSecond ?? this.ticksPerSecond)
          .clamp(minTicksPerSecond, maxTicksPerSecond),
      isPaused: isPaused ?? this.isPaused,
    );
  }

  @override
  List<Object?> get props => [ticksPerSecond, isPaused];
}

class FeedMetrics extends Equatable {
  const FeedMetrics({
    required this.config,
    required this.actualTicksPerSecond,
    required this.totalTicksEmitted,
  });

  final FeedConfig config;
  final int actualTicksPerSecond;
  final int totalTicksEmitted;

  @override
  List<Object?> get props => [config, actualTicksPerSecond, totalTicksEmitted];
}

/// Single source of truth for real-time market quotes across the entire app.
abstract interface class MarketFeed {
  /// Scoped [ValueListenable] that notifies ONLY when [symbol] updates.
  ValueListenable<StockQuote> watchSymbol(String symbol);

  /// Synchronous snapshot of the latest quote for [symbol].
  StockQuote currentQuote(String symbol);

  /// Stream of individual stock quote updates for cross-cutting consumers
  /// (such as Holdings rank-diffed sorting and portfolio summary aggregation).
  Stream<StockQuote> get ticks;

  /// Live throughput and configuration state.
  ValueListenable<FeedMetrics> get metricsListenable;

  FeedConfig get config;

  void updateConfig(FeedConfig config);

  void setTickRate(int ticksPerSecond);

  void setPaused(bool paused);

  /// Returns current active UI/domain listener count for [symbol].
  int activeListenerCount(String symbol);

  void dispose();
}
