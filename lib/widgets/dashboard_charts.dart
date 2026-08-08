import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/attendance_model.dart';

class SubmissionTrendChart extends StatelessWidget {
  const SubmissionTrendChart({super.key});

  static const List<double> _demoValues = <double>[6, 9, 8, 14, 12, 18, 21];
  static const List<String> _labels = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Submission activity',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Last 7 days',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '21',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                Text('total', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 150,
              width: double.infinity,
              child: CustomPaint(
                painter: _SubmissionTrendPainter(
                  values: _demoValues,
                  labels: _labels,
                  lineColor: colors.primary,
                  gridColor: colors.outlineVariant,
                  labelColor: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmissionTrendPainter extends CustomPainter {
  const _SubmissionTrendPainter({
    required this.values,
    required this.labels,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double chartTop = 8;
    const double chartBottom = 124;
    const double left = 32;
    const double right = 8;
    final double width = size.width - left - right;
    final double height = chartBottom - chartTop;
    final double maxValue = values.reduce(math.max);
    final Paint gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (int index = 0; index < 4; index++) {
      final double y = chartTop + height * index / 3;
      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    final List<String> yLabels = <String>[
      '0',
      '${(maxValue / 2).round()}',
      '${maxValue.round()}',
    ];
    for (int index = 0; index < yLabels.length; index++) {
      final TextPainter axisLabel = TextPainter(
        text: TextSpan(
          text: yLabels[index],
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final double y = chartBottom - height * index / 2 - axisLabel.height / 2;
      axisLabel.paint(canvas, Offset(0, y));
    }

    final List<Offset> points = <Offset>[];
    for (int index = 0; index < values.length; index++) {
      final double x = left + width * index / (values.length - 1);
      final double y = chartBottom - (values[index] / maxValue) * height;
      points.add(Offset(x, y));
    }
    final Path linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int index = 1; index < points.length; index++) {
      final Offset previous = points[index - 1];
      final Offset current = points[index];
      final double midpoint = (previous.dx + current.dx) / 2;
      linePath.cubicTo(
        midpoint,
        previous.dy,
        midpoint,
        current.dy,
        current.dx,
        current.dy,
      );
    }
    final Path fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, chartBottom)
      ..lineTo(points.first.dx, chartBottom)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            lineColor.withValues(alpha: 0.18),
            lineColor.withValues(alpha: 0.01),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(left, chartTop, width, height)),
    );
    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final Paint pointPaint = Paint()..color = lineColor;
    for (int index = 0; index < points.length; index++) {
      final Offset point = points[index];
      canvas.drawCircle(point, 4, pointPaint);
      canvas.drawCircle(point, 2, Paint()..color = Colors.white);
      final TextPainter valueLabel = TextPainter(
        text: TextSpan(
          text: values[index].round().toString(),
          style: TextStyle(
            color: lineColor,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final double valueX = point.dx - valueLabel.width / 2;
      final double valueY = math.max(0, point.dy - valueLabel.height - 7);
      valueLabel.paint(canvas, Offset(valueX, valueY));
    }

    for (int index = 0; index < labels.length; index++) {
      final TextPainter label = TextPainter(
        text: TextSpan(
          text: labels[index],
          style: TextStyle(
            color: labelColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final double x =
          left + width * index / (labels.length - 1) - label.width / 2;
      label.paint(canvas, Offset(x, chartBottom + 12));
    }
  }

  @override
  bool shouldRepaint(covariant _SubmissionTrendPainter oldDelegate) => false;
}

class AttendanceDonutChart extends StatelessWidget {
  const AttendanceDonutChart({required this.attendance, super.key});

  final AttendanceModel attendance;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double present = attendance.percentage;
    final double absent = 100 - present;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            SizedBox(
              height: 138,
              width: 138,
              child: CustomPaint(
                painter: _AttendanceDonutPainter(
                  present: present,
                  presentColor: colors.primary,
                  absentColor: colors.surfaceContainerHighest,
                  textColor: colors.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Attendance health',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'This term',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 18),
                  _LegendRow(
                    color: colors.primary,
                    label: 'Present',
                    value: '${present.toStringAsFixed(0)}%',
                  ),
                  const SizedBox(height: 10),
                  _LegendRow(
                    color: colors.surfaceContainerHighest,
                    label: 'Absent',
                    value: '${absent.toStringAsFixed(0)}%',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Text(value, style: Theme.of(context).textTheme.labelLarge),
      ],
    );
  }
}

class _AttendanceDonutPainter extends CustomPainter {
  const _AttendanceDonutPainter({
    required this.present,
    required this.presentColor,
    required this.absentColor,
    required this.textColor,
  });

  final double present;
  final Color presentColor;
  final Color absentColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = math.min(size.width, size.height) / 2 - 12;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final Paint track = Paint()
      ..color = absentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    final Paint progress = Paint()
      ..color = presentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, track);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * present / 100,
      false,
      progress,
    );
    final TextPainter text = TextPainter(
      text: TextSpan(
        text: '${present.toStringAsFixed(0)}%',
        style: TextStyle(
          color: textColor,
          fontSize: 23,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
  }

  @override
  bool shouldRepaint(covariant _AttendanceDonutPainter oldDelegate) =>
      oldDelegate.present != present;
}
