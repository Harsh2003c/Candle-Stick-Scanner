import 'dart:convert';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Blocs/PriceAlerts/price_alerts_bloc.dart';
import 'package:css_flutter/Presentation/Authentication/SignInScreen.dart';
import 'package:css_flutter/Presentation/HomeScreen/HomeScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PriceAlertsScreen extends StatefulWidget {

  const PriceAlertsScreen({
    super.key,
    required this.scannerData,
    this.fromNotification = false,
  });

  final Scanners scannerData;
  final bool fromNotification;

  @override
  State<PriceAlertsScreen> createState() => _PriceAlertsScreenState();
}

class _PriceAlertsScreenState extends State<PriceAlertsScreen> with TickerProviderStateMixin {

  final priceAlertBloc = getIt.get<PriceAlertsBloc>();

  late TabController tabController;

  ScrollController scrollController = ScrollController();

  bool isShowScannerInfoInterstitialAd = true;

  ValueNotifier<bool> vnUpdateUi = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    priceAlertBloc.add(FetchPriceAlertListEvent(userId: Constant.getUserId));
    AppController.getExchangeList();

    tabController.addListener(() {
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
    return WillPopScope(
      onWillPop: () {
        if (widget.fromNotification) {
          Get.offAll(HomeScreen());
          return Future.value(false);
        }
        return Future.value(true);
      },
      child: SafeArea(
        top: false,
        bottom: true,
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'Price Alert',
            scrollController1: scrollController,
            actionsPadding: EdgeInsets.only(right: 15),
            actionsList: [
              SharedWidgets.circleSvgBtn(
                icon: AppIcons.icInfo,
                iconHeight: 20,
                iconPadding: EdgeInsets.all(6),
                onTap: () {
                  AppController.incrementAndShowInterstitialIfNeeded(
                    isActive: AppController.checkAdIsActive(adLocation: Constant.scannerDetailsInterstitialAd),
                    onProceed: () {
                      Get.to(() => ScannerInfoScreen(scannerData: widget.scannerData));
                    },
                  );
                },
              ),
              const SizedBox(width: 5),
              SharedWidgets.circleSvgBtn(
                icon: AppIcons.icAdd,
                iconHeight: 20,
                iconPadding: EdgeInsets.all(6),
                onTap: () {
                  showCreateAlertBottomSheet();
                },
              ),
            ],
            onBackClick: () {
              if (widget.fromNotification) {
                Get.offAll(HomeScreen());
              } else {
                Get.back();
              }
            },
          ),
          body: Column(
            children: [
              Padding(
                padding: AppDimensions.appPadding.copyWith(top: 5, bottom: 10),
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
                            child: Text('Alerts', style: SharedWidgets.textStyleMedium(textSize: 16)),
                          ),
                          Tab(
                            child: Text('Triggered', style: SharedWidgets.textStyleMedium(textSize: 16)),
                          ),
                        ],
                        onTap: (value) {

                        },
                      ),
                    ),
                  ),
                ),
              ),
              BlocBuilder(
                bloc: priceAlertBloc,
                builder: (context, state) {
                  if (state is FetchPriceAlertsLoadingState) {
                    return loadingLayout();
                  }
                  else if (state is FetchPriceAlertsCompleteState) {
                    return Flexible(
                        child: TabBarView(
                          controller: tabController,
                            children: [
                              alertsListView(
                                priceAlertList: state.unTriggeredPriceAlertList,
                                tabIndex: 0,
                              ),
                              alertsListView(
                                priceAlertList: state.triggeredPriceAlertList,
                                tabIndex: 1,
                                isTriggered: true
                              ),
                            ]
                        )
                    );
                  }
                  else {
                    noAlertsLayout();
                  }
                  return Expanded(child: noAlertsLayout());
                },
              ),

            ],
          ),
        )
      ),
    );
  }

  Widget alertsListView({
    required List<AlertListResponse> priceAlertList,
    required int tabIndex,
    bool isTriggered = false,
  }) {
    return Visibility(
      visible: priceAlertList.isNotEmpty,
      replacement: noAlertsLayout(tabIndex: tabIndex),
      child: ListView.separated(
        controller: scrollController,
        itemCount: priceAlertList.length,
        separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(height: 0.5),
        itemBuilder: (context, index) {
          AlertListResponse alertData = priceAlertList[index];
          return InkWell(
            onTap: () {
              if (!isTriggered) {
                showCreateAlertBottomSheet(priceAlertData: alertData);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Visibility(
                        visible: isTriggered,
                        child: SharedWidgets.textRegular(
                          text: (alertData.triggerDateTime ?? '').formatDate(DateFormats.dateAtTime),
                          textSize: 13,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          SharedWidgets.textSemiBold(
                            text: '${alertData.symbol ?? ''} ${AppString.dot}',
                            textSize: 17
                          ),
                          const SizedBox(width: 5),
                          SharedWidgets.textRegular(
                            text: AppController.getExchangeName(exchange: alertData.exchange ?? ''),
                            textSize: 15
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      SharedWidgets.textRegular(
                        text: alertData.companyName ?? '',
                        textSize: 13
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SharedWidgets.textRegular(
                        text: (alertData.triggerPrice ?? 0) > (alertData.entryTimePrice ?? 0) ? 'Price Above' : 'Price Below',
                        textColor: (alertData.triggerPrice ?? 0) > (alertData.entryTimePrice ?? 0) ? Colors.green : Colors.red,
                        textSize: 12
                      ),
                      const SizedBox(height: 5,),
                      SharedWidgets.textSemiBold(
                          text: '${AppString.rupee}${AppController.doubleFormat(value: (alertData.triggerPrice ?? 0).toString())}',
                          textSize: 17
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget loadingLayout() {
    return Flexible(
      child: TabBarView(
        controller: tabController,
        children: [
          loadingList(),
          loadingList(),
        ]
      )
    );
  }

  Widget loadingList() {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: AppDimensions.appPadding,
      itemCount: 20,
      separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(height: 0.5),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Shimmer.fromColors(
            baseColor: AppColor.shimmerBaseColor,
            highlightColor: AppColor.shimmerHighlightColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    Container(
                      height: 15,
                      width: 130,
                      decoration: BoxDecoration(
                        color: AppColor.white,
                        borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 15,
                      width: 200,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      height: 10,
                      width: 70,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(height: 10,),
                    Container(
                      height: 10,
                      width: 100,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget noDataWidgetOne() {
    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppIcons.icNoAlerts,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: SharedWidgets.textSemiBold(
              text: "No alerts created yet!",
              textSize: 20,
              maxLine: 5,
              align: TextAlign.center
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: SharedWidgets.textRegular(
            text: "Set up your first price alert to track market movements effortlessly.",
            textSize: 15,
            textColor: AppColor.textGray,
            maxLine: 6,
            align: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        SharedWidgets.commonButton(
          title: 'Create alert',
          width: Get.width * 0.5,
          isBorderButton: true,
          prefixSvgIcon: AppIcons.icClock,
          borderColor: AppColor.primaryColor,
          buttonColor: Colors.transparent,
          onClick: () {
            showCreateAlertBottomSheet();
          },
        )
      ],
    );
  }

  Widget noDataWidgetTwo() {
    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppIcons.icNoAlerts,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: SharedWidgets.textSemiBold(
              text: "No triggered history!",
              textSize: 20,
              maxLine: 5,
              align: TextAlign.center
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: SharedWidgets.textRegular(
            text: "Once an alert is triggered, you can review it here.",
            textSize: 15,
            textColor: AppColor.textGray,
            maxLine: 6,
            align: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        SharedWidgets.commonButton(
          title: 'Create alert',
          width: Get.width * 0.5,
          isBorderButton: true,
          prefixSvgIcon: AppIcons.icClock,
          borderColor: AppColor.primaryColor,
          buttonColor: Colors.transparent,
          onClick: () {
            showCreateAlertBottomSheet();
          },
        )
      ],
    );
  }

  Widget noAlertsLayout({int? tabIndex}) {
    if (tabIndex == null) {
      return TabBarView(
          controller: tabController,
          children: [
            noDataWidgetOne(),
            noDataWidgetTwo(),
          ]
      );
    } else {
      return Visibility(
        visible: tabIndex == 0,
        replacement: noDataWidgetTwo(),
        child: noDataWidgetOne(),
      );
    }

    return ValueListenableBuilder(
      valueListenable: vnUpdateUi,
      builder: (context, value, child) {
        return Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              AppIcons.icNoAlerts,
            ),
            const SizedBox(height: 20),
            Visibility(
              visible: tabController.index == 0,
              replacement: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: SharedWidgets.textSemiBold(
                        text: "No triggered history!",
                        textSize: 20,
                        maxLine: 5,
                        align: TextAlign.center
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: SharedWidgets.textRegular(
                      text: "Once an alert is triggered, you can review it here.",
                      textSize: 15,
                      textColor: AppColor.textGray,
                      maxLine: 6,
                      align: TextAlign.center,
                    ),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: SharedWidgets.textSemiBold(
                        text: "No alerts created yet!",
                        textSize: 20,
                        maxLine: 5,
                        align: TextAlign.center
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: SharedWidgets.textRegular(
                      text: "Set up your first price alert to track market movements effortlessly.",
                      textSize: 15,
                      textColor: AppColor.textGray,
                      maxLine: 6,
                      align: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            SharedWidgets.commonButton(
              title: 'Create alert',
              width: Get.width * 0.5,
              isBorderButton: true,
              prefixSvgIcon: AppIcons.icClock,
              borderColor: AppColor.primaryColor,
              buttonColor: Colors.transparent,
              onClick: () {
                showCreateAlertBottomSheet();
              },
            )
          ],
        );
      },
    );
  }

  void showCreateAlertBottomSheet({AlertListResponse? priceAlertData}) {
    if (Constant.currentUser == null) {
      Get.to(() => SignInScreen(
        onSignedUpSuccess: () {
          showCreateAlertBottomSheet();
        },
      ));
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      // isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return CreatePriceAlertBottomSheet(
          priceAlertData: priceAlertData,
          onAlertCreated: ({priceAlertData}) {
            priceAlertBloc.add(AddPriceAlertInListEvent(
              alertData: priceAlertData!
            ));
            tabController.animateTo(0);
          },
          onAlertDeleted: ({priceAlertData}) {
            priceAlertBloc.add(RemovePriceAlertFromListEvent(
              alertData: priceAlertData!
            ));
          },
        );
      },
    );
  }

}
