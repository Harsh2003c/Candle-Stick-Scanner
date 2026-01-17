import 'package:auto_size_text/auto_size_text.dart';
import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/DayBreakOut/DayBreakOutResponseModels.dart';
import 'package:css_flutter/Blocs/DayBreakOutAnd52Wk/day_break_out_bloc.dart';
import 'package:css_flutter/Presentation/Authentication/SignInScreen.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/CreateNotificationBottomSheet.dart';
import 'package:css_flutter/Presentation/CustomWidgets/AdInjectorListView.dart';
import 'package:css_flutter/Presentation/CustomWidgets/PriceRangeIndicator.dart';
import 'package:css_flutter/Presentation/DayBreakOutAnd52Wk/BreakOutStockDetailScreen.dart';
import 'package:css_flutter/Presentation/HomeScreen/HomeScreen.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:event/event.dart' as value;
import 'package:flutter_bloc/flutter_bloc.dart';

class DayBreakOutScreen extends StatefulWidget {

  const DayBreakOutScreen({
    super.key,
    required this.scannerData,
    // this.isDayBreakout = false,
    this.fromNotification = false,
  });

  // final bool isDayBreakout;
  final Scanners scannerData;
  final bool fromNotification;

  @override
  State<DayBreakOutScreen> createState() => _DayBreakOutScreenState();
}

class _DayBreakOutScreenState extends State<DayBreakOutScreen> with TickerProviderStateMixin {

  final dayBreakoutBloc = getIt.get<DayBreakOutBloc>();

  ScrollController scrollController1 = ScrollController();
  ScrollController scrollController2 = ScrollController();

  ValueNotifier<ExchangeListResponse> vnSelectedExchange = ValueNotifier(ExchangeListResponse());
  ValueNotifier<bool> isApiLoading = ValueNotifier(true);
  ValueNotifier<String> vnType = ValueNotifier('52wk');
  
  bool isDayBreakout = false;

  TextEditingController searchController = TextEditingController();
  late TabController tabController;

