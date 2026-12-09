import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/constants/stock_universe.dart';
import '../../core/money/money.dart';
import '../../domain/market/market_feed.dart';
import '../../domain/market/stock_quote.dart';

class _TrackedValueNotifier<T> extends ValueNotifier<T> {
  _TrackedValueNotifier(super.value);

  int _listenerCount = 0;
  int get listenerCount => _listenerCount;

  @override
  void addListener(VoidCallback listener) {
    _listenerCount++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    if (_listenerCount > 0) {
      _listenerCount--;
    }
    super.removeListener(listener);
  }
}

/// Continuously generating single-source mock market feed for the 10 NSE stocks.
///
/// Uses one [ValueNotifier] per symbol so widgets rebuild only when their bound
/// stock changes, keeping 50–100+ ticks/sec smooth without list-wide churn.
class MockMarketFeed implements MarketFeed {
  MockMarketFeed({
    FeedConfig initialConfig = const FeedConfig(),
    bool autoStart = true,
    bool applyInitialSpread = true,
    Random? random,
  })  : _config = initialConfig,
        _random = random ?? Random() {
    final now = DateTime.now();
    const initialBpsOffsets = <int>[38, -24, 55, -18, 42, -45, 19, -31, 64, -15];

    for (var i = 0; i < StockUniverse.all.length; i++) {
      final info = StockUniverse.all[i];
      final prevClose = info.startingPrice;
      var startLtp = prevClose;
      var direction = TickDirection.flat;

      if (applyInitialSpread) {
        final bps = initialBpsOffsets[i % initialBpsOffsets.length];
        final deltaPaise = ((prevClose.paise * bps) / 10000).round();
        final snappedDelta = _snapToTickSize(deltaPaise, allowZero: true);
        startLtp = Money.fromPaise(max(100, prevClose.paise + snappedDelta));
        if (startLtp > prevClose) {
          direction = TickDirection.up;
        } else if (startLtp < prevClose) {
          direction = TickDirection.down;
        }
      }

      final startHistory = applyInitialSpread
          ? _seedHistory(prevClose.paise, startLtp.paise)
          : <int>[prevClose.paise, startLtp.paise];

      _notifiers[info.symbol] = _TrackedValueNotifier<StockQuote>(
        StockQuote(
          symbol: info.symbol,
          lastPrice: startLtp,
          previousClose: prevClose,
          previousTickPrice: prevClose,
          tickSequence: 0,
          direction: direction,
          updatedAt: now,
          recentPricesPaise: startHistory,
        ),
      );
    }

    _metricsNotifier = ValueNotifier<FeedMetrics>(
      FeedMetrics(
        config: _config,
        actualTicksPerSecond: 0,
        totalTicksEmitted: 0,
      ),
    );

    _shuffledQueue = List<String>.from(StockUniverse.symbols)..shuffle(_random);

    if (autoStart) {
      start();
    }
  }

  static const int _tickGridPaise = 5; // ₹0.05 NSE tick grid
  static const int _minPricePaise = 100; // ₹1.00 floor
  static const int _minTimerIntervalMs = 20; // <= 50 timer callbacks/sec
  static const int _maxHistoryPoints = 18;

  List<int> _seedHistory(int prevClosePaise, int endPaise) {
    const steps = 10;
    final list = <int>[prevClosePaise];
    for (var i = 1; i < steps; i++) {
      final t = i / steps;
      final interp = (prevClosePaise + (endPaise - prevClosePaise) * t).round();
      final jitter = ((i.isEven ? 1 : -1) * (prevClosePaise * 8 / 10000)).round();
      list.add(max(_minPricePaise, interp + jitter));
    }
    list.add(endPaise);
    return list;
  }

  final Random _random;
  final Map<String, _TrackedValueNotifier<StockQuote>> _notifiers = {};
  final StreamController<StockQuote> _tickController =
      StreamController<StockQuote>.broadcast();

  late final ValueNotifier<FeedMetrics> _metricsNotifier;
  late List<String> _shuffledQueue;
  int _queueCursor = 0;

  FeedConfig _config;
  Timer? _tickTimer;
  Timer? _metricsTimer;
  int _timerIntervalMs = 66;
  double _tickAccumulator = 0;
  int _ticksSinceLastMetrics = 0;
  int _totalTicksEmitted = 0;
  bool _disposed = false;

  @override
  FeedConfig get config => _config;

  @override
  ValueListenable<FeedMetrics> get metricsListenable => _metricsNotifier;

  @override
  Stream<StockQuote> get ticks => _tickController.stream;

  @override
  ValueListenable<StockQuote> watchSymbol(String symbol) {
    final notifier = _notifiers[symbol];
    if (notifier == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown stock symbol');
    }
    return notifier;
  }

  @override
  StockQuote currentQuote(String symbol) => watchSymbol(symbol).value;

  @override
  int activeListenerCount(String symbol) {
    final notifier = _notifiers[symbol];
    if (notifier == null) return 0;
    return notifier.listenerCount;
  }

  void start() {
    if (_disposed) return;
    _rescheduleTimers();
  }

  @override
  void updateConfig(FeedConfig config) {
    if (_disposed || _config == config) return;
    _config = config;
    _tickAccumulator = 0;
    _rescheduleTimers();
    _publishMetrics(forceZeroIfPaused: true);
  }

