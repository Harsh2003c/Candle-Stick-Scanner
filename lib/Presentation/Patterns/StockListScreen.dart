import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/CandleChartData/CandleChartData.dart';
import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Blocs/Pattern/pattern_bloc.dart';
import 'package:css_flutter/Presentation/CustomWidgets/AdInjectorListView.dart';
import 'package:css_flutter/Presentation/HomeScreen/HomeScreen.dart';
import 'package:css_flutter/Presentation/Patterns/FilterScreen.dart';
import 'package:css_flutter/Presentation/Patterns/PatternDetailScreen.dart';
import 'package:css_flutter/Presentation/Patterns/PatternInfoScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StockListScreen extends StatefulWidget {

  const StockListScreen({
    super.key,
    required this.patternData,
    required this.scannerData,
    this.fromNotification = false,
  });

  final Patterns patternData;
  final bool fromNotification;
  final Scanners? scannerData;

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> {

  final patternBloc = getIt.get<PatternBloc>();

  final _scrollController = ScrollController();

  bool isShowInterstitialAd = true;
  bool isShowPatternInfoInterstitialAd = true;

  @override
  void initState() {
    super.initState();
    callFetchPatternStockListEvent();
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
            title: widget.patternData.patternName ?? '',
            actionsPadding: EdgeInsets.only(right: 13),
            actionsList: [
              SharedWidgets.circleSvgBtn(
                icon: AppIcons.icInfo,
                iconHeight: 20,
                iconPadding: EdgeInsets.all(5),
                onTap: () {
                  AppController.incrementAndShowInterstitialIfNeeded(
                    isActive: AppController.checkAdIsActive(adLocation: Constant.patternInfoInterstitialAd),
                    onProceed: () {
                      Get.to(() => PatternInfoScreen(patternData: widget.patternData));
                    },
                  );
                },
              ),
              const SizedBox(width: 10),
              SharedWidgets.circleSvgBtn(
                icon: AppIcons.icFilter,
                iconHeight: 14,
                iconPadding: EdgeInsets.all(8),
                onTap: () {
                  Get.to(() => FilterScreen())!.then((value) {
                    if (value != null && value == true) {
                      patternBloc.skip = 0;
                      callFetchPatternStockListEvent();
                    }
                  });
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
          body: BlocBuilder(
            bloc: patternBloc,
            builder: (context, state) {
              if (state is FetchPatternStockListLoadingState) {
                return loadingLayout();
              }
              else if (state is FetchPatternStockListCompleteState) {
                return stocksList(patternStockList: state.patternStockList);
              }
              else {
                return noDataLayout();
              }
            },
          ),
        )
      ),
    );
  }

  Widget stocksList({required List<PatternStockData> patternStockList}) {
    // printLog(tag: "patternStockList.length", msg: "${patternBloc.total} - ${patternStockList.length}");
    return Visibility(
      visible: patternStockList.isNotEmpty,
      replacement: noDataLayout(),
      child: AdInjectorListView<PatternStockData>(
        controller: _scrollController,
        adInterval: 3,
        enableLoadMore: true,
        isLoadingMore: (patternBloc.total > patternStockList.length && !patternBloc.isFetchingPatterns),
        onLoadMore: () {
          if (patternBloc.total > patternStockList.length && !patternBloc.isFetchingPatterns) {
            patternBloc.isFetchingPatterns = true;
            patternBloc.skip = patternStockList.length;
            callFetchPatternStockListEvent();
          }
        },
        padding: AppDimensions.appPadding.copyWith(top: 0),
        dataList: patternStockList,
        adBuilder: () {
          return BannerAdWidget(
            isActive: AppController.checkAdIsActive(adLocation: Constant.patternCallsList),
            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.patternCallsList)
          );
        },
        separator: const SizedBox(height: 10),
        onItemTap: (item, index) {
          AppController.incrementAndShowInterstitialIfNeeded(
            isActive: AppController.checkAdIsActive(adLocation: Constant.patternInfoInterstitialAd),
            onProceed: () {
              Get.to(() => PatternDetailScreen(
                stockData: item,
                patternData: widget.patternData,
                scannerData: widget.scannerData,
              ));
            },
          );
        },
        itemBuilder: (context, item, index) {
          final stockData = patternStockList[index];
          if (index >= patternStockList.length) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                child: SharedWidgets.commonCircularIndicator(),
              ),
            );
          } else {
            return listViewItem(stockData: stockData, index: index);
          }
        },
      )
    );
  }

  Widget listViewItem({required PatternStockData stockData, required int index}) {
    List<String> parts = (stockData.lastCandleOhlc ?? '').split(',');

    String open = parts[0];
    String high = parts[1];
    String low = parts[2];
    String close = parts[3];

    final times = stockData.lastCandles?.reversedList.map((e) => e.time).toList();

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          // margin: EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: AppColor.cardColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    height: 190,
                    width: Get.width,
                    padding: EdgeInsets.only(top: 35, right: 5, bottom: 10, left: 5),
                    decoration: BoxDecoration(
                      color: AppColor.black,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: RepaintBoundary(
                      child: SharedWidgets.candleChart(
                          candleList: (stockData.lastCandles?.reversedList ?? []).map((e) {
                            return CandleChartData(
                              open: e.open,
                              high: e.high,
                              low: e.low,
                              close: e.close,
                              time: e.time,
                            );
                          },).toList()
                      )
                    ),
                  ),
                  Visibility(
                    visible: (stockData.callType ?? '').isNotEmpty,
                    child: Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 3, horizontal: 8),
                        decoration: BoxDecoration(
                          color: getCallTypeColor(callType: stockData.callType ?? '', isBgColor: true),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: SharedWidgets.textRegular(
                          text: stockData.callType ?? '',
                          textColor: getCallTypeColor(callType: stockData.callType ?? ''),
                          textSize: 10
                        ),
                      )
                    ),
                  )
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SharedWidgets.textSemiBold(
                                    text: '${stockData.instrumentName ?? ''} ${AppString.dot}',
                                    textSize: 16
                                ),
                                const SizedBox(width: 5),
                                SharedWidgets.autoSizeText(
                                    text: AppController.getExchangeName(exchange: stockData.instrumentExchange ?? ''),
                                    textSize: 12
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                SvgPicture.asset(
                                  AppIcons.icClock2,
                                ),
                                const SizedBox(width: 5),
                                SharedWidgets.textRegular(
                                  text: stockData.timeFrame ?? '',
                                  // textSize: 12
                                ),
                                // SizedBox(
                                //   // width: constraints.maxWidth / 3,
                                //   child: SharedWidgets.autoSizeText(
                                //     text: stockData.timeFrame ?? '',
                                //     textAlign: TextAlign.end
                                //   ),
                                // )
                              ],
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: SharedWidgets.textRegular(
                                text: stockData.companyName ?? '',
                                textSize: 12
                              ),
                            ),
                            const SizedBox(width: 10),
                            Row(
                              children: [
                                SvgPicture.asset(
                                  AppIcons.icCalendar,
                                  height: 16,
                                ),
                                const SizedBox(width: 5),
                                SharedWidgets.textRegular(
                                  text: (stockData.callTime ?? '').formatDate(DateFormats.patternDateFormate),
                                  textSize: 12,
                                ),
                              ],
                            )
                          ],
                        )
                      ],
                    );
                    /*return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SharedWidgets.textSemiBold(
                                  text: '${stockData.instrumentName ?? ''} ${AppString.dot}',
                                  textSize: 16
                                ),
                                const SizedBox(width: 5),
                                SharedWidgets.autoSizeText(
                                  text: stockData.instrumentExchange ?? '',
                                  textSize: 12
                                ),
                              ],
                            ),
                            SharedWidgets.textRegular(
                              text: stockData.companyName ?? '',
                              textSize: 12
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                SvgPicture.asset(
                                  AppIcons.icClock2,
                                ),
                                const SizedBox(width: 5),
                                SharedWidgets.textRegular(
                                    text: stockData.timeFrame ?? '',
                                    // textSize: 12
                                ),
                                // SizedBox(
                                //   // width: constraints.maxWidth / 3,
                                //   child: SharedWidgets.autoSizeText(
                                //     text: stockData.timeFrame ?? '',
                                //     textAlign: TextAlign.end
                                //   ),
                                // )
                              ],
                            ),
                            Row(
                              children: [
                                SvgPicture.asset(
                                  AppIcons.icCalendar,
                                  height: 16,
                                ),
                                const SizedBox(width: 5),
                                SizedBox(
                                  width: constraints.maxWidth / 3.5,
                                  child: SharedWidgets.autoSizeText(
                                      text: (stockData.callTime ?? '').formatDate(DateFormats.istFormat),
                                      // textSize: 13
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ],
                    );*/
                  },
                ),
              ),
              SharedWidgets.horizontalDivider(
                verPadding: 10,
                horPadding: 5,
                dividerColor: AppColor.white.withValues(alpha: 0.1)
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      SharedWidgets.textRegular(
                        text: open,
                        textSize: 14
                      ),
                      SharedWidgets.textRegular(
                        text: 'OPEN',
                        textColor: AppColor.textGray,
                        textSize: 13
                      ),
                    ],
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    color: AppColor.white.withValues(alpha: 0.1),
                  ),
                  Column(
                    children: [
                      SharedWidgets.textRegular(
                        text: high,
                        textSize: 14,
                        textColor: Colors.green,
                      ),
                      SharedWidgets.textRegular(
                          text: 'HIGH',
                          textColor: AppColor.textGray,
                          textSize: 13
                      ),
                    ],
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    color: AppColor.white.withValues(alpha: 0.1),
                  ),
                  Column(
                    children: [
                      SharedWidgets.textRegular(
                        text: low,
                        textSize: 14,
                        textColor: Colors.red,
                      ),
                      SharedWidgets.textRegular(
                          text: 'LOW',
                          textColor: AppColor.textGray,
                          textSize: 13
                      ),
                    ],
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    color: AppColor.white.withValues(alpha: 0.1),
                  ),
                  Column(
                    children: [
                      SharedWidgets.textRegular(
                        text: close,
                        textSize: 14,
                        textColor: AppColor.yellow,
                      ),
                      SharedWidgets.textRegular(
                          text: 'CLOSE',
                          textColor: AppColor.textGray,
                          textSize: 13
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        /*Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  AppController.incrementAndShowInterstitialIfNeeded(
                    isActive: AppController.checkAdIsActive(adLocation: Constant.patternInfoInterstitialAd),
                    onProceed: () {
                      Get.to(() => PatternDetailScreen(
                        stockData: stockData,
                        patternData: widget.patternData,
                        heroKey: 'CandlestickChart$index',
                      ));
                    },
                  );
                },
              ),
            )
        )*/
      ],
    );
  }

  Widget loadingLayout() {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: AppDimensions.appPadding.copyWith(top: 0),
      itemCount: 20,
      separatorBuilder: (context, index) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        return loadingItem();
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
          Center(child: SvgPicture.asset(AppIcons.icNoData2, height: 200)),
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: SharedWidgets.textSemiBold(
                text: "Data Not Found!",
                textSize: 20
            ),
          ),
        ],
      ),
    );
  }

  Widget loadingItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Shimmer.fromColors(
        baseColor: AppColor.shimmerBaseColor,
        highlightColor: AppColor.shimmerHighlightColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 190,
              child: Container(
                width: Get.width,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(20.0)),
                child: Container(
                  height: 170,
                  decoration: BoxDecoration(
                    color: AppColor.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 12,
                        width: 110,
                        decoration: BoxDecoration(
                          color: AppColor.black,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 12,
                        width: 140,
                        decoration: BoxDecoration(
                          color: AppColor.black,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        height: 12,
                        width: 80,
                        decoration: BoxDecoration(
                          color: AppColor.black,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 12,
                        width: 140,
                        decoration: BoxDecoration(
                          color: AppColor.black,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SharedWidgets.horizontalDivider(
                verPadding: 10,
                horPadding: 5,
                dividerColor: AppColor.white.withValues(alpha: 0.1)
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Container(
                      height: 10,
                      width: 65,
                      decoration: BoxDecoration(
                        color: AppColor.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      height: 10,
                      width: 50,
                      decoration: BoxDecoration(
                        color: AppColor.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
                Container(
                  height: 30,
                  width: 1,
                  color: AppColor.white.withValues(alpha: 0.1),
                ),
                Column(
                  children: [
                    Container(
                      height: 10,
                      width: 65,
                      decoration: BoxDecoration(
                        color: AppColor.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      height: 10,
                      width: 50,
                      decoration: BoxDecoration(
                        color: AppColor.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
                Container(
                  height: 30,
                  width: 1,
                  color: AppColor.white.withValues(alpha: 0.1),
                ),
                Column(
                  children: [
                    Container(
                      height: 10,
                      width: 65,
                      decoration: BoxDecoration(
                        color: AppColor.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      height: 10,
                      width: 50,
                      decoration: BoxDecoration(
                        color: AppColor.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
                Container(
                  height: 30,
                  width: 1,
                  color: AppColor.white.withValues(alpha: 0.1),
                ),
                Column(
                  children: [
                    Container(
                      height: 10,
                      width: 65,
                      decoration: BoxDecoration(
                        color: AppColor.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      height: 10,
                      width: 50,
                      decoration: BoxDecoration(
                        color: AppColor.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Color getCallTypeColor({required String callType, bool isBgColor = false}) {
    String lowCaseCallType = callType.toLowerCase();
    if (lowCaseCallType == 'strong sell') {
      return AppColor.strongSell.withValues(alpha: isBgColor ? 0.1 : 1);
    } else if (lowCaseCallType == 'sell') {
      return AppColor.sell.withValues(alpha: isBgColor ? 0.2 : 1);
    } else if (lowCaseCallType == 'neutral') {
      return AppColor.nuetral.withValues(alpha: isBgColor ? 0.1 : 1);
    } else if (lowCaseCallType == 'buy') {
      return AppColor.buy.withValues(alpha: isBgColor ? 0.1 : 1);
    } else if (lowCaseCallType == 'strong buy') {
      return AppColor.strongBuy.withValues(alpha: isBgColor ? 0.1 : 1);
    }
    return isBgColor ? Colors.transparent : AppColor.white;
  }

  void callFetchPatternStockListEvent() async {
    patternBloc.add(FetchPatternStockListEvent(patternId: widget.patternData.patternId ?? ''));
  }

}