  num maxHighPercentage = 0;
  num maxLowPercentage = 0;

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 2, vsync: this)..addListener(() {
      searchController.clear();
      if (!tabController.indexIsChanging) {
        dayBreakoutBloc.add(SearchBreakOutEvent(
          filter: '',
          tabIndex: tabController.index == 0 ? 1 : 0,
        ));
      }
    });

    AppController.getExchangeList();

    vnSelectedExchange.value = Constant.exchangeList.firstWhere(
      (element) => (element.exchange ?? '').toLowerCase() == 'nse',
      orElse: () => Constant.exchangeList.first,
    );
    AppController.getSymbolList(exchangeId: vnSelectedExchange.value.exchangeCode ?? '');

    dayBreakoutBloc.add(FetchDayBreakoutListEvent(
      exchangeCode: vnSelectedExchange.value.exchangeCode ?? ''
    ));

    tabController.addListener(() {
      FocusManager.instance.primaryFocus!.unfocus();
      Constant.manageAppBarVisibilityEvent.broadcast(value.Value(tabController.index));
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
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SafeArea(
          top: false,
          bottom: true,
          child: Scaffold(
            appBar: CustomAppBar(
              title: 'Breakout',
              scrollController1: scrollController1,
              scrollController2: scrollController2,
              actionsPadding: const EdgeInsets.only(right: 15),
              actionsList: [
                SharedWidgets.circleSvgBtn(
                  icon: AppIcons.icInfo,
                  iconHeight: 20,
                  iconPadding: const EdgeInsets.all(5),
                  onTap: () {
                    AppController.incrementAndShowInterstitialIfNeeded(
                      isActive: AppController.checkAdIsActive(adLocation: Constant.scannerDetailsInterstitialAd),
                      onProceed: () {
                        Get.to(() => ScannerInfoScreen(scannerData: widget.scannerData));
                      },
                    );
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
            body: DefaultTabController(
              length: 2,
              child: Column(
                children: [

                  // TODO : Tab View
                  Padding(
                    padding: AppDimensions.appPadding,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        color: AppColor.black,
                        padding: const EdgeInsets.all(4),
                        child: SizedBox(
                          height: 45,
                          child: TabBar(
                            controller: tabController,
                            labelColor: AppColor.white,
                            labelStyle: SharedWidgets.textStyleMedium(textSize: 18),
                            unselectedLabelColor: AppColor.textGray,
                            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                            indicator: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColor.textGray.withAlpha(77),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            dividerColor: Colors.transparent,
                            tabs: [
                              Tab(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(AppIcons.icHigh, height: 20),
                                    const SizedBox(width: 15),
                                    Text('High', style: SharedWidgets.textStyleMedium(textSize: 16)),
                                  ],
                                ),
                              ),
                              Tab(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(AppIcons.icLow, height: 20),
                                    const SizedBox(width: 15),
                                    Text('Low', style: SharedWidgets.textStyleMedium(textSize: 16)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // TODO : Type Radio Button
                  ValueListenableBuilder(
                    valueListenable: vnType,
                    builder: (context, value, child) {
                      return Padding(
                        padding: AppDimensions.appPadding,
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  changeType(isDayBreakOut: false);
                                },
                                child: Row(
                                  children: [
                                    Transform.scale(
                                      scale: 1.4,
                                      child: Radio(
                                        value: '52wk',
                                        groupValue: vnType.value,
                                        activeColor: AppColor.primaryColor,
                                        visualDensity: VisualDensity(vertical: -4, horizontal: -4),
                                        onChanged: (value) {
                                          changeType(isDayBreakOut: false);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    SharedWidgets.textMedium(
                                      text: '52-Wk Breakout',
                                    )
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  changeType(isDayBreakOut: true);
                                },
                                child: Row(
                                  children: [
                                    Transform.scale(
                                      scale: 1.4,
                                      child: Radio(
                                        value: 'Day Breakout',
                                        groupValue: vnType.value,
                                        activeColor: AppColor.primaryColor,
                                        visualDensity: VisualDensity(vertical: -4, horizontal: -4),
                                        onChanged: (value) {
                                          changeType(isDayBreakOut: true);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    SharedWidgets.textMedium(
                                      text: 'Day Breakout',
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // TODO : Search and Exchange Filter
                  Padding(
                    padding: AppDimensions.appPadding.copyWith(bottom: 15),
                    child: Row(
                      children: [
                        Flexible(
                          child: ValueListenableBuilder(
                            valueListenable: isApiLoading,
                            builder: (context, value, child) {
                              return CustomEditBox(
                                readOnly: isApiLoading.value,
                                textEditingController: searchController,
                                height: 43,
                                hintText: 'Search Symbol',
                                isShowPrefixIcon: true,
                                prefixSvgIcon: AppIcons.icSearch,
                                prefixIconSize: 30,
                                bgColor: AppColor.cardColor,
                                borderColor: Colors.transparent,
                                borderRadius: 50,
                                onTextChange: ({value}) {
                                  dayBreakoutBloc.add(SearchBreakOutEvent(
                                    filter: value ?? '',
                                    tabIndex: tabController.index,
                                  ));
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        ValueListenableBuilder(
                          valueListenable: vnSelectedExchange,
                          builder: (context, value, child) {
                            return SharedWidgets.selectExchangeButton(
                              context: context,
                              selectedExchange: value,
                              onSelectExchange: ({selectedExchange}) {
                                FocusManager.instance.primaryFocus?.unfocus();
                                if (vnSelectedExchange.value.exchangeCode == selectedExchange?.exchangeCode) {
                                  return;
                                }
                                searchController.clear();
                                vnSelectedExchange.value = selectedExchange!;
                                dayBreakoutBloc.add(FetchDayBreakoutListEvent(
                                  exchangeCode: selectedExchange.exchangeCode ?? '',
                                ));
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  BlocBuilder(
                    bloc: dayBreakoutBloc,
                    builder: (context, state) {
                      if (state is FetchDayBreakoutListLoadingState) {
                        toggleLoading(isLoading: true);
                        return loadingLayout();
                      } else if (state is FetchDayBreakoutListCompleteState) {
                        toggleLoading(isLoading: false);
                        if (!state.isSearching) {
                          if (state.displayHigherList.isNotEmpty) {
                            maxHighPercentage = state.displayHigherList.map((e) => (e.highPercentage ?? 0)).reduce((a, b) => a > b ? a : b);
                          }
                          if (state.displayLowerList.isNotEmpty) {
                            maxLowPercentage = state.displayLowerList.map((e) => (e.lowPercentage ?? 0)).reduce((a, b) => a < b ? a : b);
                          }
                        }
                        return Flexible(
                          child: TabBarView(
                            controller: tabController,
                            children: [
                              highBreakOutListView(breakOutList: state.displayHigherList),
                              lowBreakOutListView(breakOutList: state.displayLowerList),
                            ],
                          ),
                        );
                      } else {
                        toggleLoading(isLoading: false);
                        return Expanded(child: noDataLayout());
                      }
                    },
                  )
                ],
              ),
            ),
          )
        ),
      ),
    );
  }

  void toggleLoading({required bool isLoading}) {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      isApiLoading.value = isLoading;
    });
  }

  Widget highBreakOutListView({
    required List<BreakOutData> breakOutList,
  }) {
    return Visibility(
      visible: breakOutList.isNotEmpty,
      replacement: noDataLayout(),
      child: AdInjectorListView<BreakOutData>(
        controller: scrollController1,
        physics: const BouncingScrollPhysics(),
        adInterval: 3,
        padding: AppDimensions.appPadding.copyWith(top: 0),
        dataList: breakOutList,
        adBuilder: () {
          return BannerAdWidget(
            isActive: AppController.checkAdIsActive(adLocation: Constant.dayBreakOut),
            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.dayBreakOut)
          );
        },
        itemBuilder: (context, item, index) {
          final breakOutData = item;
          return Stack(
            children: [
              Container(
                width: Get.width,
                margin: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                    color: AppColor.cardColor,
                    borderRadius: BorderRadius.circular(10)
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      AppController.incrementAndShowInterstitialIfNeeded(
                        isActive: AppController.checkAdIsActive(adLocation: Constant.scannerSymbolDetailsInterstitialAd),
                        onProceed: () {
                          Get.to(() => BreakOutStockDetailScreen(
                            stockData: breakOutData,
                            isHigh: true,
                            selectedExchange: vnSelectedExchange.value,
                            selectedScanner: widget.scannerData,
                            isDayBreakOut: isDayBreakout,
                            maxHighPercentage: maxHighPercentage,
                            maxLowPercentage: maxLowPercentage,
                          ));
                        },
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SharedWidgets.textSemiBold(
                                          text: '${breakOutData.instrumentName ?? ''} ${AppString.dot}',
                                          textSize: 16
                                      ),
                                      const SizedBox(width: 5),
                                      SharedWidgets.textRegular(
                                          text: AppController.getExchangeName(exchange: breakOutData.instrumentExchange ?? ''),
                                          textSize: 12
                                      ),
                                    ],
                                  ),
                                  SharedWidgets.textRegular(
                                      text: breakOutData.companyName ?? '',
                                      textSize: 12
                                  ),
                                ],
                              ),
                              Visibility(
                                visible: !isDayBreakout,
                                child: SharedWidgets.circleSvgBtn(
                                  iconHeight: 18,
                                  backgroundColor: Colors.transparent,
                                  borderColor: AppColor.white.withValues(alpha: 0.1),
                                  icon: AppIcons.icNotification2,
                                  onTap: () {
                                    if (SubscriptionManager.isPurchased) {
                                      showCreateNotificationBottomSheet(
                                        instrumentName: breakOutData.instrumentName ?? '',
                                        instrumentId: breakOutData.instrumentId ?? '',
                                      );
                                      return;
                                    } else {
                                      if (Constant.totalCreatedNotificationsCount < Constant.maxNotificationLimit) {
                                        showCreateNotificationBottomSheet(
                                          instrumentName: breakOutData.instrumentName ?? '',
                                          instrumentId: breakOutData.instrumentId ?? '',
                                        );
                                      } else {
                                        AppController.showRewardAdConfirmationBottomSheet(
                                          context: context,
                                          name: '',
                                          isFromNotification: true,
                                          onRewardEarned: () async {},
                                        );
                                      }
                                    }
                                  },
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 6),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SharedWidgets.textRegular(
                                          text: 'Current Price',
                                          textSize: 13
                                      ),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          SharedWidgets.textSemiBold(
                                              text: AppController.doubleFormat(value: (breakOutData.currentPrice ?? '').toString()),
                                              textSize: 16
                                          ),
                                          const SizedBox(width: 5),
                                          SizedBox(
                                            width: constraints.maxWidth / 3,
                                            child: priceDiffText(
                                                targetPrice: breakOutData.currentPrice ?? 0,
                                                currentPrice: breakOutData.prvDayClose ?? 0,
                                                showColor: true
                                            ),
                                          )
                                        ],
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      SharedWidgets.textRegular(
                                          text: 'Near to high',
                                          textSize: 13
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          SizedBox(
                                            width: constraints.maxWidth / 3,
                                            child: priceDiffText(
                                                currentPrice: breakOutData.currentPrice ?? 0,
                                                targetPrice: (breakOutData.high ?? 0),
                                                textAlign: TextAlign.end
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                          SharedWidgets.horizontalDivider(
                            verPadding: 8,
                            dividerColor: AppColor.white.withValues(alpha: 0.1),
                          ),
                          PriceRangeIndicator(
                              leftTitle: isDayBreakout ? 'Day Low' : '52W Low',
                              rightTitle: isDayBreakout ? 'Day High' : '52W High',
                              minValue: 0,
                              maxValue: maxHighPercentage.toDouble(),
                              currentValue: (breakOutData.highPercentage ?? 0).toDouble(),
                              leftValue: (breakOutData.low ?? 0).toDouble(),
                              rightValue: (breakOutData.high ?? 0).toDouble(),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      )
    );
  }

  Widget lowBreakOutListView({
    required List<BreakOutData> breakOutList,
  }) {
    return Visibility(
        visible: breakOutList.isNotEmpty,
        replacement: noDataLayout(),
        child: AdInjectorListView<BreakOutData>(
          controller: scrollController2,
          physics: const BouncingScrollPhysics(),
          adInterval: 3,
          padding: AppDimensions.appPadding.copyWith(top: 0),
          dataList: breakOutList,
          adBuilder: () {
            return BannerAdWidget(
              isActive: AppController.checkAdIsActive(adLocation: isDayBreakout ? Constant.dayBreakOut : Constant.fiftyTwoWeek),
                bannerAdSize: AppController.getBannerAdSize(adLocation: isDayBreakout ? Constant.dayBreakOut : Constant.fiftyTwoWeek)
            );
          },
          itemBuilder: (context, item, index) {
            final breakOutData = item;
            return Container(
              width: Get.width,
              margin: const EdgeInsets.symmetric(vertical: 5),
              padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
              decoration: BoxDecoration(
                  color: AppColor.cardColor,
                  borderRadius: BorderRadius.circular(10)
              ),
              child: InkWell(
                onTap: () {
                  AppController.incrementAndShowInterstitialIfNeeded(
                    isActive: AppController.checkAdIsActive(adLocation: Constant.scannerSymbolDetailsInterstitialAd),
                    onProceed: () {
                      Get.to(() => BreakOutStockDetailScreen(
                        stockData: breakOutData,
                        isHigh: false,
                        selectedExchange: vnSelectedExchange.value,
                        selectedScanner: widget.scannerData,
                        maxHighPercentage: maxHighPercentage,
                        maxLowPercentage: maxLowPercentage,
                      ));
                    },
                  );
                },
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                SharedWidgets.textSemiBold(
                                    text: '${breakOutData.instrumentName ?? ''} ${AppString.dot}',
                                    textSize: 16
                                ),
                                const SizedBox(width: 5),
                                SharedWidgets.textRegular(
                                    text: AppController.getExchangeName(exchange: breakOutData.instrumentExchange ?? ''),
                                    textSize: 12
                                ),
                              ],
                            ),
                            SharedWidgets.textRegular(
                                text: breakOutData.companyName ?? '',
                                textSize: 12
                            ),
                          ],
                        ),
                        Visibility(
                          visible: !isDayBreakout,
                          child: SharedWidgets.circleSvgBtn(
                            iconHeight: 18,
                            backgroundColor: Colors.transparent,
                            borderColor: AppColor.white.withValues(alpha: 0.1),
                            icon: AppIcons.icNotification2,
                            onTap: () {
                              if (SubscriptionManager.isPurchased) {
                                showCreateNotificationBottomSheet(
                                  instrumentName: breakOutData.instrumentName ?? '',
                                  instrumentId: breakOutData.instrumentId ?? '',
                                );
                                return;
                              } else {
                                if (Constant.totalCreatedNotificationsCount < Constant.maxNotificationLimit) {
                                  showCreateNotificationBottomSheet(
                                    instrumentName: breakOutData.instrumentName ?? '',
                                    instrumentId: breakOutData.instrumentId ?? '',
                                  );
                                } else {
                                  AppController.showRewardAdConfirmationBottomSheet(
                                    context: context,
                                    name: '',
                                    isFromNotification: true,
                                    onRewardEarned: () async {},
                                  );
                                }
                              }
                            },
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 6),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SharedWidgets.textRegular(
                                    text: 'Current Price',
                                    textSize: 13
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SharedWidgets.textSemiBold(
                                        text: AppController.doubleFormat(value: (breakOutData.currentPrice ?? '').toString()),
                                        textSize: 16
                                    ),
                                    const SizedBox(width: 5),
                                    SizedBox(
                                      width: constraints.maxWidth / 3,
                                      child: priceDiffText(
                                          targetPrice: breakOutData.currentPrice ?? 0,
                                          currentPrice: breakOutData.prvDayClose ?? 0,
                                          showColor: true
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                SharedWidgets.textRegular(
                                    text: 'Near to low',
                                    textSize: 13
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    SizedBox(
                                      width: constraints.maxWidth / 3,
                                      child: priceDiffText(
                                          currentPrice: breakOutData.currentPrice ?? 0,
                                          targetPrice: (breakOutData.low ?? 0),
                                          textAlign: TextAlign.end
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    SharedWidgets.horizontalDivider(
                      verPadding: 8,
                      dividerColor: AppColor.white.withValues(alpha: 0.1),
                    ),
                    PriceRangeIndicator(
                        leftTitle: isDayBreakout ? 'Day Low' : '52W Low',
                        rightTitle: isDayBreakout ? 'Day High' : '52W High',
                        minValue: maxLowPercentage.toDouble(),
                        maxValue: 0,
                        currentValue: (breakOutData.lowPercentage ?? 0).toDouble(),
                        leftValue: (breakOutData.low ?? 0).toDouble(),
                        rightValue: (breakOutData.high ?? 0).toDouble(),
                        isLow: true,
                    )
                  ],
                ),
              ),
            );
          },
        )
    );
  }

  Widget loadingLayout() {
    return Flexible(
      child: TabBarView(
          children: [
            loadingList(),
            loadingList(),
          ]
      ),
    );
  }

  Widget loadingList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: AppDimensions.appPadding.copyWith(top: 0),
      itemCount: 20,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Shimmer.fromColors(
            baseColor: AppColor.shimmerBaseColor,
            highlightColor: AppColor.shimmerHighlightColor,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColor.cardColor),
                borderRadius: BorderRadius.circular(10)
              ),
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 15,
                            width: 100,
                            decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(10)
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            height: 15,
                            width: 130,
                            decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(10)
                            ),
                          ),
                        ],
                      ),
                      Visibility(
                        visible: !isDayBreakout,
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                              color: AppColor.white,
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 15,
                            width: 100,
                            decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(10)
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            height: 15,
                            width: 130,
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
                          Container(
                            height: 15,
                            width: 100,
                            decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(10)
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            height: 15,
                            width: 130,
                            decoration: BoxDecoration(
                                color: AppColor.white,
                                borderRadius: BorderRadius.circular(10)
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SharedWidgets.horizontalDivider(verPadding: 10),
                  Container(
                    height: 60,
                    width: Get.width,
                    decoration: BoxDecoration(
                        color: AppColor.white,
                        borderRadius: BorderRadius.circular(10)
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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

  Widget priceDiffText({
    required num currentPrice,
    required num targetPrice,
    TextAlign textAlign = TextAlign.start,
    bool showColor = false,
  }) {
    final num diff = targetPrice - currentPrice;
    final String priceDiff = AppController.doubleFormat(value: diff.toString());

    String percentage;
    if (currentPrice == 0) {
      percentage = '(--%)';
    } else {
      percentage = '(${((diff / currentPrice) * 100).toStringAsFixed(2)}%)';
    }

    final Color textColor = diff.isNegative ? Colors.red : Colors.green;

    return AutoSizeText(
      '$priceDiff$percentage',
      // '222',
      textAlign: textAlign,
      minFontSize: 7,
      maxFontSize: 14,
      maxLines: 1,
      style: TextStyle(
        color: showColor ? textColor : AppColor.white,
        // fontSize: 10,
      ),
    );
  }

  void showCreateNotificationBottomSheet({
    String instrumentName = '',
    String instrumentId = '',
  }) {
    if (Constant.currentUser == null) {
      Get.to(() => SignInScreen(
        onSignedUpSuccess: () {
          showCreateNotificationBottomSheet();
        },
      ));
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return CreateNotificationBottomSheet(
          selectedScanner: widget.scannerData,
          isBreakOut: true,
          selectedExchange: vnSelectedExchange.value.exchange,
          selectedSymbol: SymbolListResponse(
            instrument: instrumentName,
            id: instrumentId,
          ),
          isShowCandlePattern: false,
          onNotificationCreated: ({required notificationData}) {},
        );
      },
    );
  }

  void changeType({required bool isDayBreakOut}) {
    if (isDayBreakOut) {
      vnType.value = 'Day Breakout';
    } else {
      vnType.value = '52wk';
    }
    isDayBreakout = isDayBreakOut;
    dayBreakoutBloc.add(UpdateTypeEvent(isDayBreakOut: isDayBreakOut));
    searchController.clear();
  }

}
