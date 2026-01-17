import 'package:css_flutter/Api/ResponseModels/Notification/NotificationResponseModels.dart';
import 'package:css_flutter/Blocs/Notification/notification_bloc.dart';
import 'package:css_flutter/Presentation/Notifications/CreatedNotificationsScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class TriggeredNotificationScreen extends StatefulWidget {
  const TriggeredNotificationScreen({super.key});

  @override
  State<TriggeredNotificationScreen> createState() => _TriggeredNotificationScreenState();
}

class _TriggeredNotificationScreenState extends State<TriggeredNotificationScreen> with TickerProviderStateMixin {

  final notificationBloc = getIt.get<NotificationBloc>();

  late TabController tabController;

  ValueNotifier<int> vnSelectedTab = ValueNotifier(0);

  bool isShowAd = true;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);

    notificationBloc.add(FetchTriggeredNotificationListEvent(userId: Constant.getUserId));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Notification',
          actionsPadding: EdgeInsets.only(right: 15),
          actionsList: [
            SharedWidgets.circleSvgBtn(
              icon: AppIcons.icSettings,
              iconHeight: 18,
              onTap: () {
                Get.to(() => CreatedNotificationsScreen());
              },
            ),
          ],
        ),
        bottomNavigationBar: bottomAdWidget(),
        body: BlocBuilder(
          bloc: notificationBloc,
          builder: (context, state) {
            if (state is FetchTriggeredNotificationsLoadingState) {
              return loadingLayout();
            }
            else if (state is FetchTriggeredNotificationsCompleteState) {
              tabController = TabController(length: state.notificationTypesMap.length, vsync: this);
              return Column(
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
                    tabs: state.notificationTypesMap.entries.map((entry) {
                      return SizedBox(
                        height: 40,
                        child: Tab(
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            alignment: Alignment.center,
                            child: Text(entry.key), // Or entry.key if dynamic
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: TabBarView(
                      controller: tabController,
                      children: state.notificationTypesMap.entries.map((entry) {
                        return tabViewItem(entry.key, entry.value);
                      }).toList()
                    )
                  ),
                ],
              );
            }
            else {
              return noDataLayout();
            }
          },
        ),
      )
    );
  }

  Widget tabViewItem(String key, List<Notifications> notificationList) {
    if (key.toLowerCase() == 'candlestick patterns') {
      return candlestickPatternListview(
        notificationList: notificationList
      );
    } else {
      return breakoutListView(
        notificationList: notificationList,
        isDayBreakOut: key.toLowerCase() == 'day breakout'
      );
    }
  }

  Widget candlestickPatternListview({required List<Notifications> notificationList}) {

    String formatDate(String dateStr) {
      final date = DateTime.parse(dateStr);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    }

    final groupedCandleNotificationList = AppController.groupByDate<Notifications>(
      items: notificationList,
      getDateField: (t) => t.triggerTime ?? '',
      formatDate: formatDate,
    );
    List<String> groupKeys = groupedCandleNotificationList.keys.toList();

    return Visibility(
      visible: groupKeys.isNotEmpty,
      replacement: noDataLayout(),
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(vertical: 15),
        itemCount: groupKeys.length,
        separatorBuilder: (context, index) => const SizedBox(height: 20),
        itemBuilder: (context, index) {

          final groupTitle = groupKeys[index];
          final groupItems = groupedCandleNotificationList[groupTitle]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header for each group
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SharedWidgets.textSemiBold(
                    text: formatGroupHeader(groupTitle),
                    textColor: AppColor.textGray,
                    textSize: 16
                ),
              ),
              const SizedBox(height: 15),
              // Items under each group
              ...groupItems.map((Notifications item) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SharedWidgets.textSemiBold(
                                  text: item.instrument ?? '',
                                  textSize: 18
                              ),
                              SharedWidgets.textRegular(
                                text: item.patternName ?? '',
                              ),
                              const SizedBox(height: 5),
                              SharedWidgets.textRegular(
                                  text: item.timeFrame ?? '',
                                  textSize: 13
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SharedWidgets.textRegular(
                                  text: (item.triggerTime ?? '').formatDate(DateFormats.hhMm),
                                  textSize: 13
                              ),
                              const SizedBox(height: 5,),
                              SharedWidgets.textSemiBold(
                                  text: item.callType ?? '',
                                  textSize: 15,
                                  textColor: ((item.callType ?? '').toLowerCase().contains('buy')) ? Colors.green : Colors.red,
                                  align: TextAlign.end
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SharedWidgets.horizontalDivider(height: 0.5),
                  ],
                );
              }),
            ],
          );
        },
      )
    );
  }

  Widget breakoutListView({
    required List<Notifications> notificationList,
    bool isDayBreakOut = false,
  }) {
    String formatDate(String dateStr) {
      final date = DateTime.parse(dateStr);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    }

    final groupedNotificationList = AppController.groupByDate<Notifications>(
      items: notificationList,
      getDateField: (t) => t.triggerTime ?? '',
      formatDate: formatDate,
    );

    List<String> groupKeys = groupedNotificationList.keys.toList();
    return Visibility(
      visible: groupKeys.isNotEmpty,
      replacement: noDataLayout(),
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(vertical: 15),
        itemCount: groupKeys.length,
        separatorBuilder: (context, index) => const SizedBox(height: 20),
        itemBuilder: (context, index) {
          final groupTitle = groupKeys[index];
          final groupItems = groupedNotificationList[groupTitle]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header for each group
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SharedWidgets.textSemiBold(
                    text: formatGroupHeader(groupTitle),
                    textColor: AppColor.textGray,
                    textSize: 16
                ),
              ),
              const SizedBox(height: 5),
              // Items under each group
              ...groupItems.map((item) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SharedWidgets.textSemiBold(
                                  text: item.instrument ?? '',
                                  textSize: 18
                              ),
                              SharedWidgets.textRegular(
                                text: '${isDayBreakOut ? 'Day' : '52-Wk'} ${(item.isHighBreakout ?? false) ? 'High' : (item.isLowBreakout ?? false) ? 'Low' : ''} Breakout at',
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SharedWidgets.textRegular(
                                  text: (item.triggerTime ?? '').formatDate(DateFormats.hhMm),
                                  textSize: 13
                              ),
                              const SizedBox(height: 5,),
                              SharedWidgets.textSemiBold(
                                  text: AppController.doubleFormat(value: (item.price ?? 0).toString()),
                                  textSize: 17,
                                  textColor: (item.price ?? 0).isNegative ? Colors.red : Colors.green
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SharedWidgets.horizontalDivider(height: 0.5),
                  ],
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget loadingLayout() {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Shimmer.fromColors(
            baseColor: AppColor.shimmerBaseColor,
            highlightColor: AppColor.shimmerHighlightColor,
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 150,
                  decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(20)
                  ),
                ),
                const SizedBox(width: 20),
                Container(
                  height: 40,
                  width: 150,
                  decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(20)
                  ),
                ),
                const SizedBox(width: 20),
                Container(
                  height: 40,
                  width: 150,
                  decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(20)
                  ),
                ),
              ],
            ),
          ),
        ),
        Flexible(
            child: TabBarView(
              controller: tabController,
                children: [
                  loadingList(),
                  loadingList(),
                  loadingList(),
                ]
            )
        ),
      ],
    );
  }

  Widget loadingList() {
    return ListView.separated(
      shrinkWrap: true,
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
                      height: 12,
                      width: 130,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 12,
                      width: 170,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 12,
                      width: 150,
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
              text: "No alert signals have triggered yet!",
              textSize: 20,
              maxLine: 5,
              align: TextAlign.center
            ),
          ),
          SharedWidgets.textRegular(
            text: "Tap below to manage your alert preferences.",
            textSize: 15,
            textColor: AppColor.textGray,
          ),
          const SizedBox(height: 20),
          SharedWidgets.commonButton(
            title: 'Manage Notifications',
            width: Get.width * 0.65,
            isBorderButton: true,
            prefixSvgIcon: AppIcons.icSettings,
            prefixIconHeight: 20,
            prefixIconColor: AppColor.primaryColor,
            borderColor: AppColor.primaryColor,
            buttonColor: Colors.transparent,
            onClick: () {
              Get.to(() => CreatedNotificationsScreen());
            },
          ),
        ],
      ),
    );
  }

  String formatGroupHeader(String dateStr) {
    try {
      final inputFormat = DateFormat('dd-MM-yyyy');
      final date = inputFormat.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(Duration(days: 1));
      final dateOnly = DateTime(date.year, date.month, date.day);

      final outputDate = DateFormat('dd MMMM yyyy').format(date);

      if (dateOnly == today) return 'Today, $outputDate';
      if (dateOnly == yesterday) return 'Yesterday, $outputDate';
      return outputDate;
    } catch (_) {
      return dateStr; // fallback if parsing fails
    }
  }

  Widget bottomAdWidget() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BannerAdWidget(
          isActive: AppController.checkAdIsActive(adLocation: Constant.notificationList),
          bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.notificationList)
        ),
      ],
    );
  }

}