  @override
  void setTickRate(int ticksPerSecond) {
    updateConfig(_config.copyWith(ticksPerSecond: ticksPerSecond));
  }

  @override
  void setPaused(bool paused) {
    updateConfig(_config.copyWith(isPaused: paused));
  }

  void _rescheduleTimers() {
    _tickTimer?.cancel();
    _tickTimer = null;

    _metricsTimer ??= Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _publishMetrics(),
    );

    if (_config.isPaused) {
      return;
    }

    final idealMs = (1000 / _config.ticksPerSecond).round();
    _timerIntervalMs = max(_minTimerIntervalMs, idealMs);

    _tickTimer = Timer.periodic(
      Duration(milliseconds: _timerIntervalMs),
      (_) => _onTimerTick(),
    );
  }

  void _onTimerTick() {
    if (_disposed || _config.isPaused) return;

    _tickAccumulator += _config.ticksPerSecond * (_timerIntervalMs / 1000.0);
    final emitCount = _tickAccumulator.floor();
    if (emitCount <= 0) return;

    _tickAccumulator -= emitCount;
    // Cap burst per frame tick to 10 symbols (all 10 stocks once) so background
    // resume never creates a burst storm.
    final capped = min(emitCount, StockUniverse.all.length);
    for (var i = 0; i < capped; i++) {
      final symbol = _nextSymbol();
      _emitRandomTickFor(symbol);
    }
  }

  String _nextSymbol() {
    if (_queueCursor >= _shuffledQueue.length) {
      _shuffledQueue.shuffle(_random);
      _queueCursor = 0;
    }
    return _shuffledQueue[_queueCursor++];
  }

  void _emitRandomTickFor(String symbol) {
    final current = _notifiers[symbol]!.value;
    final prevClosePaise = current.previousClose.paise;
    final currentPaise = current.lastPrice.paise;

    // Gentle mean reversion when drifting far (> 8%) from previousClose.
    final deviationRatio = (currentPaise - prevClosePaise) / prevClosePaise;
    final upProbability = (0.5 - deviationRatio * 1.8).clamp(0.25, 0.75);
    final moveUp = _random.nextDouble() < upProbability;

    // Random move between 5 bps and 35 bps, snapped to ₹0.05 tick size.
    final bps = 5 + _random.nextInt(31);
    final rawStep = ((currentPaise * bps) / 10000).round();
    var step = _snapToTickSize(max(_tickGridPaise, rawStep), allowZero: false);
    if (!moveUp) {
      step = -step;
    }

    var nextPaise = currentPaise + step;
    if (nextPaise < _minPricePaise) {
      nextPaise = currentPaise + _tickGridPaise;
    }
    if (nextPaise == currentPaise) {
      nextPaise += _tickGridPaise;
    }

    _commitQuote(symbol, Money.fromPaise(nextPaise));
  }

  int _snapToTickSize(int paiseDelta, {required bool allowZero}) {
    final remainder = paiseDelta % _tickGridPaise;
    final snapped = paiseDelta - remainder;
    if (!allowZero && snapped == 0) {
      return _tickGridPaise;
    }
    return snapped;
  }

  /// Deterministically emits a price update for [symbol] (used in unit/widget tests).
  void debugEmitTick(String symbol, Money nextPrice) {
    if (_disposed) return;
    _commitQuote(symbol, nextPrice);
  }

  void _commitQuote(String symbol, Money nextPrice) {
    final notifier = _notifiers[symbol];
    if (notifier == null) return;

    final prev = notifier.value;
    final direction = nextPrice > prev.lastPrice
        ? TickDirection.up
        : (nextPrice < prev.lastPrice ? TickDirection.down : TickDirection.flat);

    final nextHistory = List<int>.from(prev.recentPricesPaise)..add(nextPrice.paise);
    if (nextHistory.length > _maxHistoryPoints) {
      nextHistory.removeAt(0);
    }

    final updated = StockQuote(
      symbol: symbol,
      lastPrice: nextPrice,
      previousClose: prev.previousClose,
      previousTickPrice: prev.lastPrice,
      tickSequence: prev.tickSequence + 1,
      direction: direction,
      updatedAt: DateTime.now(),
      recentPricesPaise: nextHistory,
    );

    notifier.value = updated;
    _ticksSinceLastMetrics++;
    _totalTicksEmitted++;

    if (!_tickController.isClosed) {
      _tickController.add(updated);
    }
  }

  void _publishMetrics({bool forceZeroIfPaused = false}) {
    if (_disposed) return;
    final actualRate = (forceZeroIfPaused && _config.isPaused)
        ? 0
        : (_ticksSinceLastMetrics * 2); // 500ms window * 2 = ticks/sec
    _ticksSinceLastMetrics = 0;

    _metricsNotifier.value = FeedMetrics(
      config: _config,
      actualTicksPerSecond: actualRate,
      totalTicksEmitted: _totalTicksEmitted,
    );
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _tickTimer?.cancel();
    _metricsTimer?.cancel();
    _tickController.close();
    _metricsNotifier.dispose();
    for (final notifier in _notifiers.values) {
      notifier.dispose();
    }
  }
}
