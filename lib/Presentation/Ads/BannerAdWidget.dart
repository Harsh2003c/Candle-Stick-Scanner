import 'package:css_flutter/Blocs/Ads/ad_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BannerAdWidget extends StatefulWidget {

  const BannerAdWidget({
    super.key,
    this.bannerAdSize,
    this.isActive = true,
  });

  final BannerAdSize? bannerAdSize;
  // TODO: Flag to control ad visibility from API
  final bool isActive;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {

  final AdBloc adBloc = getIt.get<AdBloc>();

  // late AnimationController _controller;
  // late Animation<double> _scaleAnimation;
  // late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

   /* _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );*/

    if (!Constant.isAdBlocked && widget.isActive) {
    adBloc.add(LoadAdEvent(
      adUnitId: AdService.bannerAdUnitId,
      bannerAdSize: widget.bannerAdSize ?? BannerAdSize.small,
    ));
    }
  }

  @override
  void dispose() {
    // _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<AdBloc, AdState>(
      bloc: adBloc,
      builder: (context, state) {
        // If ads are blocked, return an empty widget
        if (Constant.isAdBlocked) {
          return const SizedBox.shrink();
        }
        if (!widget.isActive) {
          return const SizedBox.shrink();
        }
        if (state is AdLoading) {
          return const SizedBox();
        } else if (state is AdLoaded) {
          // _controller.forward();
          return Center(
            child: RepaintBoundary(
              child: SizedBox(
                width: state.bannerAd.size.width.toDouble(),
                height: state.bannerAd.size.height.toDouble(),
                child: AdWidget(ad: state.bannerAd),
              ),
            ),
          );
        } else if (state is AdLoadingFailed) {
          // return placeHolder();
          return const SizedBox();
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget placeHolder() {
    return SizedBox(
      height: 60,
      width: Get.width,
      child: Container(
        color: AppColor.white,
        child: Center(
            child: SharedWidgets.textRegular(
              text: 'Ad Widget',
              textColor: AppColor.black
            )
        ),
      ),
    );
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}