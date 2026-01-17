import 'package:auto_size_text/auto_size_text.dart';
import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/CandleChartData/CandleChartData.dart';
import 'package:css_flutter/Api/ResponseModels/DayBreakOut/DayBreakOutResponseModels.dart';
import 'package:css_flutter/Blocs/DayBreakOutAnd52Wk/day_break_out_bloc.dart';
import 'package:css_flutter/Presentation/Authentication/SignInScreen.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/CreateNotificationBottomSheet.dart';
import 'package:css_flutter/Presentation/CustomWidgets/PriceRangeIndicator.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
// import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class BreakOutStockDetailScreen extends StatefulWidget {

  const BreakOutStockDetailScreen({
    super.key,
    required this.stockData,
    required this.selectedExchange,
    required this.selectedScanner,
    required this.maxHighPercentage,
    required this.maxLowPercentage,
    this.isHigh = true,
    this.isDayBreakOut = false,
  });

  final ExchangeListResponse selectedExchange;
  final Scanners selectedScanner;
  final BreakOutData stockData;
  final bool isHigh;
  final bool isDayBreakOut;
  final num maxHighPercentage;
  final num maxLowPercentage;

  @override
  State<BreakOutStockDetailScreen> createState() => _BreakOutStockDetailScreenState();
}

class _BreakOutStockDetailScreenState extends State<BreakOutStockDetailScreen> {

  final dayBreakoutBloc = getIt.get<DayBreakOutBloc>();

  double minValue = 0;
  double maxValue = 0;
  double currentValue = 0;

