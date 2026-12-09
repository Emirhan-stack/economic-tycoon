import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AdvancedChartView extends StatefulWidget {
  final List<double> dataPoints;
  final bool isPositive;
  final String assetName;

  const AdvancedChartView({
    super.key,
    required this.dataPoints,
    required this.isPositive,
    this.assetName = '',
  });

  @override
  State<AdvancedChartView> createState() => _AdvancedChartViewState();
}

class _AdvancedChartViewState extends State<AdvancedChartView> {
  double? _dragX;
  String _selectedTimeframe = '1G';

  List<double> get _slicedPoints {
    final pts = widget.dataPoints;
    if (pts.isEmpty) return pts;
    final limit = switch (_selectedTimeframe) {
      '1G' => 12,
      '1H' => 30,
      '1A' => 60,
      _ => pts.length,
    };
    if (pts.length <= limit) return pts;
    return pts.sublist(pts.length - limit);
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;
    final points = _slicedPoints;
    final isSlicePositive = points.length >= 2
        ? points.last >= points.first
        : widget.isPositive;
    final chartColor = isSlicePositive ? app.positive : app.negative;

    final minVal = points.isNotEmpty ? points.reduce(math.min) : 0.0;
    final maxVal = points.isNotEmpty ? points.reduce(math.max) : 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _dragX != null && points.length > 1
                  ? _buildHoveredInfo(cs, chartColor, points)
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_downward_rounded,
                              size: 12, color: cs.onSurfaceVariant),
                          const SizedBox(width: 2),
                          Text(
                            Formatters.formatPrice(minVal),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(Icons.arrow_upward_rounded,
                              size: 12, color: cs.onSurfaceVariant),
                          const SizedBox(width: 2),
                          Text(
                            Formatters.formatPrice(maxVal),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: ['1G', '1H', '1A', 'TÜM'].map((tf) {
                  final selected = _selectedTimeframe == tf;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedTimeframe = tf;
                      _dragX = null;
                    }),
                    child: Container(
                      margin: const EdgeInsets.only(left: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(
                        color: selected
                            ? chartColor.withValues(alpha: 0.14)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        tf,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: selected ? chartColor : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 76,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragDown: (d) =>
                    setState(() => _dragX = d.localPosition.dx),
                onHorizontalDragUpdate: (d) =>
                    setState(() => _dragX = d.localPosition.dx),
                onHorizontalDragEnd: (_) => setState(() => _dragX = null),
                onTapUp: (_) => setState(() => _dragX = null),
                child: CustomPaint(
                  size: Size(constraints.maxWidth, 76),
                  painter: _AdvancedChartPainter(
                    dataPoints: points,
                    chartColor: chartColor,
                    gridColor: cs.outlineVariant.withValues(alpha: 0.65),
                    dotOutlineColor: cs.surface,
                    dragX: _dragX,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHoveredInfo(
      ColorScheme cs, Color chartColor, List<double> points) {
    final width = context.size?.width ?? 300.0;
    final ratio = (_dragX! / math.max(width, 1.0)).clamp(0.0, 1.0);
    final idx =
        (ratio * (points.length - 1)).round().clamp(0, points.length - 1);
    final price = points[idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'İNCELENEN DEĞER',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: cs.onSurfaceVariant,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            Formatters.formatPrice(price),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: chartColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _AdvancedChartPainter extends CustomPainter {
  final List<double> dataPoints;
  final Color chartColor;
  final Color gridColor;
  final Color dotOutlineColor;
  final double? dragX;

  _AdvancedChartPainter({
    required this.dataPoints,
    required this.chartColor,
    required this.gridColor,
    required this.dotOutlineColor,
    required this.dragX,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    canvas.drawLine(Offset.zero, Offset(size.width, 0), gridPaint);
    canvas.drawLine(Offset(0, size.height / 2),
        Offset(size.width, size.height / 2), gridPaint);
    canvas.drawLine(
        Offset(0, size.height), Offset(size.width, size.height), gridPaint);

    if (dataPoints.length < 2) return;

    final minVal = dataPoints.reduce(math.min);
    final maxVal = dataPoints.reduce(math.max);
    final range = math.max(maxVal - minVal, 0.0001);
    final stepX = size.width / (dataPoints.length - 1);
    const vPad = 6.0;
    final effH = math.max(size.height - vPad * 2, 1.0);

    final points = <Offset>[];
    for (int i = 0; i < dataPoints.length; i++) {
      final norm = (dataPoints[i] - minVal) / range;
      points.add(Offset(i * stepX, vPad + effH * (1.0 - norm)));
    }

    final fillPath = Path()..moveTo(0, size.height);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath.lineTo(points.last.dx, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          chartColor.withValues(alpha: 0.28),
          chartColor.withValues(alpha: 0.06),
          Colors.transparent,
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
      ..color = chartColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(strokePath, strokePaint);

    if (dragX == null) {
      canvas.drawCircle(points.last, 3.8, Paint()..color = chartColor);
    } else {
      final clamped = dragX!.clamp(0.0, size.width);
      final idx = (clamped / stepX).round().clamp(0, points.length - 1);
      final active = points[idx];

      final guidePaint = Paint()
        ..color = chartColor.withValues(alpha: 0.5)
        ..strokeWidth = 1.2;
      canvas.drawLine(
          Offset(active.dx, 0), Offset(active.dx, size.height), guidePaint);
      canvas.drawCircle(active, 5.0, Paint()..color = chartColor);
      canvas.drawCircle(
          active,
          5.0,
          Paint()
            ..color = dotOutlineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0);
    }
  }

  @override
  bool shouldRepaint(covariant _AdvancedChartPainter oldDelegate) =>
      oldDelegate.dataPoints != dataPoints ||
      oldDelegate.chartColor != chartColor ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.dotOutlineColor != dotOutlineColor ||
      oldDelegate.dragX != dragX;
}
