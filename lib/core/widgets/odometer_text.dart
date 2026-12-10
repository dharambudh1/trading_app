import 'package:material_ui/material_ui.dart';

/// Smooth Robinhood/Apple-Stocks-style vertical odometer spinner for live numbers.
///
/// Uses a single [AnimationController] per label instead of per-digit tickers,
/// applies an anti-strobe re-target cooldown under high-frequency streams, and
/// preserves full-string `find.text(...)` matching and single-node screen-reader
/// semantics via an invisible [Opacity] anchor over [ExcludeSemantics] reels.
class OdometerText extends StatefulWidget {
  const OdometerText({
    super.key,
    required this.text,
    required this.style,
    this.highlightedStyle,
    this.highlightStartIndex,
    this.rollUp = true,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 280),
  });

  final String text;
  final TextStyle style;
  final TextStyle? highlightedStyle;
  final int? highlightStartIndex;
  final bool rollUp;
  final bool enabled;
  final Duration duration;

  @override
  State<OdometerText> createState() => _OdometerTextState();
}

class _OdometerTextState extends State<OdometerText>
    with SingleTickerProviderStateMixin {
  static const double _retargetThreshold = 0.7;

  late final AnimationController _rollController;
  late String _fromText;
  late String _toText;
  late bool _rollUp;

  @override
  void initState() {
    super.initState();
    _rollController = AnimationController(vsync: this, duration: widget.duration);
    _fromText = widget.text;
    _toText = widget.text;
    _rollUp = widget.rollUp;
  }

  @override
  void didUpdateWidget(covariant OdometerText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _rollController.duration = widget.duration;
    }

    if (!widget.enabled) {
      _fromText = widget.text;
      _toText = widget.text;
      if (_rollController.isAnimating || _rollController.value != 0) {
        _rollController.reset();
      }
      return;
    }

    if (oldWidget.text == widget.text) return;

    _rollUp = widget.rollUp;
    if (_rollController.isAnimating &&
        _rollController.value < _retargetThreshold) {
      // Update destination seamlessly in flight rather than restarting every tick.
      _toText = widget.text;
    } else {
      _fromText = _toText;
      _toText = widget.text;
      _rollController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _rollController.dispose();
    super.dispose();
  }

  bool _isDigit(String ch) {
    if (ch.length != 1) return false;
    final code = ch.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  TextStyle _styleForIndex(int index) {
    final hl = widget.highlightedStyle;
    final start = widget.highlightStartIndex;
    if (hl != null && start != null && index >= start) {
      return hl;
    }
    return widget.style;
  }

  Widget _buildPlainRichText(String value) {
    final hl = widget.highlightedStyle;
    final start = widget.highlightStartIndex;
    if (hl == null || start == null || start >= value.length) {
      return Text(value, style: widget.style, maxLines: 1, softWrap: false);
    }
    final clamped = start.clamp(0, value.length);
    final prefix = value.substring(0, clamped);
    final tail = value.substring(clamped);
    return Text.rich(
      TextSpan(
        style: widget.style,
        children: [
          if (prefix.isNotEmpty) TextSpan(text: prefix),
          if (tail.isNotEmpty) TextSpan(text: tail, style: hl),
        ],
      ),
      maxLines: 1,
      softWrap: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return _buildPlainRichText(widget.text);
    }

    return AnimatedBuilder(
      animation: _rollController,
      builder: (context, _) {
        final isRolling = _rollController.isAnimating && _fromText != _toText;
        if (!isRolling) {
          return _buildPlainRichText(_toText);
        }

        final t = Curves.easeOutCubic.transform(_rollController.value);
        final lengthOffset = _fromText.length - _toText.length;

        return Stack(
          alignment: Alignment.centerLeft,
          children: [
            ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < _toText.length; i++)
                    _buildCharSlot(
                      char: _toText[i],
                      fromChar: (i + lengthOffset >= 0 &&
                              i + lengthOffset < _fromText.length)
                          ? _fromText[i + lengthOffset]
                          : null,
                      style: _styleForIndex(i),
                      t: t,
                    ),
                ],
              ),
            ),
            // Keeps exact single-string semantics and find.text(...) test discovery
            // with zero paint cost (RenderOpacity short-circuits alpha == 0).
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0,
                  alwaysIncludeSemantics: true,
                  child: Text(
                    _toText,
                    style: widget.style,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCharSlot({
    required String char,
    required String? fromChar,
    required TextStyle style,
    required double t,
  }) {
    if (fromChar == char || !_isDigit(char)) {
      return Text(char, style: style, maxLines: 1, softWrap: false);
    }

    final sign = _rollUp ? 1.0 : -1.0;
    final incomingOffset = Offset(0, sign * (1.0 - t));
    final outgoingOffset = Offset(0, -sign * t);
    final incomingOpacity = t.clamp(0.0, 1.0);
    final outgoingOpacity = (1.0 - t).clamp(0.0, 1.0);

    return ClipRect(
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (fromChar != null && _isDigit(fromChar))
            FractionalTranslation(
              translation: outgoingOffset,
              child: Opacity(
                opacity: outgoingOpacity,
                child: Text(
                  fromChar,
                  style: style,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          FractionalTranslation(
            translation: incomingOffset,
            child: Opacity(
              opacity: incomingOpacity,
              child: Text(
                char,
                style: style,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
