import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Presentation/CustomWidgets/CountdownTimerWidget.dart';
import 'package:css_flutter/Presentation/Patterns/StockListScreen.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:event/event.dart' as value;

class PatternListScreen extends StatefulWidget {

  const PatternListScreen({
    super.key,
    required this.scannerData,
  });

  final Scanners? scannerData;

  @override
  State<PatternListScreen> createState() => _PatternListScreenState();
}

class _PatternListScreenState extends State<PatternListScreen> with TickerProviderStateMixin {

  List<Patterns> bullishPatterns = [];
  List<Patterns> bearishPatterns = [];

  late TabController tabController;

  ScrollController scrollController1 = ScrollController();
  ScrollController scrollController2 = ScrollController();

  ValueNotifier<bool> vnUpdateUi = ValueNotifier(false);

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 2, vsync: this);

    tabController.addListener(() {
      Constant.manageAppBarVisibilityEvent.broadcast(value.Value(tabController.index));
    });

    bullishPatterns = Constant.patterns.where((element) {
      return (element.patternType ?? '').toLowerCase().contains('bullish');
    }).toList();

    bearishPatterns = Constant.patterns.where((element) {
      return (element.patternType ?? '').toLowerCase().contains('bearish');
    }).toList();

    Constant.subscriptionChangesEvent.subscribe((args) {
      vnUpdateUi.value = !vnUpdateUi.value;
    });

  }

  @override
  void dispose() {
    AppController.resetInterstitialClickCount();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Candlestick Patterns',
          scrollController1: scrollController1,
          scrollController2: scrollController2,
          actionsPadding: EdgeInsets.only(right: 10),
        ),
        body: Column(
          children: [
            // TODO : Tab View
            Padding(
              padding: AppDimensions.appPadding.copyWith(top: 10, bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  color: AppColor.black,
                  padding: EdgeInsets.all(4),
                  child: SizedBox(
                    height: 50,
                    child: TabBar(
                      controller: tabController,
                      labelColor: AppColor.white,
                      labelStyle: SharedWidgets.textStyleMedium(textSize: 18),
                      unselectedLabelColor: AppColor.textGray,
                      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: AppColor.textGray.withValues(alpha: 0.3),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      tabs: [
                        Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  AppIcons.icBullish,
                                  height: 26,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Bullish',
                                  style: SharedWidgets.textStyleMedium(textSize: 16),
                                ),
                              ],
                            )
                        ),
                        Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  AppIcons.icBearish,
                                  height: 26,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Bearish',
                                  style: SharedWidgets.textStyleMedium(textSize: 16),
                                ),
                              ],
                            )
                        ),
                      ],
                      onTap: (value) {

                      },
                    ),
                  ),
                ),
              ),
            ),

            // TODO : Grid View
            Flexible(
              child: ValueListenableBuilder(
                valueListenable: vnUpdateUi,
                builder: (context, value, child) {
                  return TabBarView(
                      controller: tabController,
                      children: [
                        bullishListView(patternList: bullishPatterns),
                        bearishListView(patternList: bearishPatterns),
                      ]
                  );
                },
              )
            )
          ],
        ),
      )
    );
  }

  Widget bullishListView({required List<Patterns> patternList}) {
    return ListView.builder(
      controller: scrollController1,
      padding: AppDimensions.appPadding.copyWith(top: 0),
      itemCount: ((patternList.length / 2).ceil() + ((patternList.length / 2).ceil() ~/ 3)),
      itemBuilder: (context, index) {
        const int adFrequency = 3;

        // Show ad after every 3 rows
        if ((index + 1) % (adFrequency + 1) == 0) {
          return BannerAdWidget(
            isActive: AppController.checkAdIsActive(adLocation: Constant.patternList),
            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.patternList),
          );
        }

        // Adjust index for skipped ads
        int numberOfAdsBefore = index ~/ (adFrequency + 1);
        int actualRowIndex = index - numberOfAdsBefore;

        int firstIndex = actualRowIndex * 2;
        int secondIndex = firstIndex + 1;

        final patternData = patternList[firstIndex];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              // First box
              Expanded(
                child: patternCard(patternData),
              ),
              const SizedBox(width: 12),

              // Second box (if exists)
              Expanded(
                child: secondIndex < patternList.length
                    ? Builder(
                  builder: (context) {
                    final patternData2 = patternList[secondIndex];
                    return patternCard(patternData2);
                  },
                )
                    : const SizedBox(), // Empty box if list is odd
              ),
            ],
          ),
        );
      },
    );
  }

  Widget bearishListView({required List<Patterns> patternList}) {
    return ListView.builder(
      controller: scrollController2,
      padding: AppDimensions.appPadding.copyWith(top: 0),
      itemCount: ((patternList.length / 2).ceil() + ((patternList.length / 2).ceil() ~/ 3)),
      itemBuilder: (context, index) {
        const int adFrequency = 3;

        // Show ad after every 3 rows
        if ((index + 1) % (adFrequency + 1) == 0) {
          return BannerAdWidget(
            isActive: AppController.checkAdIsActive(adLocation: Constant.patternList),
            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.patternList),
          );
        }

        // Adjust index for skipped ads
        int numberOfAdsBefore = index ~/ (adFrequency + 1);
        int actualRowIndex = index - numberOfAdsBefore;

        int firstIndex = actualRowIndex * 2;
        int secondIndex = firstIndex + 1;

        final patternData = patternList[firstIndex];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              // First box
              Expanded(
                child: patternCard(patternData),
              ),
              const SizedBox(width: 12),

              // Second box (if exists)
              Expanded(
                child: secondIndex < patternList.length
                    ? Builder(
                  builder: (context) {
                    final patternData2 = patternList[secondIndex];
                    return patternCard(patternData2);
                  },
                )
                    : const SizedBox(), // Empty box if list is odd
              ),
            ],
          ),
        );
      },
    );
  }

  Widget patternCard(Patterns patternData) {
    return Stack(
      children: [
        Container(
          height: 160,
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColor.cardColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Visibility(
                  // visible: (patternData2.patternIcon ?? '').isNotEmpty,
                  replacement: Center(
                    child: Icon(
                      Icons.error_outline,
                      color: AppColor.white.withValues(alpha: 0.5),
                    ),
                  ),
                  child: SvgPicture.asset(
                    // patternData2.patternIcon ?? '',
                    AppController.getPatternAssetPath(patternData: patternData),
                    height: 100,
                    width: double.infinity,
                  ),
                ),
              ),
              SharedWidgets.textMedium(
                text: patternData.patternName ?? '',
                textSize: 16,
              ),
            ],
          ),
        ),
        Visibility(
            visible: !SubscriptionManager.isPurchased && AppController.isFeatureUnlocked(patternData.patternName ?? ''),
            child: Positioned(
              top: 10,
              left: 10,
              child: CountdownTimerWidget(
                expiryTime: AppController.getFeatureExpiryTime(patternData.patternName ?? ''),
                onTimerEnd: () {
                  AppController.lockFeature(patternData.patternName ?? '');
                  updateUi();
                },
              ),
            )
        ),
        Visibility(
          visible: isLocked(patternData),
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColor.cardColor.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: SvgPicture.asset(
                AppIcons.icLock,
                height: 60,
              ),
            ),
          ),
        ),
        Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  onClickPattern(patternData);
                },
              ),
            )
        )
      ],
    );
  }

  void onClickPattern(Patterns patternData) {
    if ((patternData.isLocked ?? false) && !Constant.isAdBlocked && AppController.checkAdIsActive(adLocation: Constant.patternListRewardAd)) {
      AppController.showRewardAdConfirmationBottomSheet(
        context: context,
        name: patternData.patternName ?? '',
        isCandle: true,
        onRewardEarned: () async {
          await AppController.unlockFeature(patternData.patternName ?? '');
          updateUi();
          Get.to(() => StockListScreen(patternData: patternData, scannerData: widget.scannerData));
        },
      );
    } else {
      AppController.incrementAndShowInterstitialIfNeeded(
        isActive: AppController.checkAdIsActive(adLocation: Constant.patternListInterstitialAd),
        onProceed: () {
          Get.to(() => StockListScreen(patternData: patternData, scannerData: widget.scannerData));
        },
      );
    }
  }

  bool isLocked(Patterns patternData) {
    return (patternData.isLocked ?? false) && !Constant.isAdBlocked && !AppController.isFeatureUnlocked(patternData.patternName ?? '');
  }

  void updateUi() {
    vnUpdateUi.value = !vnUpdateUi.value;
  }

}
