import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/market/stock_quote.dart';

/// Displays live LTP, day change, and change % with a clean, borderless
/// directional tick flash isolated inside a [RepaintBoundary].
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
  late final AnimationController _flashController;
  late StockQuote _quote;
  late int _lastSequence;
  TickDirection _flashDirection = TickDirection.flat;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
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
      _attachListenable(widget.quoteListenable);
    }
  }

  void _attachListenable(ValueListenable<StockQuote> listenable) {
    _quote = listenable.value;
    _lastSequence = _quote.tickSequence;
    listenable.addListener(_onQuoteChanged);
  }

  void _onQuoteChanged() {
    final next = widget.quoteListenable.value;
    final hasNewTick = next.tickSequence > _lastSequence;
    _lastSequence = next.tickSequence;

    final shouldFlash = hasNewTick && next.direction != TickDirection.flat;

    setState(() {
      _quote = next;
      if (shouldFlash) {
        _flashDirection = next.direction;
      }
    });

    if (shouldFlash) {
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
    final dayChange = _quote.dayChange;
    final dayColor = palette.pnlColor(dayChange.paise);
    final tickColor = _flashDirection == TickDirection.up
        ? palette.gain
        : (_flashDirection == TickDirection.down
            ? palette.loss
            : palette.textPrimary);

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.crossAxisAlignment,
        children: [
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, _) {
              final active = _flashController.isAnimating &&
                  _flashDirection != TickDirection.flat;
              final progress = active ? (1.0 - _flashController.value) : 0.0;

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: active
                      ? tickColor.withValues(alpha: 0.16 * progress)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (active) ...[
                      Text(
                        _flashDirection == TickDirection.up ? '▲' : '▼',
                        style: TextStyle(
                          fontSize: widget.priceFontSize * 0.58,
                          fontWeight: FontWeight.w700,
                          color: tickColor,
                        ),
                      ),
                      const SizedBox(width: 3),
                    ],
                    Text(
                      _quote.lastPrice.formatInr(),
                      style: AppTheme.numericStyle(
                        context,
                        fontSize: widget.priceFontSize,
                        fontWeight: FontWeight.w600,
                        color: active ? tickColor : palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (widget.showDayChange) ...[
            const SizedBox(height: 2),
            Padding(
              padding: EdgeInsets.only(
                right:
                    widget.crossAxisAlignment == CrossAxisAlignment.end ? 5 : 0,
                left: widget.crossAxisAlignment == CrossAxisAlignment.start
                    ? 5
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
