import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart'; // Replace with your own imports

class PriceRangeIndicator extends StatelessWidget {
  final double minValue;
  final double maxValue;
  final double currentValue;
  final String? leftTitle;
  final String? rightTitle;
  final double leftValue;
  final double rightValue;
  final BorderRadius? barCornerRadius;
  final List<Color>? gradientColors;
  final bool isLow; // ✅ New flag to reverse direction

  static List<Color> defaultGradientColors = [
    AppColor.bearishColor,
    AppColor.bullishColor,
  ];

  const PriceRangeIndicator({
    super.key,
    required this.minValue,
    required this.maxValue,
    required this.currentValue,
    required this.leftValue,
    required this.rightValue,
    this.leftTitle,
    this.rightTitle,
    this.gradientColors,
    this.barCornerRadius,
    this.isLow = false, // default = false
  });

  @override
  Widget build(BuildContext context) {

    final double arrowIconWidth = 8;

    // normalize
    final double safeMin = minValue < maxValue ? minValue : maxValue;
    final double safeMax = maxValue > minValue ? maxValue : minValue;

    final double clampedValue = currentValue.clamp(safeMin, safeMax).toDouble() - safeMin;
    final double totalRange = (safeMax - safeMin).abs();
    final double progress = totalRange == 0 ? 0 : clampedValue / totalRange;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double arrowHalfWidth = arrowIconWidth / 2;
        // double arrowPosition = progress * constraints.maxWidth - arrowHalfWidth;

        // ✅ Reverse direction if isLow = true
        double arrowPosition = isLow
            ? (progress * constraints.maxWidth) - arrowHalfWidth
            : ((1 - progress) * constraints.maxWidth) - arrowHalfWidth;


        final double safeArrowPosition = arrowPosition.clamp(0.0, constraints.maxWidth - arrowIconWidth);

        // ✅ Flip gradient direction if isLow
        final gradient = LinearGradient(
          colors: gradientColors ?? defaultGradientColors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // LEFT
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((leftTitle ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: SharedWidgets.textMedium(
                          text: leftTitle ?? '',
                          textSize: 13,
                        ),
                      ),
                    SharedWidgets.textSemiBold(
                      text: leftValue.toStringAsFixed(2),
                      textSize: 13,
                    ),
                  ],
                ),

                // RIGHT
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if ((rightTitle ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: SharedWidgets.textMedium(
                          text: rightTitle ?? '',
                          textSize: 13,
                        ),
                      ),
                    SharedWidgets.textSemiBold(
                      text: rightValue.toStringAsFixed(2),
                      textSize: 13,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Gradient Bar
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: barCornerRadius ?? BorderRadius.circular(0),
                    gradient: gradient,
                  ),
                ),

                // Arrow
                Positioned(
                  left: isLow ? 0 : safeArrowPosition,
                  right: isLow ? safeArrowPosition : 0,
                  top: 10,
                  child: Transform(
                    // alignment: Alignment.center,
                    transform: Matrix4.identity(),
                    child: SvgPicture.asset(
                      AppIcons.icTriangle,
                      height: 6,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
