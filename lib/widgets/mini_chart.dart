import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MiniChartView extends StatelessWidget {
  final List<double> dataPoints;
  final bool isPositive;

  const MiniChartView({
    super.key,
    required this.dataPoints,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    if (dataPoints.length < 2) {
      return const SizedBox.shrink();
    }
    final app = context.appColors;
    return CustomPaint(
      painter: _MiniChartPainter(
        dataPoints: dataPoints,
        lineColor: isPositive ? app.positive : app.negative,
      ),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  final List<double> dataPoints;
  final Color lineColor;

  _MiniChartPainter({required this.dataPoints, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.length < 2) return;

    final minVal = dataPoints.reduce(math.min);
    final maxVal = dataPoints.reduce(math.max);
    final range = math.max(maxVal - minVal, 0.0001);

    final stepX = size.width / (dataPoints.length - 1);
    const padding = 4.0;
    final effectiveHeight = math.max(size.height - padding * 2, 1.0);

    final points = <Offset>[];
    for (int i = 0; i < dataPoints.length; i++) {
      final norm = (dataPoints[i] - minVal) / range;
      final y = padding + effectiveHeight * (1.0 - norm);
      points.add(Offset(i * stepX, y));
    }

    final fillPath = Path()..moveTo(0, size.height);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          lineColor.withValues(alpha: 0.28),
          lineColor.withValues(alpha: 0.02),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final strokePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      strokePath.lineTo(points[i].dx, points[i].dy);
    }

    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(strokePath, strokePaint);

    final dotPaint = Paint()..color = lineColor;
    canvas.drawCircle(points.last, 3.0, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _MiniChartPainter oldDelegate) =>
      oldDelegate.dataPoints != dataPoints || oldDelegate.lineColor != lineColor;
}
