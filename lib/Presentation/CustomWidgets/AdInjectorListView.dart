import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter/material.dart';

class AdInjectorListView<T> extends StatefulWidget {
  final ScrollController? controller;
  final List<T> dataList;
  final int adInterval;
  final Widget Function() adBuilder;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Widget? separator;
  final void Function(T item, int index)? onItemTap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final bool hideLastAd;
  final bool isShowAdAfterFirstItem;
  final Widget? loadMoreWidget;

  // NEW: load more props
  final bool enableLoadMore;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;

  const AdInjectorListView({
    super.key,
    required this.dataList,
    required this.adInterval,
    required this.adBuilder,
    required this.itemBuilder,
    this.controller,
    this.separator,
    this.onItemTap,
    this.physics,
    this.padding,
    this.shrinkWrap = false,
    this.hideLastAd = false,
    this.enableLoadMore = false,
    this.isShowAdAfterFirstItem = true,
    this.onLoadMore,
    this.loadMoreWidget,
    this.isLoadingMore = false,
  });

  @override
  State<AdInjectorListView<T>> createState() => _AdInjectorListViewState<T>();
}

class _AdInjectorListViewState<T> extends State<AdInjectorListView<T>> {
  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_scrollListener);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_scrollListener);
    super.dispose();
  }

  void _scrollListener() {
    if (!widget.enableLoadMore || widget.onLoadMore == null) return;

    if (widget.controller!.position.pixels >= widget.controller!.position.maxScrollExtent) {
      // triggered when user reaches near bottom
      widget.onLoadMore?.call();
    }
  }

  bool _isAdIndex(int index) {
    if (widget.adInterval <= 0) return false;

    if (widget.isShowAdAfterFirstItem) {
      // First ad after first item
      if (index == 1) return true;

      // Thereafter every (adInterval + 1)
      return index > 1 && ((index - 1) % (widget.adInterval + 1) == 0);
    }

    return index >= widget.adInterval &&
        (index - widget.adInterval) % (widget.adInterval + 1) == 0;
  }

  int _getDataIndex(int index) {
    if (_isAdIndex(index)) return -1;

    int adCountBefore = 0;

    if (widget.isShowAdAfterFirstItem) {
      if (index > 1) {
        adCountBefore = 1 + ((index - 1) ~/ (widget.adInterval + 1));
      }
    } else {
      adCountBefore = (index ~/ (widget.adInterval + 1));
    }

    return index - adCountBefore;
  }

  int _getTotalItemCount() {
    if (widget.dataList.isEmpty) return 0;

    int adCount = 0;

    if (widget.isShowAdAfterFirstItem) {
      adCount = 1; // first ad at index 1
      if (widget.dataList.length > 1) {
        adCount += ((widget.dataList.length - 1) ~/ widget.adInterval);
      }
    } else {
      adCount = (widget.dataList.length ~/ widget.adInterval);
    }

    int total = widget.dataList.length + adCount;

    if (widget.hideLastAd && total > 0 && _isAdIndex(total - 1)) {
      total -= 1;
    }

    if (widget.enableLoadMore) {
      total += 1;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: widget.controller,
      padding: widget.padding,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      addAutomaticKeepAlives: true,
      itemCount: _getTotalItemCount(),
      separatorBuilder: (context, index) =>
      widget.separator ?? const SizedBox.shrink(),
      itemBuilder: (context, index) {
        // loader as last item
        if (widget.enableLoadMore && index == _getTotalItemCount() - 1) {
          return widget.isLoadingMore
              ? Center(child: widget.loadMoreWidget ?? SharedWidgets.commonCircularIndicator())
              : const SizedBox.shrink();
        }

        if (_isAdIndex(index)) {
          return widget.adBuilder();
        }

        final dataIndex = _getDataIndex(index);
        if (dataIndex >= widget.dataList.length) return const SizedBox.shrink();
        final item = widget.dataList[dataIndex];

        return GestureDetector(
          onTap: () => widget.onItemTap?.call(item, index),
          child: widget.itemBuilder(context, item, dataIndex),
        );
      },
    );
  }
}