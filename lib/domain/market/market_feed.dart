import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'stock_quote.dart';

enum FeedSpeedPreset {
  calm(ticksPerSecond: 5),
  normal(ticksPerSecond: 15),
  fast(ticksPerSecond: 30),
  stress(ticksPerSecond: 60),
  extreme(ticksPerSecond: 100);

  const FeedSpeedPreset({required this.ticksPerSecond});

  final int ticksPerSecond;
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

  /// Stream of individual stock quote updates for cross-cutting consumers.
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
