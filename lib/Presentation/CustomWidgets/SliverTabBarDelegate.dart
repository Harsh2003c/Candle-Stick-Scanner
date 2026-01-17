import 'package:css_flutter/Utils/InjectPackageName.dart';

class StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double? height;
  StickyHeaderDelegate({
    required this.child,
    this.height,
  });

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  double get _height {
    final RenderBox? renderBox = child.key != null
        ? (child.key as GlobalKey).currentContext?.findRenderObject() as RenderBox
        : null;
    return height ?? (renderBox?.size.height ?? 135);
  }

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      color: AppColor.appBgColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant StickyHeaderDelegate oldDelegate) => true;
}