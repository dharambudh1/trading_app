import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/preferences/preferences_state.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/market/stock_quote.dart';

/// Computes the character index in [next] where the changed price suffix starts,
/// keeping currency symbols anchored and grouping trailing decimal digits
/// together so single-paise movements stay legible without whole-number glare.
@visibleForTesting
int computeChangedTailStart(String previous, String next) {
  if (next.isEmpty) return 0;
  final minPrefix = next.startsWith('₹') ? 1 : 0;
  final limit = math.min(previous.length, next.length);

  var diffIdx = limit;
  for (var i = 0; i < limit; i++) {
    if (previous.codeUnitAt(i) != next.codeUnitAt(i)) {
      diffIdx = i;
      break;
    }
  }

  final dotIdx = next.lastIndexOf('.');
  if (dotIdx != -1 && diffIdx > dotIdx + 1) {
    diffIdx = dotIdx + 1;
  }

  return diffIdx.clamp(minPrefix, next.length);
}

/// Displays live LTP, day change, and change % with a calm, eye-comfortable
/// TradingView-inspired directional fade isolated inside a [RepaintBoundary].
///
/// Prices always update instantaneously on every tick while visual flash cues
/// are rate-limited with a refractory cooldown so rapid feeds never strobe,
/// and digits stay horizontally stationary with zero layout shift.
class PriceFlashBadge extends StatefulWidget {
  const PriceFlashBadge({
    super.key,
    required this.quoteListenable,
    this.priceFontSize = 15,
    this.showDayChange = true,
    this.crossAxisAlignment = CrossAxisAlignment.end,
  });

  final ValueListenable<StockQuote> quoteListenable;
  final double priceFontSize;
  final bool showDayChange;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<PriceFlashBadge> createState() => _PriceFlashBadgeState();
}

