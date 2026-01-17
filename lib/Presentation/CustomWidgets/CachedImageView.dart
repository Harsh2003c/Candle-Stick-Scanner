import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class CachedImageView extends StatefulWidget {
  final String imgUrl;
  final double? height;
  final double? width;
  final double? loadingSize;
  final Widget? loadingWidget;
  final Widget? errorWidget;
  final BoxFit? fit;
  final BorderRadius? borderRadius;

  const CachedImageView({
    super.key,
    required this.imgUrl,
    this.loadingWidget,
    this.errorWidget,
    this.height = 26,
    this.width,
    this.loadingSize,
    this.fit,
    this.borderRadius,
  });

  @override
  State<CachedImageView> createState() => _CachedImageViewState();
}

class _CachedImageViewState extends State<CachedImageView> {
  ValueNotifier<bool> isLoading = ValueNotifier(true);
  File? imgFile;

  bool get isSvg => widget.imgUrl.toLowerCase().endsWith('.svg');

  @override
  void initState() {
    super.initState();
    if (!isSvg && Constant.isCachedImage) {
      loadImageFromCache();
    } else {
      isLoading.value = false; // No caching for SVGs
    }
  }

  Future<void> loadImageFromCache() async {
    imgFile = await AppController.fetchCachedImg(imgUrl: widget.imgUrl);
    isLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    if (isSvg) {
      return svgImage();
    } else if (Constant.isCachedImage) {
      return cachedImage();
    } else {
      return networkImage();
    }
  }

  Widget svgImage() {
    final isNetwork = widget.imgUrl.startsWith('http') || widget.imgUrl.startsWith('https');

    if (isNetwork) {
      return SvgPicture.network(
        widget.imgUrl,
        height: widget.height,
        width: widget.width,
        fit: widget.fit ?? BoxFit.contain,
        placeholderBuilder: (context) => loadingWidget(),
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          color: AppColor.appBgColor,
          borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
        ),
        child: SvgPicture.asset(
          widget.imgUrl,
          height: widget.height,
          width: widget.width,
          fit: widget.fit ?? BoxFit.contain,
        ),
      );
    }
  }

  Widget cachedImage() {
    return ValueListenableBuilder(
      valueListenable: isLoading,
      builder: (context, value, child) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: isLoading.value ? loadingWidget() : imageWidget(),
        );
      },
    );
  }

  Widget loadingWidget() {
    return Center(
      child: widget.loadingWidget ??
          SizedBox(
            width: widget.loadingSize,
            height: widget.loadingSize,
            child: SharedWidgets.commonCircularIndicator(strokeWidth: 1),
          ),
    );
  }

  Widget imageWidget() {
    if (imgFile != null) {
      return Image.file(
        imgFile!,
        height: widget.height,
        width: widget.width,
        fit: widget.fit ?? BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return widget.errorWidget ?? const Center(child: Icon(Icons.error_outline));
        },
      );
    } else {
      return networkImage();
    }
  }

  Widget networkImage() {
    return CachedNetworkImage(
      imageUrl: widget.imgUrl,
      height: widget.height,
      width: widget.width,
      fit: widget.fit ?? BoxFit.contain,
      placeholder: (context, url) => loadingWidget(),
      errorWidget: (context, error, stackTrace) {
        return widget.errorWidget ??
            const Center(child: Icon(Icons.error_outline));
      },
    );
  }
}