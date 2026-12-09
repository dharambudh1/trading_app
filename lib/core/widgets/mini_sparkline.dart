import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Lightweight [CustomPainter] sparkline showing recent tick trajectory.
class MiniSparkline extends StatelessWidget {
  const MiniSparkline({
    super.key,
    required this.pointsPaise,
    required this.color,
    this.width = 46,
    this.height = 24,
  });

  final List<int> pointsPaise;
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _SparklinePainter(
            points: pointsPaise,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.points,
    required this.color,
  });

  final List<int> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    var minVal = points.first;
    var maxVal = points.first;
    for (final p in points) {
      if (p < minVal) minVal = p;
      if (p > maxVal) maxVal = p;
    }

    final span = math.max(1, maxVal - minVal);
    final padY = 2.0;
    final drawH = math.max(1.0, size.height - padY * 2);
    final dx = size.width / (points.length - 1);

    final path = Path();
    final fillPath = Path();

    Offset? lastPoint;
    for (var i = 0; i < points.length; i++) {
      final x = i * dx;
      final norm = (points[i] - minVal) / span;
      final y = size.height - padY - (norm * drawH);
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
      lastPoint = Offset(x, y);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.25),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);

    if (lastPoint != null) {
      final dotPaint = Paint()..color = color;
      canvas.drawCircle(lastPoint, 2.3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    if (oldDelegate.color != color) return true;
    if (oldDelegate.points.length != points.length) return true;
    for (var i = 0; i < points.length; i++) {
      if (oldDelegate.points[i] != points[i]) return true;
    }
    return false;
  }
}
