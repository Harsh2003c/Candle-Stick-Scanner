import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Presentation/CustomWidgets/CustomDotIndicator.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:dots_indicator/dots_indicator.dart';

class PatternInfoScreen extends StatefulWidget {

  const PatternInfoScreen({
    super.key,
    required this.patternData,
  });

  final Patterns patternData;

  @override
  State<PatternInfoScreen> createState() => _PatternInfoScreenState();
}

class _PatternInfoScreenState extends State<PatternInfoScreen> {

  PageController pageController = PageController();
  ValueNotifier<int> pageIndexNotifier = ValueNotifier(0);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: CustomAppBar(
          title: widget.patternData.patternName ?? '',
        ),
        bottomNavigationBar: bottomAdWidget(),
        body: SingleChildScrollView(
          padding: AppDimensions.appPadding,
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 170,
                width: Get.width,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColor.black,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    AppController.getPatternAssetPath(patternData: widget.patternData),
                    height: 100,
                    width: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Visibility(
                  visible: (widget.patternData.thumbnails ?? []).isNotEmpty,
                  child: ValueListenableBuilder(
                    valueListenable: pageIndexNotifier,
                    builder: (context, value, child) {
                      return CustomDotIndicator(
                          itemCount: (widget.patternData.thumbnails ?? []).length,
                          currentIndex: pageIndexNotifier.value
                      );
                    },
                  )
              ),
              const SizedBox(height: 30),
              SharedWidgets.textSemiBold(
                text: 'What is ${widget.patternData.patternName ?? ''}?',
                textSize: 17
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppString.dot,
                    style: SharedWidgets.textStyleRegular(),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      widget.patternData.shortDescription ?? '',
                      style: SharedWidgets.textStyleRegular(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              BannerAdWidget(
                isActive: AppController.checkAdIsActive(adLocation: Constant.patternDetails),
                bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.patternDetails)
              ),

              const SizedBox(height: 20),
              SharedWidgets.textSemiBold(
                text: 'How to use it?',
                textSize: 18
              ),
              const SizedBox(height: 15),
              Visibility(
                visible: (widget.patternData.howToUseDescription ?? []).isNotEmpty,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 20),
                  itemCount: (widget.patternData.howToUseDescription ?? []).length,
                  separatorBuilder: (context, index) => const SizedBox(height: 15),
                  itemBuilder: (context, index) {
                    Description data = (widget.patternData.howToUseDescription ?? [])[index];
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
      )
    );
  }

  Widget bottomAdWidget() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BannerAdWidget(
            isActive: AppController.checkAdIsActive(adLocation: Constant.patternDetailsBottom),
            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.patternDetailsBottom)
        ),
      ],
    );
  }

}
