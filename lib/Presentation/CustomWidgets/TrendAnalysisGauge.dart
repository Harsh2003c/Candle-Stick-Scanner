import 'dart:math';

import 'package:css_flutter/Utils/InjectPackageName.dart';

class TrendAnalysisGauge extends StatefulWidget {
  final String trend;

  const TrendAnalysisGauge({
    super.key,
    required this.trend,
  });

  @override
  State<TrendAnalysisGauge> createState() => _TrendAnalysisGaugeState();
}

class _TrendAnalysisGaugeState extends State<TrendAnalysisGauge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    final double initialValue = _getValueFromLabel(widget.trend);
    _animation = Tween<double>(begin: 0.0, end: initialValue)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.decelerate))
      ..addListener(() {
        setState(() {});
      });

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant TrendAnalysisGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trend != widget.trend) {
      final newValue = _getValueFromLabel(widget.trend);
      _animation = Tween<double>(begin: _animation.value, end: newValue)
          .animate(CurvedAnimation(parent: _controller, curve: Curves.decelerate));
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 50),
        AnimatedOpacity(
          opacity: 1,
          duration: const Duration(milliseconds: 600),
          child: CustomPaint(
            size: Size(Get.width * 0.49, 100),
            painter: _GaugePainter(_animation.value, widget.trend),
          ),
        ),
        const SizedBox(height: 15),
        SharedWidgets.textSemiBold(
          text: widget.trend,
          textSize: 18
        ),
      ],
    );
  }

  double _getValueFromLabel(String label) {
    const labels = ['Strong Sell', 'Sell', 'Neutral', 'Buy', 'Strong Buy'];
    final index = labels.indexOf(label);
    if (index == -1) return 0.5; // default to 'Neutral' if label not found
    return index / (labels.length - 1); // Normalize to 0.0–1.0
  }

}

class _GaugePainter extends CustomPainter {
  final double value;
  final String trend;

  _GaugePainter(
    this.value,
    this.trend,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final gradient = SweepGradient(
      startAngle: pi,
      endAngle: 2 * pi,
      colors: const [
        Colors.red,
        Colors.orange,
        Colors.yellow,
        Colors.green,
        Colors.green,
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;

    canvas.drawArc(rect, pi, pi, false, paint);

    final circleRadius = 6.0;
    final circlePaint = Paint()..color = Colors.white;
    canvas.drawCircle(center, circleRadius, circlePaint);

    // Draw Needle
    final needleAngle = pi + value * pi;
    final needleLength = radius - 30;
    final tip = Offset(
      center.dx + cos(needleAngle) * needleLength,
      center.dy + sin(needleAngle) * needleLength,
    );
    final baseLeft = Offset(
      center.dx + cos(needleAngle - pi / 2) * 4,
      center.dy + sin(needleAngle - pi / 2) * 4,
    );
    final baseRight = Offset(
      center.dx + cos(needleAngle + pi / 2) * 4,
      center.dy + sin(needleAngle + pi / 2) * 4,
    );
    final needlePath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(baseLeft.dx, baseLeft.dy)
      ..lineTo(baseRight.dx, baseRight.dy)
      ..close();

    final needlePaint = Paint()..color = Colors.white;
    canvas.drawPath(needlePath, needlePaint);

    // Draw text labels
    final labels = ['Strong Sell', 'Sell', 'Neutral', 'Buy', 'Strong Buy'];
    for (int i = 0; i < labels.length; i++) {
      final labelAngle = pi + (pi * i / (labels.length - 1));
      final labelRadius = radius + ((i == 0 || i == 4) ? 50 : 30);

      final labelOffset = Offset(
        center.dx + labelRadius * cos(labelAngle),
        center.dy + labelRadius * sin(labelAngle) - (i == 0 || i == 4 ? 10 : 0), // 👈 push top labels slightly up
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: SharedWidgets.textStyleRegular(
            textSize: (labels[i].toLowerCase() == trend.toLowerCase()) ? 15 : 14,
            textColor: (labels[i].toLowerCase() == trend.toLowerCase()) ? AppColor.white : AppColor.textGray
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(labelOffset.dx - textPainter.width / 2,
          labelOffset.dy - textPainter.height / 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}