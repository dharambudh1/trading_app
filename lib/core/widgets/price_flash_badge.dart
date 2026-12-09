import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/market/stock_quote.dart';

/// Displays live LTP, day change, and change % with a directional green/red
/// flash on every price tick, isolated in a [RepaintBoundary].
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
      duration: const Duration(milliseconds: 380),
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

    final shouldFlash =
        hasNewTick && next.direction != TickDirection.flat;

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
    final signColor = _flashDirection == TickDirection.up
        ? palette.gain
        : (_flashDirection == TickDirection.down
            ? palette.loss
            : palette.textSecondary);

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.crossAxisAlignment,
        children: [
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, child) {
              final active = _flashController.isAnimating &&
                  _flashDirection != TickDirection.flat;
              final progress = active ? (1.0 - _flashController.value) : 0.0;
              final bgColor = active
                  ? signColor.withValues(alpha: 0.24 * progress)
                  : Colors.transparent;
              final borderColor = active
                  ? signColor.withValues(alpha: 0.55 * progress)
                  : Colors.transparent;

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (active) ...[
                      Text(
                        _flashDirection == TickDirection.up ? '▲' : '▼',
                        style: TextStyle(
                          fontSize: widget.priceFontSize * 0.65,
                          fontWeight: FontWeight.w800,
                          color: signColor,
                        ),
                      ),
                      const SizedBox(width: 3),
                    ],
                    Text(
                      _quote.lastPrice.formatInr(),
                      style: AppTheme.numericStyle(
                        context,
                        fontSize: widget.priceFontSize,
                        fontWeight: FontWeight.w700,
                        color: active ? signColor : palette.textPrimary,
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
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                '${dayChange.formatInr(signed: true, showSymbol: false)} (${_quote.dayChangePercentFormatted})',
                style: AppTheme.numericStyle(
                  context,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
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
