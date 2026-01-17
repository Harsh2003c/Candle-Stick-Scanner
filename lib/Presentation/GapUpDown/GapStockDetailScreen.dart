import 'package:css_flutter/Api/ResponseModels/CandleChartData/CandleChartData.dart';
import 'package:css_flutter/Api/ResponseModels/GapUpDown/GapUpDownResponseModels.dart';
import 'package:css_flutter/Blocs/DayBreakOutAnd52Wk/day_break_out_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
// import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class GapStockDetailScreen extends StatefulWidget {

  const GapStockDetailScreen({
    super.key,
    required this.stockData,
    this.isGapDown = false,
  });

  final GapData stockData;
  final bool isGapDown;

  @override
  State<GapStockDetailScreen> createState() => _GapStockDetailScreenState();
}

class _GapStockDetailScreenState extends State<GapStockDetailScreen> {

  final dayBreakoutBloc = getIt.get<DayBreakOutBloc>();

  @override
  void initState() {
    super.initState();
    dayBreakoutBloc.add(FetchCandleDataEvent(
      exchangeCode: widget.stockData.instrumentExchange ?? '',
      symbol: widget.stockData.instrumentName ?? '',
    ));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        top: false,
        bottom: true,
        child: Scaffold(
          appBar: CustomAppBar(
            title: widget.stockData.instrumentName ?? '',
            actionsPadding: EdgeInsets.only(right: 15),
            actionsList: [
              SharedWidgets.circleSvgBtn(
                icon: AppIcons.icShare2,
                iconHeight: 18,
                iconPadding: EdgeInsets.all(8),
                onTap: () {
                  AppController.share(
                    text: getShareText(
                      stockName: widget.stockData.companyName ?? '',
                      price: widget.stockData.currentPrice ?? 0,
                      change: priceDiffText(
                        prevClose: widget.stockData.prvClose ?? 0,
                        todayOpen: widget.stockData.todayOpen ?? 0,
                        returnOnlyValue: true,
                      ),
                      isHigh: !widget.isGapDown,
                    )
                  );
                },
              ),
            ],
          ),
          bottomNavigationBar: bottomAdWidget(),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder(
                  bloc: dayBreakoutBloc,
                  builder: (context, state) {
                    if (state is FetchCandleDataLoadingState) {
                      return loadingLayout();
                    }
                    else if (state is FetchCandleDataCompleteState) {
                      final times = state.timeFrameData[state.selectedTimeFrameIndex.toInt()].candles?.reversedList;
                      return Column(
                        children: [
                          Container(
                            height: 200,
                            padding: EdgeInsets.all(15),
                            margin: AppDimensions.appPadding,
                            decoration: BoxDecoration(
                                color: AppColor.black,
                                borderRadius: BorderRadius.circular(10)
                            ),
                            child: SharedWidgets.candleChart(
                                candleList: (state.timeFrameData[state.selectedTimeFrameIndex.toInt()].candles?.reversedList ?? []).map((e) {
                                  return CandleChartData(
                                    open: e.open,
                                    high: e.high,
                                    low: e.low,
                                    close: e.close,
                                    time: e.dateTime,
                                  );
                                },).toList()
                            )

                            /*CandlestickChart(
                                CandlestickChartData(
                                    gridData: const FlGridData(show: false),
                                    titlesData: const FlTitlesData(show: false),
                                    borderData: FlBorderData(show: false),
                                    candlestickPainter: DefaultCandlestickPainter(
                                      candlestickStyleProvider: (spot, index) {
                                        return SharedWidgets.candleChartStyle(spot);
                                      },
                                    ),
                                    candlestickSpots: state.timeFrameData[state.selectedTimeFrameIndex.toInt()].candles?.reversedList.asMap().entries.map((entry) {
                                      final index = entry.key;
                                      final e = entry.value;
                                      return CandlestickSpot(
                                        x: index.toDouble(),
                                        open: (e.open ?? 0).toDouble(),
                                        high: (e.high ?? 0).toDouble(),
                                        low: (e.low ?? 0).toDouble(),
                                        close: (e.close ?? 0).toDouble(),
                                      );
                                    }).toList(),
                                    candlestickTouchData: CandlestickTouchData(
                                      enabled: true,
                                      touchTooltipData: CandlestickTouchTooltipData(
                                        fitInsideVertically: true,
                                        fitInsideHorizontally: true,
                                        getTooltipItems: (painter, touchedSpot, spotIndex) {
                                          final date = times?[spotIndex];
                                          final formatted = date != null ? DateFormat("dd MMM yyyy HH:mm").format(DateTime.parse(date.dateTime ?? '')) : "";
                                          return CandlestickTooltipItem(
                                            textAlign: TextAlign.left,
                                            textStyle: SharedWidgets.textStyleRegular(textSize: 10),
                                            "O: ${touchedSpot.open}\n"
                                                "H: ${touchedSpot.high}\n"
                                                "L: ${touchedSpot.low}\n"
                                                "C: ${touchedSpot.close}\n"
                                                "$formatted",
                                          );
                                        },
                                      ),
                                    )
                                )
                            ),*/
                          ),
                          Visibility(
                            visible: state.timeFrameData.isNotEmpty,
                            child: SizedBox(
                              height: 62,
                              child: Center(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(
                                      state.timeFrameData.length, (index) {
                                      bool isSelected = state.selectedTimeFrameIndex == index;
                                      return Padding(
                                        padding: EdgeInsets.only(
                                          left: index == 0 ? 15 : 5,
                                          right: index == state.timeFrameData.length - 1 ? 15 : 5,
                                        ),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(30),
                                            onTap: () {
                                              dayBreakoutBloc.add(ChangeTimeFrameEvent(
                                                timeFrameIndex: index,
                                              ));
                                            },
                                            child: AnimatedContainer(
                                                constraints: BoxConstraints(minWidth: 50),
                                                duration: const Duration(milliseconds: 200),
                                                curve: Curves.ease,
                                                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(30),
                                                  color: isSelected
                                                      ? AppColor.primaryColor.withValues(alpha: 0.1)
                                                      : AppColor.bottomSheetBackColor,
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? AppColor.primaryColor
                                                        : AppColor.white.withValues(alpha: 0.1),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                child: SharedWidgets.textRegular(
                                                    text: formatTimeFrame(state.timeFrameData[index].timeFrame ?? ''),
                                                    textSize: 12,
                                                    textColor: isSelected ? AppColor.primaryColor : AppColor.textGray,
                                                    align: TextAlign.center
                                                )
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                    else {
                      return loadingLayout();
                    }
                  },
                ),

                Padding(
                  padding: AppDimensions.appPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SharedWidgets.textRegular(
                              text: 'Script Name',
                              textSize: 16
                          ),
                          Expanded(
                              child: Text(
                                widget.stockData.companyName ?? '',
                                style: SharedWidgets.textStyleRegular(
                                  textSize: 16,
                                ),
                                textAlign: TextAlign.right,
                              )
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SharedWidgets.textRegular(
                              text: 'Current Price',
                              textSize: 16
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SharedWidgets.textSemiBold(
                                  text: AppController.doubleFormat(value: (widget.stockData.currentPrice ?? '').toString()),
                                  textSize: 16
                              ),
                              const SizedBox(width: 5),
                              priceDiffText(
                                  prevClose: widget.stockData.prvClose ?? 0,
                                  todayOpen: widget.stockData.todayOpen ?? 0,
                                  isGapDown: widget.isGapDown
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SharedWidgets.textRegular(
                              text: "Today's Open",
                              textSize: 16
                          ),
                          SharedWidgets.textRegular(
                              text: AppController.doubleFormat(value: (widget.stockData.todayOpen ?? 0).toString()),
                              textSize: 16
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SharedWidgets.textRegular(
                              text: "Previous Close",
                              textSize: 16
                          ),
                          SharedWidgets.textRegular(
                              text: AppController.doubleFormat(value: (widget.stockData.prvClose ?? 0).toString()),
                              textSize: 16
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: BannerAdWidget(
                            isActive: AppController.checkAdIsActive(adLocation: Constant.scannerSymbolDetail),
                            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.scannerSymbolDetail)
                        ),
                      ),

                      const SizedBox(height: 10),
                      description(),
                      const SizedBox(height: 20),

                      technicalAnalysis(),
                      const SizedBox(height: 20),

                      Text(
                        'Disclaimer: We do not give any financial advice or trading tips. It is just market trend prediction & information based on technical analysis/parameters for your education purpose only.',
                        style: SharedWidgets.textStyleRegular(textSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )
    );
  }

  priceDiffText({
    required num prevClose,
    required num todayOpen,
    bool isGapDown = false,
    bool returnOnlyValue = false,
  }) {
    final num diff = todayOpen - prevClose;
    final String priceDiff = AppController.doubleFormat(value: diff.toString());

    String percentage;
    if (prevClose == 0) {
      percentage = '(--%)';
    } else {
      percentage = '(${((diff / prevClose) * 100).toStringAsFixed(2)}%)';
    }

    final String sign = !isGapDown ? '+' : '';
    final String text = '$sign$priceDiff$percentage';

    if (returnOnlyValue) {
      return '$priceDiff$percentage';
    }

    return SharedWidgets.textRegular(
        text: text,
        textColor: isGapDown ? Colors.red : Colors.green,
        textSize: 14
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

  Widget loadingLayout() {
    return Padding(
      padding: AppDimensions.appPadding,
      child: Center(
        child: Column(
          children: [
            Shimmer.fromColors(
              baseColor: AppColor.shimmerBaseColor,
              highlightColor: AppColor.shimmerHighlightColor,
              child: Container(
                height: 200,
                width: Get.width,
                decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(10)
                ),
              ),
            ),
            /*const SizedBox(height: 10),
            SizedBox(
              height: 42,
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (index) {
                      return Shimmer.fromColors(
                        baseColor: AppColor.shimmerBaseColor,
                        highlightColor: AppColor.shimmerHighlightColor,
                        child: Container(
                          height: 42,
                          width: 65,
                          margin: EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: AppColor.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      );
                    },
                    ),
                  ),
                ),
              ),
            ),*/
          ],
        ),
      ),
    );
  }

  Widget description() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SharedWidgets.textSemiBold(
          text: 'Description',
          textSize: 17,
          fontWeight: FontWeight.w900
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            children: [
              descRow(
                  value: 'A Gap Up occurs when a stock opens at a higher price than its previous day’s close, often reflecting strong overnight demand, positive news, or favorable global cues.'
              ),
              descRow(
                  value: 'A Gap Down occurs when a stock opens lower than the previous day’s close, usually indicating selling pressure, negative news, or weak market sentiment.'
              ),
              descRow(
                  value: 'Gap movements highlight sudden shifts in sentiment and help identify volatility at the market open.'
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget technicalAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SharedWidgets.textSemiBold(
          text: 'Technical Analysis',
          textSize: 17,
          fontWeight: FontWeight.w900
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            children: [
              descRow(
                  value: 'Gap Ups with high volume may suggest strong bullish momentum, while weak follow-through can result in a “gap fill.”'
              ),
              descRow(
                  value: 'Gap Downs with heavy selling volume may confirm bearish momentum, though sometimes oversold conditions can trigger reversals.'
              ),
              descRow(
                  value: 'Traders often use support & resistance, candlestick patterns, and indicators like RSI or moving averages to analyze the strength of the gap.'
              ),
              descRow(
                  value: 'Gaps provide insights into market psychology but should not be seen as buy/sell recommendations.'
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget descRow({required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SharedWidgets.textRegular(
            text: AppString.dot,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              value,
              style: SharedWidgets.textStyleRegular(
                  textSize: 14
              ),
            ),
          ),
        ],
      ),
    );
  }

  String formatTimeFrame(String input) {
    String lower = input.toLowerCase();

    if (lower.contains("min")) {
      return input.replaceAll(RegExp(r'Mins?', caseSensitive: false), "M");
    } else if (lower.contains("hour")) {
      return input.replaceAll(RegExp(r'Hours?', caseSensitive: false), "H");
    } else if (lower.contains("day")) {
      return input.replaceAll(RegExp(r'Days?', caseSensitive: false), "D");
    }
    return input; // fallback
  }

  String getShareText({
    required String stockName,
    required num price,
    required String change,
    required bool isHigh,
  }) {

    final lines = [
      "📊 Candlestick Scanner – Stock Alerts\n",
      "🏢 Stock: $stockName",
      "💰 Price: $price",
      "${isHigh ? '▲' : '▼'} Change: $change",
      "${isHigh ? '📈' : '📉'} Trend: ${isHigh ? 'Gap Up Opening' : 'Gap Down Opening'}\n",
      "🔗 Get more insights with Candlestick Scanner:",
      AppController.getStoreLink,
    ];

    final value = AppController.buildShareText(lines);
    printLog(tag: "ShareText", msg: value);
    return value;
  }

  bool isPriceUp({
    required num currentPrice,
    required num targetPrice,
  }) {
    final num diff = targetPrice - currentPrice;
    return !diff.isNegative;
  }

}