class _PriceFlashBadgeState extends State<PriceFlashBadge>
    with SingleTickerProviderStateMixin {
  // Refreshes faster than these animation progress thresholds update the text
  // value immediately without re-peaking brightness into a rapid strobe.
  static const double _sameDirectionCooldown = 0.65;
  static const double _reverseDirectionCooldown = 0.35;
  static const double _indicatorSlotWidth = 7.5;

  late final AnimationController _flashController;
  late StockQuote _quote;
  late int _lastSequence;
  TickDirection _flashDirection = TickDirection.flat;
  int _diffStartIndex = 0;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );
    _attachListenable(widget.quoteListenable);
  }

  @override
  void didUpdateWidget(covariant PriceFlashBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quoteListenable != widget.quoteListenable) {
      oldWidget.quoteListenable.removeListener(_onQuoteChanged);
      _flashController.reset();
      _flashDirection = TickDirection.flat;
      _diffStartIndex = 0;
      _attachListenable(widget.quoteListenable);
    }
  }

  void _attachListenable(ValueListenable<StockQuote> listenable) {
    _quote = listenable.value;
    _lastSequence = _quote.tickSequence;
    _diffStartIndex = _quote.lastPrice.formatInr().length;
    listenable.addListener(_onQuoteChanged);
  }

  bool _canStartFlash(TickDirection nextDirection) {
    if (!_flashController.isAnimating) return true;
    if (nextDirection != _flashDirection) {
      return _flashController.value >= _reverseDirectionCooldown;
    }
    return _flashController.value >= _sameDirectionCooldown;
  }

  void _onQuoteChanged() {
    final prevFormatted = _quote.lastPrice.formatInr();
    final next = widget.quoteListenable.value;
    final nextFormatted = next.lastPrice.formatInr();
    final hasNewTick = next.tickSequence > _lastSequence;
    _lastSequence = next.tickSequence;

    final nextDiffStart = computeChangedTailStart(prevFormatted, nextFormatted);
    final triggerFlash = hasNewTick &&
        next.direction != TickDirection.flat &&
        _canStartFlash(next.direction);

    setState(() {
      _quote = next;
      if (triggerFlash) {
        _flashDirection = next.direction;
        _diffStartIndex = nextDiffStart;
      } else if (_flashController.isAnimating && nextDiffStart < _diffStartIndex) {
        _diffStartIndex = nextDiffStart;
      }
    });

    if (triggerFlash) {
      _flashController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    widget.quoteListenable.removeListener(_onQuoteChanged);
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final flashStyle = palette.tickFlashStyle;
    final priceText = _quote.lastPrice.formatInr();
    final dayChange = _quote.dayChange;
    final dayColor = palette.pnlColor(dayChange.paise);
    final tickColor = _flashDirection == TickDirection.up
        ? palette.gain
        : (_flashDirection == TickDirection.down
            ? palette.loss
            : palette.textPrimary);
    final showSideBar = flashStyle != TickFlashStyle.off &&
        widget.crossAxisAlignment == CrossAxisAlignment.end;

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.crossAxisAlignment,
        children: [
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, _) {
              final active = flashStyle != TickFlashStyle.off &&
                  _flashController.isAnimating &&
                  _flashDirection != TickDirection.flat;
              final intensity = active
                  ? (1.0 - Curves.easeOutCubic.transform(_flashController.value))
                  : 0.0;

              final baseStyle = AppTheme.numericStyle(
                context,
                fontSize: widget.priceFontSize,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              );

              final softWashColor =
                  active && flashStyle == TickFlashStyle.softFade
                      ? tickColor.withValues(alpha: 0.07 * intensity)
                      : Colors.transparent;

              final Widget priceWidget;
              if (!active) {
                priceWidget = Text(priceText, style: baseStyle);
              } else if (flashStyle == TickFlashStyle.softFade) {
                priceWidget = Text(
                  priceText,
                  style: baseStyle.copyWith(
                    color: Color.lerp(
                      palette.textPrimary,
                      tickColor,
                      0.85 * intensity,
                    ),
                  ),
                );
              } else {
                final splitIndex =
                    _diffStartIndex.clamp(0, priceText.length);
                final unchangedPrefix = priceText.substring(0, splitIndex);
                final changedTail = priceText.substring(splitIndex);
                final tailColor = Color.lerp(
                  palette.textPrimary,
                  tickColor,
                  0.9 * intensity,
                );
                priceWidget = Text.rich(
                  TextSpan(
                    style: baseStyle,
                    children: [
                      if (unchangedPrefix.isNotEmpty)
                        TextSpan(text: unchangedPrefix),
                      if (changedTail.isNotEmpty)
                        TextSpan(
                          text: changedTail,
                          style: baseStyle.copyWith(color: tailColor),
                        ),
                    ],
                  ),
                );
              }

              if (flashStyle == TickFlashStyle.off) {
                return priceWidget;
              }

              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: softWashColor,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Padding(
                      padding: flashStyle == TickFlashStyle.softFade
                          ? const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            )
                          : EdgeInsets.zero,
                      child: priceWidget,
                    ),
                  ),
                  SizedBox(
                    width: _indicatorSlotWidth,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: active
                          ? Container(
                              key: ValueKey(
                                _flashDirection == TickDirection.up
                                    ? 'tick_flash_up'
                                    : 'tick_flash_down',
                              ),
                              width: 2.5,
                              height: widget.priceFontSize * 0.8,
                              decoration: BoxDecoration(
                                color: tickColor.withValues(
                                  alpha: 0.85 * intensity,
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            )
                          : const SizedBox(width: 2.5),
                    ),
                  ),
                ],
              );
            },
          ),
          if (widget.showDayChange) ...[
            const SizedBox(height: 2),
            Padding(
              padding: EdgeInsets.only(
                left: flashStyle == TickFlashStyle.softFade &&
                        widget.crossAxisAlignment == CrossAxisAlignment.start
                    ? 5
                    : 0,
                right: showSideBar
                    ? (flashStyle == TickFlashStyle.softFade
                        ? _indicatorSlotWidth + 5
                        : _indicatorSlotWidth)
                    : 0,
              ),
              child: Text(
                '${dayChange.formatInr(signed: true, showSymbol: false)} (${_quote.dayChangePercentFormatted})',
                style: AppTheme.numericStyle(
                  context,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: dayColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