  @override
  void initState() {
    super.initState();

    dayBreakoutBloc.add(FetchCandleDataEvent(
      exchangeCode: widget.selectedExchange.exchange ?? '',
      symbol: widget.stockData.instrumentName ?? '',
    ));

    if (widget.isHigh) {
      minValue = 0;
      maxValue = widget.maxHighPercentage.toDouble();
      currentValue = (widget.stockData.highPercentage ?? 0).toDouble();
    } else {
      minValue = widget.maxLowPercentage.toDouble();
      maxValue = 0;
      currentValue = (widget.stockData.lowPercentage ?? 0).toDouble();
    }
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
            Visibility(
              visible: !widget.isDayBreakOut,
              child: SharedWidgets.circleSvgBtn(
                icon: AppIcons.icNotification2,
                iconHeight: 20,
                iconPadding: EdgeInsets.all(7),
                onTap: () {
                  if (SubscriptionManager.isPurchased) {
                    showCreateNotificationBottomSheet(
                      instrumentName: widget.stockData.instrumentName ?? '',
                      instrumentId: widget.stockData.instrumentId ?? '',
                    );
                    return;
                  } else {
                    if (Constant.totalCreatedNotificationsCount < Constant.maxNotificationLimit) {
                      showCreateNotificationBottomSheet(
                        instrumentName: widget.stockData.instrumentName ?? '',
                        instrumentId: widget.stockData.instrumentId ?? '',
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
            ),
            const SizedBox(width: 10),
            SharedWidgets.circleSvgBtn(
              icon: AppIcons.icShare2,
              iconHeight: 18,
              iconPadding: EdgeInsets.all(8),
              onTap: () {
                AppController.share(
                  text: getShareText(
                    stockName: widget.stockData.companyName ?? '',
                    price: widget.stockData.currentPrice ?? 0,
                    isDayBreakout: widget.isDayBreakOut,
                    change: priceDiffText(
                      targetPrice: widget.stockData.currentPrice ?? 0,
                      currentPrice: widget.stockData.prvDayClose ?? 0,
                      returnOnlyValue: true,
                    ),
                    isHigh: isPriceUp(
                      targetPrice: widget.stockData.currentPrice ?? 0,
                      currentPrice: widget.stockData.prvDayClose ?? 0,
                    )
                  ),
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          // padding: AppDimensions.appPadding,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SharedWidgets.textRegular(
                            text: 'Script Name',
                            textSize: 16
                        ),
                        SharedWidgets.textRegular(
                            text: widget.stockData.companyName ?? '',
                            textSize: 16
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
                                targetPrice: widget.stockData.currentPrice ?? 0,
                                currentPrice: widget.stockData.prvDayClose ?? 0,
                                showColor: true
                            )
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SharedWidgets.textRegular(
                            text: 'Near to ${widget.isHigh ? 'high' : 'low'}',
                            textSize: 16
                        ),
                        priceDiffText(
                            currentPrice: widget.stockData.currentPrice ?? 0,
                            targetPrice: widget.isHigh ? (widget.stockData.high ?? 0) : (widget.stockData.low ?? 0),
                            textAlign: TextAlign.end
                        )
                      ],
                    ),
                    SharedWidgets.horizontalDivider(verPadding: 15),
                    PriceRangeIndicator(
                      leftTitle: '',
                      rightTitle: '',
                      minValue: minValue,
                      maxValue: maxValue,
                      currentValue: currentValue,
                      leftValue: (widget.stockData.low ?? 0).toDouble(),
                      rightValue: (widget.stockData.high ?? 0).toDouble(),
                      isLow: !widget.isHigh,
                    ),
                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: BannerAdWidget(
                          isActive: AppController.checkAdIsActive(adLocation: Constant.scannerSymbolDetail),
                          bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.scannerSymbolDetail)
                      ),
                    ),

                    // TODO : 52 Week H/L Description
                    const SizedBox(height: 10),
                    Visibility(
                      visible: widget.isDayBreakOut,
                      replacement: fiftyTwoWeekHLDesc(),
                      child: dayBreakoutHLDesc()
                    ),
                    const SizedBox(height: 20),

                    // TODO : Technical Analysis
                    Visibility(
                        visible: widget.isDayBreakOut,
                        replacement: fiftyTwoWeekTechAnalysisDesc(),
                        child: dayBreakoutTechAnalysisDesc()
                    ),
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

  bool isPriceUp({
    required num currentPrice,
    required num targetPrice,
  }) {
    final num diff = targetPrice - currentPrice;
    return !diff.isNegative;
  }

  priceDiffText({
    required num currentPrice,
    required num targetPrice,
    TextAlign textAlign = TextAlign.start,
    bool showColor = false,
    bool returnOnlyValue = false,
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

    if (returnOnlyValue) {
      return '$priceDiff$percentage';
    }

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

  Widget fiftyTwoWeekHLDesc() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SharedWidgets.textSemiBold(
          text: '52 Week H/L Description',
          textSize: 17,
          fontWeight: FontWeight.w900
        ),
        const SizedBox(height: 4),
        Text(
          'The 52-Week High/Low represents the highest and lowest price at which the stock has traded over the past year.',
          style: SharedWidgets.textStyleMedium(
              textSize: 14
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            children: [
              descRow(
                  value: 'If the stock is trading near its 52-Week High, it indicates strong upward momentum in the past year.'
              ),
              descRow(
                  value: 'If the stock is closer to its 52-Week Low, it reflects periods of weakness or selling pressure.'
              ),
              descRow(
                  value: 'Investors often use this range to understand volatility and how the current price compares to historical extremes.'
              ),
            ],
          ),
        ),
        Text(
          '(Note: This is general market information and should not be considered as investment advice.)',
          style: SharedWidgets.textStyleRegular(
              textSize: 14
          ),
        ),
      ],
    );
  }

  Widget dayBreakoutHLDesc() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SharedWidgets.textSemiBold(
          text: 'Day Breakout H/L Description',
          textSize: 17,
          fontWeight: FontWeight.w900
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            children: [
              descRow(
                  value: 'A Day High Breakout happens when the stock price crosses above its intraday highest level. It often indicates strong momentum and higher trading interest during the day.'
              ),
              descRow(
                  value: 'A Day Low Breakout occurs when the stock falls below its intraday lowest level. This generally reflects increased selling pressure and weakness in the short term.'
              ),
              descRow(
                  value: 'Traders usually observe breakouts to understand short-term sentiment, but breakouts can also lead to false signals in volatile markets.'
              ),
            ],
          ),
        ),
        Text(
          '(This is market information only, not an investment recommendation.)',
          style: SharedWidgets.textStyleRegular(
              textSize: 14
          ),
        ),
      ],
    );
  }

  Widget fiftyTwoWeekTechAnalysisDesc() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SharedWidgets.textSemiBold(
          text: 'Technical Analysis',
          textSize: 17,
          fontWeight: FontWeight.w900
        ),
        const SizedBox(height: 4),
        Text(
          'Technical analysis studies price trends, candlestick patterns, and trading volumes to understand market sentiment.',
          style: SharedWidgets.textStyleMedium(
              textSize: 14
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            children: [
              descRow(
                  value: 'Uptrend: Higher highs and higher lows indicate positive momentum.'
              ),
              descRow(
                  value: 'Downtrend: Lower highs and lower lows suggest weakness.'
              ),
              descRow(
                  value: 'Sideways: Price moving within a range shows consolidation.'
              ),
              descRow(
                  value: 'Indicators (like RSI, MACD, Moving Averages) can provide additional signals about overbought/oversold levels or trend strength.'
              ),
            ],
          ),
        ),
        Text(
          '(This is for educational purposes only and not a recommendation to buy, sell, or hold.)',
          style: SharedWidgets.textStyleRegular(
              textSize: 14
          ),
        ),
      ],
    );
  }

  Widget dayBreakoutTechAnalysisDesc() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SharedWidgets.textSemiBold(
          text: 'Technical Analysis',
          textSize: 17,
          fontWeight: FontWeight.w900
        ),
        const SizedBox(height: 4),
        Text(
          'Technical analysis is about studying price movement, patterns, and volume to gauge market behavior.',
          style: SharedWidgets.textStyleMedium(
              textSize: 14
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Column(
            children: [
              descRow(
                  value: 'Breakout Confirmation: Sustained move beyond Day High/Low with good volume is often seen as stronger.'
              ),
              descRow(
                  value: 'False Breakouts: Sometimes prices cross a level briefly but return back — showing indecision.'
              ),
              descRow(
                  value: 'Support & Resistance: Day Low may act as support, and Day High may act as resistance.'
              ),
              descRow(
                  value: 'Indicators like Moving Averages, RSI, or MACD are often combined with breakout levels for better context.'
              ),
            ],
          ),
        ),
        Text(
          '(For educational use only — not financial advice.)',
          style: SharedWidgets.textStyleRegular(
              textSize: 14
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
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return CreateNotificationBottomSheet(
          selectedScanner: widget.selectedScanner,
          isBreakOut: true,
          isHigh: widget.isHigh,
          selectedExchange: widget.selectedExchange.exchange,
          selectedSymbol: SymbolListResponse(
            instrument: instrumentName,
            id: instrumentId,
          ),
          isShowCandlePattern: false,
          onNotificationCreated: ({required notificationData}) {
            // notificationBloc.add(AddNotificationInListEvent(notificationData: notificationData));
          },
        );
      },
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
    bool isDayBreakout = false,
  }) {

    final lines = [
      "📊 Candlestick Scanner – Stock Alerts\n",
      "🏢 Stock: $stockName",
      "💰 Price: $price",
      "${isHigh ? '▲' : '▼'} Change: $change",
      "${isHigh ? '📈' : '📉'} Trend: Near ${isDayBreakout ? 'Day Breakout' : '52 - Week'} ${isHigh ? 'High' : 'Low'}\n",
      "🔗 Get more insights with Candlestick Scanner:",
      AppController.getStoreLink,
    ];

    final value = AppController.buildShareText(lines);
    printLog(tag: "ShareText", msg: value);
    return value;
  }

}
