import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';

/// Draws progress towards a goal. The fill stops at 100%; the label does not.
class ProgressGraphic extends StatelessWidget {
  const ProgressGraphic({
    super.key,
    required this.type,
    required this.raised,
    required this.goal,
  });

  final ChartType type;
  final double raised;
  final double goal;

  @override
  Widget build(BuildContext context) {
    final ratio = goal > 0 ? raised / goal : 0.0;
    final percent = percentLabel(raised, goal);
    return Semantics(
      label: '$percent of the goal reached',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: ratio.clamp(0.0, 1.0)),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => LayoutBuilder(
          builder: (context, box) {
            final side = math.min(box.maxWidth, box.maxHeight);
            final label = Text(
              percent,
              style: TextStyle(
                fontSize: side * .17,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            );
            if (type == ChartType.thermometer) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomPaint(
                    size: Size(side * .38, side),
                    painter: _ThermometerPainter(value),
                  ),
                  SizedBox(width: side * .06),
                  label,
                ],
              );
            }
            return Center(
              child: SizedBox.square(
                dimension: side,
                child: CustomPaint(
                  painter: _ArcPainter(value, gauge: type == ChartType.gauge),
                  child: Center(child: label),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Rounds down so that 99.96% is never announced as 100%.
String percentLabel(double raised, double goal) {
  if (goal <= 0) return '0%';
  final tenths = (raised / goal * 1000 + 1e-9).floor();
  return tenths % 10 == 0
      ? '${tenths ~/ 10}%'
      : '${(tenths / 10).toStringAsFixed(1)}%';
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.value, {required this.gauge});
  final double value;
  final bool gauge;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * .11;
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final start = gauge ? math.pi * .75 : -math.pi / 2;
    final sweep = gauge ? math.pi * 1.5 : math.pi * 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, paint..color = AppColors.track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        start,
        sweep * value,
        false,
        paint..color = AppColors.progress,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.value != value || old.gauge != gauge;
}

class _ThermometerPainter extends CustomPainter {
  _ThermometerPainter(this.value);
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final bulb = size.width * .42;
    final center = Offset(size.width / 2, size.height - bulb);
    final tube = size.width * .38;
    final track = Paint()..color = AppColors.track;
    final fill = Paint()..color = AppColors.progress;
    RRect column(double top, double width) => RRect.fromLTRBR(
      center.dx - width / 2,
      top,
      center.dx + width / 2,
      center.dy,
      Radius.circular(width / 2),
    );

    canvas.drawRRect(column(0, tube), track);
    canvas.drawCircle(center, bulb, track);
    canvas.drawCircle(center, bulb * .78, fill);

    final inner = tube * .56;
    final inset = (tube - inner) / 2;
    final bottom = center.dy - bulb * .78;
    canvas.drawRRect(column(bottom - (bottom - inset) * value, inner), fill);

    final tick = Paint()
      ..color = AppColors.muted
      ..strokeWidth = 2;
    for (var i = 0; i <= 4; i++) {
      final y = bottom - (bottom - inset) * i / 4;
      canvas.drawLine(
        Offset(center.dx + tube * .65, y),
        Offset(center.dx + tube * .95, y),
        tick,
      );
    }
  }

  @override
  bool shouldRepaint(_ThermometerPainter old) => old.value != value;
}
