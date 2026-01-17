import 'package:css_flutter/Utils/InjectPackageName.dart';

class CustomDotIndicator extends StatefulWidget {
  final int itemCount;
  final int visibleDotCount;
  final int currentIndex;
  final double dotSize;
  final double selectedDotSize;
  final double spacing;
  final Color color;
  final Color selectedColor;
  final Color thresholdColor;

  const CustomDotIndicator({
    super.key,
    required this.itemCount,
    required this.currentIndex,
    this.visibleDotCount = 5,
    this.dotSize = 6,
    this.selectedDotSize = 14,
    this.spacing = 6,
    this.color = Colors.grey,
    this.selectedColor = Colors.white,
    this.thresholdColor = Colors.grey,
  });

  @override
  State<CustomDotIndicator> createState() => _CustomDotIndicatorState();
}

class _CustomDotIndicatorState extends State<CustomDotIndicator> {

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  List<Widget> _buildDots() {
    final itemCount = widget.itemCount;
    final visible = widget.visibleDotCount;

    if (itemCount <= visible) {
      return List.generate(itemCount, (index) {
        final isSelected = index == widget.currentIndex;
        return _dot(isSelected);
      });
    }

    final half = visible ~/ 2;
    int start = widget.currentIndex - half;
    int end = widget.currentIndex + half;

    if (start < 0) {
      end += -start;
      start = 0;
    }

    if (end >= itemCount) {
      start -= (end - itemCount + 1);
      end = itemCount - 1;
      if (start < 0) start = 0;
    }

    final List<Widget> dots = [];

    // Show leading threshold dot
    if (start > 0) {
      dots.add(_dot(false, isThreshold: true));
    }

    for (int i = start; i <= end; i++) {
      final isSelected = i == widget.currentIndex;
      dots.add(_dot(isSelected));
    }

    // Show trailing threshold dot
    if (end < itemCount - 1) {
      dots.add(_dot(false, isThreshold: true));
    }

    return dots;
  }

  Widget _dot(bool isSelected, {bool isThreshold = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: EdgeInsets.symmetric(horizontal: widget.spacing / 2.5),
      width: isThreshold
          ? widget.dotSize * 0.6
          : (isSelected ? widget.selectedDotSize : widget.dotSize),
      height: 6,
      decoration: BoxDecoration(
        color: isThreshold
            ? widget.thresholdColor.withOpacity(0.3)
            : (isSelected ? widget.selectedColor : Colors.transparent),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.white)
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dots = _buildDots();

    return SizedBox(
      height: 10,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: dots,
      ),
    );
  }
}