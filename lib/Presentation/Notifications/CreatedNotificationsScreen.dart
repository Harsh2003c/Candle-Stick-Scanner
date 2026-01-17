import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Notification/NotificationResponseModels.dart';
import 'package:css_flutter/Blocs/Notification/notification_bloc.dart';
import 'package:css_flutter/Presentation/Authentication/SignInScreen.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/CreateNotificationBottomSheet.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreatedNotificationsScreen extends StatefulWidget {
  const CreatedNotificationsScreen({super.key});

  @override
  State<CreatedNotificationsScreen> createState() => _CreatedNotificationsScreenState();
}

class _CreatedNotificationsScreenState extends State<CreatedNotificationsScreen> with TickerProviderStateMixin {

  final notificationBloc = getIt.get<NotificationBloc>();

  late TabController tabController;

  ValueNotifier<int> vnSelectedTab = ValueNotifier(0);
  ValueNotifier<int> vnCandlePatternNotificationLoadingIndex = ValueNotifier(-1);
  ValueNotifier<int> wkBreakoutNotificationLoadingIndex = ValueNotifier(-1);
  ValueNotifier<int> dayBreakoutNotificationLoadingIndex = ValueNotifier(-1);

  ValueNotifier<int> vnCandlePatternDeleteLoadingIndex = ValueNotifier(-1);
  ValueNotifier<int> wkBreakoutDeleteLoadingIndex = ValueNotifier(-1);
  ValueNotifier<int> dayBreakoutDeleteLoadingIndex = ValueNotifier(-1);

  Scanners? selectedScanner;

