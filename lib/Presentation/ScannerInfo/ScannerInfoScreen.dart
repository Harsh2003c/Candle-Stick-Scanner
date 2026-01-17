import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Presentation/CustomWidgets/CustomDotIndicator.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class ScannerInfoScreen extends StatefulWidget {

  const ScannerInfoScreen({
    super.key,
    required this.scannerData,
  });

  final Scanners scannerData;

  @override
  State<ScannerInfoScreen> createState() => _ScannerInfoScreenState();
}

class _ScannerInfoScreenState extends State<ScannerInfoScreen> {

  PageController pageController = PageController();
  ValueNotifier<int> pageIndexNotifier = ValueNotifier(0);

  bool isShowScannerInfoBottomAd = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final thumbnails = AppController.getScannerImage(scannerData: widget.scannerData);
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: CustomAppBar(
          title: widget.scannerData.scannerName ?? '',
        ),
        bottomNavigationBar: bottomAdWidget(),
        body: Padding(
          padding: AppDimensions.appPadding,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 170,
                  child: Visibility(
                    visible: thumbnails.isNotEmpty,
                    replacement: Shimmer.fromColors(
                      baseColor: AppColor.shimmerBaseColor,
                      highlightColor: AppColor.shimmerHighlightColor,
                      child: Container(
                        height: 170,
                        width: Get.width,
                        decoration: BoxDecoration(
                            color: AppColor.white,
                            borderRadius: BorderRadius.circular(10)
                        ),
                      ),
                    ),
                    child: PageView.builder(
                      controller: pageController,
                      itemCount: thumbnails.length,
                      itemBuilder: (context, index) {
                        return CachedImageView(
                          height: 170,
                          imgUrl: thumbnails[index],
                          fit: BoxFit.cover,
                          errorWidget: Shimmer.fromColors(
                            baseColor: AppColor.shimmerBaseColor,
                            highlightColor: AppColor.shimmerHighlightColor,
                            child: Container(
                              height: 170,
                              width: Get.width,
                              decoration: BoxDecoration(
                                  color: AppColor.white,
                                  borderRadius: BorderRadius.circular(10)
                              ),
                            ),
                          ),
                          loadingWidget: Shimmer.fromColors(
                            baseColor: AppColor.shimmerBaseColor,
                            highlightColor: AppColor.shimmerHighlightColor,
                            child: Container(
                              height: 170,
                              width: Get.width,
                              decoration: BoxDecoration(
                                  color: AppColor.white,
                                  borderRadius: BorderRadius.circular(10)
                              ),
                            ),
                          ),
                        );
                      },
                      onPageChanged: (index) {
                        pageIndexNotifier.value = index;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Visibility(
                    visible: (thumbnails.isNotEmpty && thumbnails.length > 1),
                    child: ValueListenableBuilder(
                      valueListenable: pageIndexNotifier,
                      builder: (context, value, child) {
                        return CustomDotIndicator(
                          itemCount: thumbnails.length,
                          currentIndex: pageIndexNotifier.value
                        );
                      },
                    )
                ),
                const SizedBox(height: 30),
                Visibility(
                  visible: (widget.scannerData.description ?? []).isNotEmpty,
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.only(bottom: 20),
                    itemCount: (widget.scannerData.description ?? []).length,
                    separatorBuilder: (context, index) => const SizedBox(height: 15),
                    itemBuilder: (context, index) {
                      Description data = (widget.scannerData.description ?? [])[index];
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: (data.details ?? []).length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          String detail = (data.details ?? [])[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Visibility(
                                visible: index == 0,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: SharedWidgets.textSemiBold(
                                    text: data.title ?? '',
                                    textSize: 17
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppString.dot,
                                      style: SharedWidgets.textStyleRegular(),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        detail,
                                        style: SharedWidgets.textStyleRegular(),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          );
                        },
                      );
                    },
                  ),
                )
              ],
            ),
          ),
        ),
      )
    );
  }

  Widget bottomAdWidget() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BannerAdWidget(
          isActive: AppController.checkAdIsActive(adLocation: Constant.scannerDetailsTop),
          bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.scannerDetailsTop)
        ),
      ],
    );
  }

}
