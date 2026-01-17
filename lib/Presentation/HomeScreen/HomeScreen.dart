import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Blocs/Notification/notification_bloc.dart';
import 'package:css_flutter/Presentation/CustomWidgets/AdInjectorListView.dart';
import 'package:css_flutter/Presentation/CustomWidgets/CountdownTimerWidget.dart';
import 'package:css_flutter/Presentation/CustomWidgets/CustomDotIndicator.dart';
import 'package:css_flutter/Presentation/DayBreakOutAnd52Wk/DayBreakOutScreen.dart';
import 'package:css_flutter/Presentation/GapUpDown/GapUpDownScreen.dart';
import 'package:css_flutter/Presentation/Notifications/TriggeredNotificationScreen.dart';
import 'package:css_flutter/Presentation/Patterns/PatternListScreen.dart';
import 'package:css_flutter/Presentation/PriceAlerts/PriceAlertsScreen.dart';
import 'package:css_flutter/Presentation/Profile/ProfileScreenNew.dart';
import 'package:css_flutter/Presentation/TopGainerLoser/TopGainerLoserScreen.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();

  ValueNotifier<bool> vnUpdateUi = ValueNotifier(false);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(Duration(seconds: 1));
      if (Constant.currentUser != null && (
          (Constant.currentUser?.fullName ?? '').isEmpty ||
              (Constant.currentUser?.email ?? '').isEmpty ||
              (Constant.currentUser?.mobileNumber ?? '').isEmpty)) {
        AppController.showCompleteProfileBottomSheet(context: context);
      }
    });

    Constant.subscriptionChangesEvent.subscribe((args) {
      updateUi();
    });
    getIt.get<NotificationBloc>().add(FetchCreatedNotificationListEvent(userId: Constant.getUserId));
  }

  @override
  void dispose() {
    AppController.resetInterstitialClickCount();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        return AppController.isBackPress();
      },
      child: ValueListenableBuilder(
        valueListenable: vnUpdateUi,
        builder: (context, value, child) {
          return SafeArea(
            top: false,
            bottom: true,
            child: Scaffold(
              extendBody: false,
              resizeToAvoidBottomInset: true,
              key: scaffoldKey,
              appBar: CustomAppBar(
                appBarTitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: SharedWidgets.textSemiBold(
                    text: 'Candlestick-Scanner',
                    textSize: 20,
                  ),
                ),
                leadingWidth: 50,
                isBackButtonVisible: false,
                /*leading: Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: SharedWidgets.circleSvgBtn(
                    icon: AppIcons.icProfile,
                    iconHeight: 18,
                    iconWidth: 18,
                    iconPadding: EdgeInsets.all(8),
                    iconColor: AppColor.white,
                    onTap: () {
                      Get.to(() => ProfileScreenNew());
                      // scaffoldKey.currentState?.openDrawer();
                    },
                  ),
                ),*/
                actionsList: [
                  SharedWidgets.appBarNotificationBtn(
                      onTap: () {
                        Get.to(() => TriggeredNotificationScreen());
                      }
                  ),
                  const SizedBox(width: 8),
                  SharedWidgets.circleSvgBtn(
                    icon: AppIcons.icProfile,
                    iconHeight: 20,
                    iconWidth: 20,
                    iconPadding: EdgeInsets.all(8),
                    iconColor: AppColor.white,
                    onTap: () {
                      Get.to(() => ProfileScreenNew());
                      // scaffoldKey.currentState?.openDrawer();
                    },
                  ),
                ],
              ),
              // drawer: AppDrawer(scaffoldKey: scaffoldKey),
              bottomNavigationBar: bottomAdWidget(),
              body: Visibility(
                visible: Constant.scanners.isNotEmpty,
                replacement: Expanded(child: noDataLayout()),
                child: Padding(
                    padding: AppDimensions.appPadding.copyWith(top: 0),
                    child: AdInjectorListView<Scanners>(
                      shrinkWrap: true,
                      hideLastAd: true,
                      isShowAdAfterFirstItem: false,
                      dataList: Constant.scanners,
                      adInterval: 3,
                      physics: const BouncingScrollPhysics(),
                      adBuilder: () {
                        return BannerAdWidget(
                            isActive: AppController.checkAdIsActive(adLocation: Constant.homeList),
                            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.homeList)
                        );
                      },
                      itemBuilder: (context, scanner, index) {
                        return Visibility(
                          visible: scanner.isEnable ?? false,
                          child: listViewItem(scannerData: scanner)
                        );
                      },
                      onItemTap: (scannerData, index) {

                      },
                    )
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget listViewItem({required Scanners scannerData}) {
    PageController pageController = PageController();
    ValueNotifier<int> pageIndexNotifier = ValueNotifier(0);
    final thumbnails = AppController.getScannerImage(scannerData: scannerData);
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            if ((scannerData.isLocked ?? false) && !Constant.isAdBlocked && AppController.checkAdIsActive(adLocation: Constant.homeRewardAd)) {
              AppController.showRewardAdConfirmationBottomSheet(
                context: context,
                name: scannerData.scannerName ?? '',
                onRewardEarned: () async {
                  await AppController.unlockFeature(scannerData.scannerName ?? '');
                  updateUi();
                  handleRedirection(
                    title: scannerData.scannerName ?? '',
                    thumbnailList: AppController.getScannerImage(scannerData: scannerData),
                    scannerData: scannerData,
                  );
                },
              );
            } else {
              AppController.incrementAndShowInterstitialIfNeeded(
                isActive: AppController.checkAdIsActive(adLocation: Constant.homeInterstitialAd),
                onProceed: () {
                  handleRedirection(
                    title: scannerData.scannerName ?? '',
                    thumbnailList: thumbnails,
                    scannerData: scannerData,
                  );
                },
              );
            }
          },
          child: Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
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
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: PageView.builder(
                              controller: pageController,
                              itemCount: thumbnails.length,
                              itemBuilder: (context, index) {
                                return CachedImageView(
                                  height: 170,
                                  imgUrl: thumbnails[index],
                                  fit: BoxFit.cover,
                                  borderRadius: index == 0 || index == thumbnails.length - 1
                                      ? BorderRadius.only(
                                    topLeft: index == 0 ? Radius.circular(10) : Radius.circular(0),
                                    bottomLeft: index == 0 ? Radius.circular(10) : Radius.circular(0),
                                    topRight: index == thumbnails.length - 1 ? Radius.circular(10) : Radius.circular(0),
                                    bottomRight: index == thumbnails.length - 1 ? Radius.circular(10) : Radius.circular(0),
                                  )
                                      : BorderRadius.circular(0),
                                  errorWidget: Shimmer.fromColors(
                                    baseColor: AppColor.shimmerBaseColor,
                                    highlightColor: AppColor.shimmerHighlightColor,
                                    child: Container(
                                      height: 170,
                                      width: Get.width,
                                      decoration: BoxDecoration(
                                        color: AppColor.white,
                                        borderRadius: BorderRadius.circular(10),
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
                      ),
                    ),
                    const SizedBox(height: 8),
                    Visibility(
                      visible: thumbnails.isNotEmpty && thumbnails.length > 1,
                      child: ValueListenableBuilder(
                        valueListenable: pageIndexNotifier,
                        builder: (context, value, child) {
                          return CustomDotIndicator(
                            itemCount: thumbnails.length,
                            currentIndex: pageIndexNotifier.value,
                          );
                        },
                      ),
                    ),
                    /*Visibility(
                    visible: (scannerData.thumbnails ?? []).isNotEmpty,
                    child: Center(
                      child: ValueListenableBuilder(
                        valueListenable: pageIndexNotifier,
                        builder: (context, value, child) {
                          return DotsIndicator(
                            dotsCount: (scannerData.thumbnails ?? []).length,
                            position: pageIndexNotifier.value.toDouble(),
                            decorator: DotsDecorator(
                                size: const Size(8.0, 6.0),
                                activeSize: const Size(14.0, 6.0),
                                color: AppColor.cardColor,
                                activeColor: AppColor.white,
                                spacing: EdgeInsets.symmetric(horizontal: 3),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(5.0),
                                ),
                                activeShape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5.0),
                                  side: BorderSide(color: AppColor.white),
                                ),

                            ),
                          );
                        },
                      ),
                    ),
                  ),*/
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SharedWidgets.textSemiBold(
                              text: scannerData.scannerName ?? '',
                              textSize: 17
                          ),
                          SharedWidgets.textRegular(
                              text: scannerData.shortDescription ?? '',
                              textSize: 13,
                              textColor: AppColor.white.withValues(alpha: 0.6),
                              maxLine: 3
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              Visibility(
                visible: !SubscriptionManager.isPurchased && AppController.isFeatureUnlocked(scannerData.scannerName ?? ''),
                child: Positioned(
                  top: 10,
                  left: 10,
                  child: CountdownTimerWidget(
                    expiryTime: AppController.getFeatureExpiryTime(scannerData.scannerName ?? ''),
                    onTimerEnd: () {
                      AppController.lockFeature(scannerData.scannerName ?? '');
                      updateUi();
                    },
                  ),
                )
              ),
              Visibility(
                visible: (scannerData.isLocked ?? false) && !Constant.isAdBlocked && !AppController.isFeatureUnlocked(scannerData.scannerName ?? ''),
                child: Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColor.cardColor.withValues(alpha: 0.5),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget bottomAdWidget() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BannerAdWidget(
            isActive: AppController.checkAdIsActive(adLocation: Constant.homeAppBar),
            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.homeAppBar)
        ),
      ],
    );
  }

  Widget noDataLayout() {
    return Center(
      child: SharedWidgets.textMedium(
          text: 'No Data Found',
          textSize: 18
      ),
    );
  }

  void handleRedirection({
    required String title,
    required List<String> thumbnailList,
    required Scanners scannerData,
  }) {
    String titleToLowerCase = title.toLowerCase().trim();

    if (titleToLowerCase.contains('candlestick pattern')) {
      Get.to(() => PatternListScreen(scannerData: scannerData));
    }
    else if (titleToLowerCase.contains('price alert')) {
      Get.to(() => PriceAlertsScreen(scannerData: scannerData));
    }
    else if (titleToLowerCase.contains('breakout')) {
      Get.to(() => DayBreakOutScreen(scannerData: scannerData,));
    }
    else if (titleToLowerCase.contains('52')) {
      Get.to(() => DayBreakOutScreen(scannerData: scannerData,));
    }
    else if (titleToLowerCase.contains('day breakout')) {
      Get.to(() => DayBreakOutScreen(
        scannerData: scannerData,
      ));
    }
    else if (titleToLowerCase.contains('top gainer')) {
      Get.to(() => TopGainerLoserScreen(scannerData: scannerData));
    }
    else if (titleToLowerCase.contains('gap up')) {
      Get.to(() => GapUpDownScreen(scannerData: scannerData));
    }
  }

  void showRewardAdConfirmationDialog({
    required String scannerTitle,
    required List<String> thumbnailList,
    required Scanners scannerData,
  }) {
    String titleToLowerCase = scannerTitle.toLowerCase().trim();
    String title = '';
    String message = '';

    if (titleToLowerCase.contains('candlestick pattern')) {
      title = '🎁 Watch an ad to unlock detailed insights into real-time candlestick pattern formations.';
      message = '🔓 You will get free access to all candlestick pattern signals for the next 15 minutes.';
    }
    else if (titleToLowerCase.contains('price alert')) {
      title = '';
      message = '';
    }
    else if (titleToLowerCase.contains('52')) {
      title = '🎁 Watch an ad to reveal stocks hitting their 52-week highs or lows.';
      message = '🔓 You will get unlocked access to breakout stock lists for 15 minutes.';
    }
    else if (titleToLowerCase.contains('day breakout')) {
      title = '🎁 Watch an ad to unlock stocks breaking today’s key levels.';
      message = '🔓 You will gain access to live day breakout signals for 15 minutes.';
    }
    else if (titleToLowerCase.contains('top gainer')) {
      title = '🎁 Watch an ad to view the market’s top-performing and under performing stocks.';
      message = '🔓 You will get access to the top gainers and losers list for 15 minutes.';
    }
    else if (titleToLowerCase.contains('gap up')) {
      title = '🎁 Watch an ad to explore gap-up or gap-down stocks at market open.';
      message = '🔓 You will get gap analysis data and list of gapping stocks for 15 minutes.';
    }

    SharedWidgets.showRewardAdConfirmationDialog(
      context: context,
      title: title,
      message: message,
      onConfirmed: () {
        getIt<AdService>().showRewardAd(
          onRewardEarned: () {
            handleRedirection(
              title: scannerData.scannerName ?? '',
              thumbnailList: AppController.getScannerImage(scannerData: scannerData),
              scannerData: scannerData,
            );
          }
        );
      },
    );

  }

  void updateUi() {
    vnUpdateUi.value = !vnUpdateUi.value;
  }

}
