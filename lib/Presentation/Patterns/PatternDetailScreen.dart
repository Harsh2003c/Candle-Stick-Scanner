import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/CandleChartData/CandleChartData.dart';
import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Presentation/Authentication/SignInScreen.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/CreateNotificationBottomSheet.dart';
import 'package:css_flutter/Presentation/CustomWidgets/TrendAnalysisGauge.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
// import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class PatternDetailScreen extends StatefulWidget {

  const PatternDetailScreen({
    super.key,
    required this.stockData,
    required this.patternData,
    required this.scannerData,
  });

  final PatternStockData stockData;
  final Patterns patternData;
  final Scanners? scannerData;

  @override
  State<PatternDetailScreen> createState() => _PatternDetailScreenState();
}

class _PatternDetailScreenState extends State<PatternDetailScreen> {

  Scanners? selectedScanner;
  late PatternStockData stockData;

  late String open, high, low, close;

  @override
  void initState() {
    super.initState();

    stockData = widget.stockData;

    List<String> parts = (stockData.lastCandleOhlc ?? '').split(',');

    open = parts[0];
    high = parts[1];
    low = parts[2];
    close = parts[3];
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: CustomAppBar(
          title: stockData.instrumentName ?? '',
          actionsPadding: EdgeInsets.only(right: 15),
          actionsList: [
            SharedWidgets.circleSvgBtn(
              icon: AppIcons.icNotification2,
              iconHeight: 20,
              iconPadding: EdgeInsets.all(7),
              onTap: () {
                if (SubscriptionManager.isPurchased) {
                  showCreateNotificationBottomSheet(
                    instrumentName: widget.stockData.instrumentName ?? '',
                  );
                  return;
                } else {
                  if (Constant.totalCreatedNotificationsCount < Constant.maxNotificationLimit) {
                    showCreateNotificationBottomSheet(
                      instrumentName: widget.stockData.instrumentName ?? '',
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
            const SizedBox(width: 10),
            SharedWidgets.circleSvgBtn(
              icon: AppIcons.icShare2,
              iconHeight: 18,
              iconPadding: EdgeInsets.all(8),
              onTap: () {
                AppController.share(
                  text: getShareText()
                );
              },
            ),
          ],
        ),
        bottomNavigationBar: bottomAdWidget(),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: AppDimensions.appPadding.copyWith(bottom: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 200,
                width: Get.width,
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColor.black,
                  borderRadius: BorderRadius.circular(10),
                ),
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
                ),
              ),
              const SizedBox(height: 15),

              // TODO : Pattern, Time Frame, Call Time
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SharedWidgets.textRegular(
                        text: 'CandleStick Pattern',
                        textSize: 14,
                      ),
                      SharedWidgets.textRegular(
                        text: widget.patternData.patternName ?? '',
                        textSize: 15,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SharedWidgets.textRegular(
                        text: 'Time Frame',
                        textSize: 14,
                      ),
                      SharedWidgets.textRegular(
                        text: stockData.timeFrame ?? '',
                        textSize: 15,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SharedWidgets.textRegular(
                        text: 'Call Time',
                        textSize: 14,
                      ),
                      SharedWidgets.textRegular(
                        text: (stockData.callTime ?? '').formatDate(DateFormats.patternDateFormate),
                        textSize: 15,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // TODO : O-H-L-C
              SharedWidgets.textSemiBold(
                text: 'Last Candle OHLC:',
                textSize: 18
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      SharedWidgets.textRegular(
                          text: 'OPEN',
                          textSize: 14
                      ),
                      SharedWidgets.textRegular(
                        text: open,
                      ),
                    ],
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    color: AppColor.white.withValues(alpha: 0.1),
                  ),
                  Column(
                    children: [
                      SharedWidgets.textRegular(
                          text: 'HIGH',
                          textSize: 14
                      ),
                      SharedWidgets.textRegular(
                        text: high,
                        textColor: Colors.green,
                      ),
                    ],
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    color: AppColor.white.withValues(alpha: 0.1),
                  ),
                  Column(
                    children: [
                      SharedWidgets.textRegular(
                          text: 'LOW',
                          textSize: 14
                      ),
                      SharedWidgets.textRegular(
                        text: low,
                        textColor: Colors.red,
                      ),
                    ],
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    color: AppColor.white.withValues(alpha: 0.1),
                  ),
                  Column(
                    children: [
                      SharedWidgets.textRegular(
                          text: 'CLOSE',
                          textSize: 14
                      ),
                      SharedWidgets.textRegular(
                        text: close,
                        textColor: AppColor.yellow,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // TODO : Trend Analysis
              Visibility(
                visible: (stockData.callType ?? '').isNotEmpty,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SharedWidgets.textSemiBold(
                        text: 'Trend Analysis',
                        textSize: 18
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Center(
                        child: TrendAnalysisGauge(
                          trend: stockData.callType ?? '',
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),

              // TODO : Candle Description
              Visibility(
                visible: (stockData.candleDescription ?? '').isNotEmpty,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SharedWidgets.textSemiBold(
                        text: 'Candle Description',
                        textSize: 18
                    ),
                    const SizedBox(height: 5),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SharedWidgets.textRegular(
                          text: AppString.dot,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            stockData.candleDescription ?? '',
                            style: SharedWidgets.textStyleRegular(),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),

              BannerAdWidget(
                isActive: AppController.checkAdIsActive(adLocation: Constant.patternCallDetailOhlc),
                bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.patternCallDetailOhlc)
              ),

              // TODO : Technical Analysis
              Visibility(
                visible: (stockData.technicalAnalysis ?? '').isNotEmpty,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    SharedWidgets.textSemiBold(
                        text: 'Technical Analysis',
                        textSize: 18
                    ),
                    const SizedBox(height: 5),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SharedWidgets.textRegular(
                          text: AppString.dot,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            stockData.technicalAnalysis ?? '',
                            style: SharedWidgets.textStyleRegular(),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                )
              ),

              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Disclaimer: We do not give any financial advice or trading tips. It is just market trend prediction & information based on technical analysis/parameters for your education purpose only.',
                  style: SharedWidgets.textStyleRegular(textSize: 12),
                ),
              )
            ],
          ),
        ),
      )
    );
  }

  void showCreateNotificationBottomSheet({String instrumentName = '', String instrumentId = ''}) {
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
          selectedPattern: widget.patternData.patternName,
          selectedExchange: stockData.instrumentExchange,
          selectedTimeFrame: stockData.timeFrame,
          selectedSymbol: SymbolListResponse(
            instrument: instrumentName,
          ),
          isShowCandlePattern: true,
          onNotificationCreated: ({required notificationData}) {},
        );
      },
    );
  }

  Widget bottomAdWidget() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BannerAdWidget(
          isActive: AppController.checkAdIsActive(adLocation: Constant.patternCallDetailBottom),
          bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.patternCallDetailBottom)
        ),
      ],
    );
  }

  String getShareText() {

    final lines = [
      "📊 Candlestick Scanner – Stock Alerts\n",
      "🕒 Time Frame: ${widget.stockData.timeFrame ?? ''}",
      "📅 Call Time: ${(stockData.callTime ?? '').formatDate(DateFormats.istFormat)}",
      "🔍 Pattern Detected: ${widget.patternData.patternName ?? ''}",
      "💹 Last Candle OHLC:",
      "Open: $open",
      "High: $high",
      "Low: $low",
      "Close: $close",
      "📈 Trend Analysis: ${stockData.callType ?? ''}",
      "🔗 Get more insights with Candlestick Scanner:",
      AppController.getStoreLink,
    ];

    final value = AppController.buildShareText(lines);
    printLog(tag: "ShareText", msg: value);
    return value;
  }



 /* Widget oldChart(){
    final times = stockData.lastCandles?.reversedList.map((e) => e.time).toList();
    return CandlestickChart(
        CandlestickChartData(
            gridData: const FlGridData(show: false),
            titlesData: const FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            candlestickPainter: DefaultCandlestickPainter(
              candlestickStyleProvider: (spot, index) {
                return SharedWidgets.candleChartStyle(spot);
              },
            ),
            candlestickSpots: stockData.lastCandles?.reversedList.asMap().entries.map((entry) {
              final index = entry.key;
              final e = entry.value;

              num tempClose = 0;
              if(e.open == e.close){
                printLog(tag: "issue",msg: "${e.close}");
                tempClose = (e.close ?? 0) + 0.000001;
              }else{
                tempClose = e.close ?? 0;
              }
              return CandlestickSpot(
                x: index.toDouble(),
                open: (e.open ?? 0).toDouble(),
                high: (e.high ?? 0).toDouble(),
                low: (e.low ?? 0).toDouble(),
                close: (tempClose ?? 0).toDouble(),
              );
            }).toList(),

            candlestickTouchData: CandlestickTouchData(
              enabled: true,
              touchTooltipData: CandlestickTouchTooltipData(
                fitInsideVertically: true,
                fitInsideHorizontally: true,
                getTooltipItems: (painter, touchedSpot, spotIndex) {
                  final date = times?[spotIndex];
                  final formatted = date != null ? DateFormat("dd MMM yyyy HH:mm").format(DateTime.parse(date)) : "";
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
    );
  }*/

}
