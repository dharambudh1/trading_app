import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Vector CustomPainter drawing 021 Trade's signature 7 symmetric golden
/// candlesticks in a diamond silhouette, crisp at any DPI in Dark or Light mode.
class Zero21CandleMark extends StatelessWidget {
  const Zero21CandleMark({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  // Renders the 7-candlestick diamond mark tinted in 021 Trade signature gold.
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _Zero21CandlePainter(color: color ?? context.palette.gold),
      ),
    );
  }
}

class _Zero21CandlePainter extends CustomPainter {
  const _Zero21CandlePainter({required this.color});

  final Color color;

  @override
  // Paints seven proportional candlestick wicks and bodies matching 021.trade.
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final wickPaint = Paint()
      ..color = color
      ..strokeWidth = (w * 0.042).clamp(0.8, 2.2)
      ..strokeCap = StrokeCap.round;

    // Normalized [centerY, wickHalf, bodyHalf] matching the 021 Trade brand emblem.
    const specs = <(double, double, double)>[
      (0.50, 0.16, 0.09),
      (0.50, 0.27, 0.16),
      (0.50, 0.38, 0.23),
      (0.49, 0.47, 0.30),
      (0.50, 0.38, 0.23),
      (0.50, 0.27, 0.16),
      (0.50, 0.16, 0.09),
    ];

    final stepX = w / 7.2;
    final candleWidth = (stepX * 0.56).clamp(1.6, 8.0);
    final startX = (w - stepX * 6) / 2;

    for (var i = 0; i < specs.length; i++) {
      final (cyRatio, wickHalfRatio, bodyHalfRatio) = specs[i];
      final cx = startX + i * stepX;
      final cy = h * cyRatio;

      canvas.drawLine(
        Offset(cx, cy - h * wickHalfRatio),
        Offset(cx, cy + h * wickHalfRatio),
        wickPaint,
      );

      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: candleWidth,
        height: h * bodyHalfRatio * 2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(candleWidth * 0.18)),
        bodyPaint,
      );
    }
  }

  @override
  // Repaints only when the candle color changes between themes.
  bool shouldRepaint(covariant _Zero21CandlePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Full bundled 021 Trade PNG emblem automatically adapting to Dark/Light theme.
class Zero21LogoAsset extends StatelessWidget {
  const Zero21LogoAsset({super.key, this.size = 64});

  final double size;

  @override
  // Displays the crisp dark or light official 021 Trade brand logo asset.
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      isDark
          ? 'assets/branding/021_logo_dark.png'
          : 'assets/branding/021_logo_light.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

/// Compact pill showing "021 TRADE" with the gold candlestick mark in AppBars.
class Zero21BrandPill extends StatelessWidget {
  const Zero21BrandPill({super.key});

  @override
  // Renders a minimalist gold-trimmed 021.trade badge without clutter.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: palette.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: palette.gold.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Zero21CandleMark(size: 15),
          const SizedBox(width: 5),
          Text(
            '021',
            style: AppTheme.monoStyle(
              context,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: palette.gold,
            ),
          ),
        ],
      ),
    );
  }
}