  @override
  void initState() {
    super.initState();
    AppController.getExchangeList();
    Constant.symbolList.clear();

    selectedScanner = Constant.scanners.firstWhere((element) => (element.scannerName ?? '').toLowerCase().contains('candlestick patterns'));
    tabController = TabController(length: 2, vsync: this)..addListener(() {
      if (!tabController.indexIsChanging) {
        if (tabController.index == 0) {
          selectedScanner = Constant.scanners.firstWhere((element) => (element.scannerName ?? '').toLowerCase().contains('candlestick patterns'));
        } else {
          selectedScanner = Constant.scanners.firstWhere((element) => (element.scannerName ?? '').toLowerCase().contains('52-wk breakout'));
        }
      }
    });
    notificationBloc.add(FetchCreatedNotificationListEvent(userId: Constant.getUserId));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Manage Notification',
          actionsPadding: EdgeInsets.only(right: 15),
          actionsList: [
            InkWell(
              borderRadius: BorderRadius.circular(5),
              onTap: () {
                onCreateNotification();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: AppColor.primaryColor,
                      size: 18,
                    ),
                    const SizedBox(width: 5),
                    SharedWidgets.textRegular(
                      text: 'Add',
                      textSize: 14,
                      textColor: AppColor.primaryColor,
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            const SizedBox(height: 10),
            TabBar(
              controller: tabController,
              isScrollable: true,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              labelPadding: const EdgeInsets.symmetric(horizontal: 5),
              indicatorPadding: const EdgeInsets.fromLTRB(0, 0, 0, 2),
              tabAlignment: TabAlignment.start,
              indicatorSize: TabBarIndicatorSize.label,
              labelColor: AppColor.primaryColor,
              dividerColor: Colors.transparent,
              indicatorColor: AppColor.primaryColor,
              unselectedLabelColor: AppColor.textGray,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.transparent),
                color: AppColor.cardColor,
              ),
              labelStyle: SharedWidgets.textStyleSemiBold(
                textSize: 15,
                textColor: AppColor.primaryColor,
              ),
              unselectedLabelStyle: SharedWidgets.textStyleRegular(
                textSize: 15,
                textColor: AppColor.textGray.withValues(alpha: 0.5),
              ),
              onTap: (index) {
                vnSelectedTab.value = index;
              },
              tabs: [
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Tab(
                    text: 'Candlestick Pattern',
                  ),
                ),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Tab(
                    text: '52-Wk Breakout',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            BlocConsumer(
              bloc: notificationBloc,
              buildWhen: (previous, current) => current is !CreatedNotificationScreenActionState,
              listenWhen: (previous, current) => current is CreatedNotificationScreenActionState,
              listener: (context, state) {
                handleListenerStates(state: state);
              },
              builder: (context, state) {
                if (state is FetchNotificationsLoadingState) {
                  return loadingLayout();
                }
                else if (state is FetchNotificationsCompleteState) {
                  return Flexible(
                    child: TabBarView(
                      controller: tabController,
                      children: [
                        candleStickPatterListView(
                          candleStickNotificationList: state.candleStickNotificationList
                        ),
                        wkBreakoutListView(
                          wkBreakOutNotificationList: state.wkBreakOutNotificationList
                        ),
                        /*dayBreakoutListView(
                          dayBreakOutNotificationList: state.dayBreakOutNotificationList
                        ),*/
                      ]
                    )
                  );
                }
                else {
                  return Expanded(child: noDataLayout());
                }
              },
            )

          ],
        ),
      )
    );
  }

  Widget candleStickPatterListView({required List<NotificationDataResponse> candleStickNotificationList}) {
    return Visibility(
      visible: candleStickNotificationList.isNotEmpty,
      replacement: noDataLayout(),
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: AppDimensions.appPadding.copyWith(left: 20, right: 20, top: 10),
        itemCount: candleStickNotificationList.length,
        separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(height: 0.5),
        itemBuilder: (context, index) {
          NotificationDataResponse data = candleStickNotificationList[index];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SharedWidgets.textSemiBold(
                            text: '${data.instrumentName ?? ''} ${AppString.dot}',
                            textSize: 17
                        ),
                        const SizedBox(width: 5),
                        SharedWidgets.textRegular(
                          text: AppController.getExchangeName(exchange: data.instrumentExchange ?? ''),
                          textSize: 14
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        SharedWidgets.textRegular(
                          text: '${data.patternName ?? ''} ${AppString.dot}',
                          textSize: 14
                        ),
                        const SizedBox(width: 5),
                        SharedWidgets.textRegular(
                          text: data.timeFrame ?? '',
                          textSize: 14
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: vnCandlePatternNotificationLoadingIndex,
                      builder: (context, value, child) {
                        return Visibility(
                          // visible: vnCandlePatternNotificationLoadingIndex.value != index,
                          // replacement: Container(
                          //   height: 22,
                          //   width: 27,
                          //   padding: EdgeInsets.only(right: 5),
                          //   child: SharedWidgets.commonCircularIndicator(strokeWidth: 2),
                          // ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SharedWidgets.circleSvgBtn(
                                icon: (data.isEnable ?? false)
                                    ? AppIcons.icNotification3
                                    : AppIcons.icNotification4,
                                iconHeight: (data.isEnable ?? false) ? 23 : 18,
                                backgroundColor: (data.isEnable ?? false)
                                    ? AppColor.primaryColor.withValues(alpha: 0.1)
                                    : AppColor.cardColor,
                                onTap: () {
                                  notificationBloc.add(ToggleNotificationEvent(
                                    notificationId: data.id ?? '',
                                    isEnable: !((data.isEnable ?? false)),
                                    index: index,
                                  ));
                                },
                              ),
                              Visibility(
                                visible: vnCandlePatternNotificationLoadingIndex.value == index,
                                child: SizedBox(
                                  height: 36, // Match outer circle button size
                                  width: 36,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 0.8, // adjust based on your design
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        (data.isEnable ?? false) ? AppColor.primaryColor : AppColor.white.withValues(alpha: 0.5)
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 15),
                    Container(
                      height: 35,
                      width: 1,
                      color: AppColor.cardColor,
                    ),
                    const SizedBox(width: 15),
                    ValueListenableBuilder(
                      valueListenable: vnCandlePatternDeleteLoadingIndex,
                      builder: (context, value, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            SharedWidgets.circleSvgBtn(
                              icon: AppIcons.icDelete,
                              backgroundColor: Colors.red.withValues(alpha: 0.1),
                              onTap: () {
                                notificationBloc.add(DeleteNotificationEvent(
                                  notificationId: data.id ?? '',
                                  index: index,
                                ));
                              },
                            ),
                            Visibility(
                              visible: vnCandlePatternDeleteLoadingIndex.value == index,
                              child: SizedBox(
                                height: 36, // Match outer circle button size
                                width: 36,
                                child: CircularProgressIndicator(
                                  strokeWidth: 0.8, // adjust based on your design
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColor.red.withValues(alpha: 0.5)
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    )
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget wkBreakoutListView({required List<NotificationDataResponse> wkBreakOutNotificationList}) {
    return Visibility(
      visible: wkBreakOutNotificationList.isNotEmpty,
      replacement: noDataLayout(),
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: AppDimensions.appPadding.copyWith(left: 20, right: 20, top: 10),
        itemCount: wkBreakOutNotificationList.length,
        separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(height: 0.5),
        itemBuilder: (context, index) {
          NotificationDataResponse data = wkBreakOutNotificationList[index];
          String price = (data.isHighBreakout ?? false)
              ? AppController.doubleFormat(value: (data.highPrice ?? 0).toString())
              : AppController.doubleFormat(value: (data.lowPrice ?? 0).toString());
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SharedWidgets.textSemiBold(
                        text: data.instrumentName ?? '',
                        textSize: 18
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        SharedWidgets.textRegular(
                          text: (data.isHighBreakout ?? false) ? 'High Breakout at' : (data.isLowBreakout ?? false) ? 'Low Breakout at' : '',
                        ),
                        const SizedBox(width: 5),
                        SharedWidgets.textRegular(
                          text: price,
                          textColor: (data.isHighBreakout ?? false) ? Colors.green : (data.isLowBreakout ?? false) ? Colors.red : null
                          // textSize: 17
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: wkBreakoutNotificationLoadingIndex,
                      builder: (context, value, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            SharedWidgets.circleSvgBtn(
                              icon: (data.isEnable ?? false) ? AppIcons.icNotification3 : AppIcons.icNotification4,
                              iconHeight: (data.isEnable ?? false) ? 23 : 20,
                              backgroundColor: (data.isEnable ?? false) ? AppColor.primaryColor.withValues(alpha: 0.1) : AppColor.cardColor,
                              onTap: () {
                                notificationBloc.add(ToggleNotificationEvent(
                                  notificationId: data.id ?? '',
                                  isEnable: !((data.isEnable ?? false)),
                                  index: index,
                                ));
                              },
                            ),
                            Visibility(
                              visible: wkBreakoutNotificationLoadingIndex.value == index,
                              child: SizedBox(
                                height: 36, // Match outer circle button size
                                width: 36,
                                child: CircularProgressIndicator(
                                  strokeWidth: 0.8, // adjust based on your design
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      (data.isEnable ?? false) ? AppColor.primaryColor : AppColor.white.withValues(alpha: 0.5)
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(width: 15),
                    Container(
                      height: 35,
                      width: 1,
                      color: AppColor.cardColor,
                    ),
                    const SizedBox(width: 15),
                    ValueListenableBuilder(
                      valueListenable: wkBreakoutDeleteLoadingIndex,
                      builder: (context, value, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            SharedWidgets.circleSvgBtn(
                              icon: AppIcons.icDelete,
                              backgroundColor: Colors.red.withValues(alpha: 0.1),
                              onTap: () {
                                notificationBloc.add(DeleteNotificationEvent(
                                  notificationId: data.id ?? '',
                                  index: index,
                                ));
                              },
                            ),
                            Visibility(
                              visible: wkBreakoutDeleteLoadingIndex.value == index,
                              child: SizedBox(
                                height: 36, // Match outer circle button size
                                width: 36,
                                child: CircularProgressIndicator(
                                  strokeWidth: 0.8, // adjust based on your design
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColor.red.withValues(alpha: 0.5)
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    )
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget dayBreakoutListView({required List<NotificationDataResponse> dayBreakOutNotificationList}) {
    return Visibility(
      visible: dayBreakOutNotificationList.isNotEmpty,
      replacement: noDataLayout(),
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: AppDimensions.appPadding.copyWith(left: 20, right: 20, top: 10),
        itemCount: dayBreakOutNotificationList.length,
        separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(height: 0.5),
        itemBuilder: (context, index) {
          NotificationDataResponse data = dayBreakOutNotificationList[index];
          String price = (data.isHighBreakout ?? false)
              ? AppController.doubleFormat(value: (data.highPrice ?? 0).toString())
              : AppController.doubleFormat(value: (data.lowPrice ?? 0).toString());
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SharedWidgets.textSemiBold(
                        text: data.instrumentName ?? '',
                        textSize: 18
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        SharedWidgets.textRegular(
                          text: (data.isHighBreakout ?? false) ? 'High Breakout at' : (data.isLowBreakout ?? false) ? 'Low Breakout at' : '',
                        ),
                        const SizedBox(width: 5),
                        SharedWidgets.textRegular(
                          text: price,
                          textColor: (data.isHighBreakout ?? false) ? Colors.green : (data.isLowBreakout ?? false) ? Colors.red : null
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: dayBreakoutNotificationLoadingIndex,
                      builder: (context, value, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            SharedWidgets.circleSvgBtn(
                              icon: (data.isEnable ?? false) ? AppIcons.icNotification3 : AppIcons.icNotification4,
                              iconHeight: (data.isEnable ?? false) ? 23 : 20,
                              backgroundColor: (data.isEnable ?? false) ? AppColor.primaryColor.withValues(alpha: 0.1) : AppColor.cardColor,
                              onTap: () {
                                notificationBloc.add(ToggleNotificationEvent(
                                  notificationId: data.id ?? '',
                                  isEnable: !((data.isEnable ?? false)),
                                  index: index,
                                ));
                              },
                            ),
                            Visibility(
                              visible: dayBreakoutNotificationLoadingIndex.value == index,
                              child: SizedBox(
                                height: 36, // Match outer circle button size
                                width: 36,
                                child: CircularProgressIndicator(
                                  strokeWidth: 0.8, // adjust based on your design
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      (data.isEnable ?? false) ? AppColor.primaryColor : AppColor.white.withValues(alpha: 0.5)
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(width: 15),
                    Container(
                      height: 35,
                      width: 1,
                      color: AppColor.cardColor,
                    ),
                    const SizedBox(width: 15),
                    ValueListenableBuilder(
                      valueListenable: dayBreakoutDeleteLoadingIndex,
                      builder: (context, value, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            SharedWidgets.circleSvgBtn(
                              icon: AppIcons.icDelete,
                              backgroundColor: Colors.red.withValues(alpha: 0.1),
                              onTap: () {
                                notificationBloc.add(DeleteNotificationEvent(
                                  notificationId: data.id ?? '',
                                  index: index,
                                ));
                              },
                            ),
                            Visibility(
                              visible: dayBreakoutDeleteLoadingIndex.value == index,
                              child: SizedBox(
                                height: 36, // Match outer circle button size
                                width: 36,
                                child: CircularProgressIndicator(
                                  strokeWidth: 0.8, // adjust based on your design
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColor.red.withValues(alpha: 0.5)
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    )
                  ],
                )
              ],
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
              // loadingList(),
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    Container(
                      height: 12,
                      width: 100,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 12,
                      width: 130,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      height: 30,
                      width: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                          color: AppColor.white,
                          // borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(width: 10,),
                    Container(
                      height: 30,
                      width: 30,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColor.white,
                          // borderRadius: BorderRadius.circular(10)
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

  Widget noDataLayout() {
    return Padding(
      padding: AppDimensions.appPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(child: SvgPicture.asset(AppIcons.icNoNotification)),
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: SharedWidgets.textSemiBold(
              text: "You haven’t set any alerts yet!",
              textSize: 22
            ),
          ),
          SharedWidgets.textRegular(
            text: "Create one to track breakouts.",
            textSize: 16,
            textColor: AppColor.textGray,
          ),
          const SizedBox(height: 20),
          SharedWidgets.commonButton(
            title: 'Create Alert',
            width: Get.width * 0.5,
            isBorderButton: true,
            prefixSvgIcon: AppIcons.icAdd,
            prefixIconHeight: 20,
            prefixIconColor: AppColor.primaryColor,
            borderColor: AppColor.primaryColor,
            buttonColor: Colors.transparent,
            onClick: () {
              onCreateNotification();
            },
          ),
        ],
      ),
    );
  }

  void onCreateNotification() {
    if (Constant.currentUser == null) {
      Get.to(() => SignInScreen(
        onSignedUpSuccess: () {
          showCreateNotificationBottomSheet();
        },
      ));
      return;
    }

    if (SubscriptionManager.isPurchased) {
      showCreateNotificationBottomSheet();
      return;
    } else {
      if (Constant.totalCreatedNotificationsCount < Constant.maxNotificationLimit) {
        showCreateNotificationBottomSheet();
      } else {
        AppController.showRewardAdConfirmationBottomSheet(
          context: context,
          name: '',
          isFromNotification: true,
          onRewardEarned: () async {},
        );
      }
    }
  }

  void handleListenerStates({required dynamic state}) {
    if (state is ToggleNotificationLoadingState) {
      if (tabController.index == 0) {
        vnCandlePatternNotificationLoadingIndex.value = state.index;
      }
      else if (tabController.index == 1) {
        wkBreakoutNotificationLoadingIndex.value = state.index;
      }
      else if (tabController.index == 2) {
        dayBreakoutNotificationLoadingIndex.value = state.index;
      }
    }
    else if (state is DeleteNotificationLoadingState) {
      if (tabController.index == 0) {
        vnCandlePatternDeleteLoadingIndex.value = state.index;
      }
      else if (tabController.index == 1) {
        wkBreakoutDeleteLoadingIndex.value = state.index;
      }
      else if (tabController.index == 2) {
        dayBreakoutDeleteLoadingIndex.value = state.index;
      }
    }
    else if (state is ToggleNotificationCompleteState) {
      vnCandlePatternNotificationLoadingIndex.value = -1;
      wkBreakoutNotificationLoadingIndex.value = -1;
      dayBreakoutNotificationLoadingIndex.value = -1;
      notificationBloc.add(UpdateNotificationStatusEvent(
        index: state.index,
        tabIndex: tabController.index,
        isEnabled: state.isEnabled
      ));
    }
    else if (state is ToggleNotificationErrorState) {
      vnCandlePatternNotificationLoadingIndex.value = -1;
      wkBreakoutNotificationLoadingIndex.value = -1;
      dayBreakoutNotificationLoadingIndex.value = -1;
    }
    else if (state is DeleteNotificationCompleteState) {
      vnCandlePatternDeleteLoadingIndex.value = -1;
      wkBreakoutDeleteLoadingIndex.value = -1;
      dayBreakoutDeleteLoadingIndex.value = -1;
      notificationBloc.add(DeleteNotificationInListEvent(
        index: state.index,
        tabIndex: tabController.index,
      ));
    }
    else if (state is DeleteNotificationErrorState) {
      vnCandlePatternDeleteLoadingIndex.value = -1;
      wkBreakoutDeleteLoadingIndex.value = -1;
      dayBreakoutDeleteLoadingIndex.value = -1;
    }
  }

  void showCreateNotificationBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return CreateNotificationBottomSheet(
          selectedScanner: selectedScanner,
          isBreakOut: !(selectedScanner?.scannerName ?? '').toLowerCase().contains('candlestick patterns'),
          isShowCandlePattern: (selectedScanner?.scannerName ?? '').toLowerCase().contains('candlestick pattern'),
          onNotificationCreated: ({required notificationData}) {
            notificationBloc.add(AddNotificationInListEvent(notificationData: notificationData));
            if ((notificationData.scannerName ?? '').toLowerCase().contains('candlestick pattern')) {
              tabController.animateTo(0);
            }
            else if ((notificationData.scannerName ?? '').toLowerCase().contains('52-wk breakout')) {
              tabController.animateTo(1);
            }
          },
        );
      },
    );
  }

}
