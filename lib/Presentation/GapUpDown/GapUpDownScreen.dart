import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/GapUpDown/GapUpDownResponseModels.dart';
import 'package:css_flutter/Blocs/GapUpDown/gap_up_down_bloc.dart';
import 'package:css_flutter/Presentation/CustomWidgets/AdInjectorListView.dart';
import 'package:css_flutter/Presentation/GapUpDown/GapStockDetailScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:event/event.dart' as value;

class GapUpDownScreen extends StatefulWidget {

  const GapUpDownScreen({
    super.key,
    required this.scannerData
  });

  final Scanners scannerData;

  @override
  State<GapUpDownScreen> createState() => _GapUpDownScreenState();
}

class _GapUpDownScreenState extends State<GapUpDownScreen> with TickerProviderStateMixin {

  final gapUpDownBloc = getIt.get<GapUpDownBloc>();

  late TabController tabController;
  TextEditingController searchController = TextEditingController();
  ScrollController scrollController1 = ScrollController();
  ScrollController scrollController2 = ScrollController();

  ValueNotifier<ExchangeListResponse> vnSelectedExchange = ValueNotifier(ExchangeListResponse());
  ValueNotifier<bool> isApiLoading = ValueNotifier(true);

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 2, vsync: this)..addListener(() {
      searchController.clear();
      if (!tabController.indexIsChanging) {
        gapUpDownBloc.add(SearchGapEvent(
          filter: '',
          tabIndex: tabController.index == 0 ? 1 : 0,
        ));
      }
    });

    tabController.addListener(() {
      FocusManager.instance.primaryFocus!.unfocus();
      Constant.manageAppBarVisibilityEvent.broadcast(value.Value(tabController.index));
    });

    vnSelectedExchange.value = Constant.exchangeList.firstWhere(
      (element) => (element.exchange ?? '').toLowerCase() == 'nse',
      orElse: () => Constant.exchangeList.first,
    );

    gapUpDownBloc.add(FetchGapUpDownListEvent(
      exchangeCode: vnSelectedExchange.value.exchangeCode ?? ''
    ));
  }

  @override
  void dispose() {
    AppController.resetInterstitialClickCount();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: SafeArea(
        top: false,
        bottom: true,
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'Gap Up/Gap Down',
            scrollController1: scrollController1,
            scrollController2: scrollController2,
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
            ],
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
                                    AppIcons.icHigh,
                                    height: 21,
                                  ),
                                  SizedBox(width: 15),
                                  Text(
                                    'Gap Up',
                                    style: SharedWidgets.textStyleMedium(textSize: 16)
                                  ),
                                ],
                              )
                            ),
                            Tab(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    AppIcons.icLow,
                                    height: 21,
                                  ),
                                  SizedBox(width: 15),
                                  Text(
                                   'Gap Down',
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

                // TODO : Search and Exchange Filter
                Padding(
                  padding: AppDimensions.appPadding.copyWith(bottom: 15),
                  child: Row(
                    children: [
                      Flexible(
                        child: ValueListenableBuilder(
                          valueListenable: isApiLoading,
                          builder: (context, value, child) {
                            return SizedBox(
                              child: CustomEditBox(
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
                                  gapUpDownBloc.add(SearchGapEvent(
                                      filter: value ?? '',
                                      tabIndex: tabController.index
                                  ));
                                },
                              ),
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
                            selectedExchange: vnSelectedExchange.value,
                            onSelectExchange: ({selectedExchange}) {
                              FocusManager.instance.primaryFocus!.unfocus();
                              if (vnSelectedExchange.value.exchangeCode == selectedExchange?.exchangeCode) {
                                return;
                              }
                              searchController.clear();
                              vnSelectedExchange.value = selectedExchange!;
                              gapUpDownBloc.add(FetchGapUpDownListEvent(
                                  exchangeCode: vnSelectedExchange.value.exchangeCode ?? ''
                              ));
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),

                BlocBuilder(
                  bloc: gapUpDownBloc,
                  builder: (context, state) {
                    if (state is FetchGapUpDownListLoadingState) {
                      toggleLoading(isLoading: true);
                      return loadingLayout();
                    }
                    else if (state is FetchGapUpDownListCompleteState) {
                      toggleLoading(isLoading: false);
                      return Flexible(
                        child: TabBarView(
                          controller: tabController,
                          children: [
                            gapUpList(
                              dataList: state.displayGapUpList
                            ),
                            gapDownList(
                              dataList: state.displayGapDownList,
                            ),
                          ]
                        )
                      );
                    }
                    else {
                      toggleLoading(isLoading: false);
                      return Expanded(child: noDataLayout());
                    }
                  },
                )
              ],
            )
          ),
        )
      ),
    );
  }

  void toggleLoading({required bool isLoading}) {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      isApiLoading.value = isLoading;
    });
  }

  Widget gapUpList({
    required List<GapData> dataList,
  }) {
    return Visibility(
      visible: dataList.isNotEmpty,
      replacement: noDataLayout(),
      child: AdInjectorListView<GapData>(
        controller: scrollController1,
        physics: const BouncingScrollPhysics(),
        adInterval: 8,
        padding: AppDimensions.appPadding.copyWith(top: 0, left: 0, right: 0),
        dataList: dataList,
        adBuilder: () {
          return BannerAdWidget(
            isActive: AppController.checkAdIsActive(adLocation: Constant.gapUpDown),
            bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.gapUpDown)
          );
        },
        separator: SharedWidgets.horizontalDivider(height: 0.5),
        itemBuilder: (context, data, index) {
          return InkWell(
            onTap: () {
              AppController.incrementAndShowInterstitialIfNeeded(
                isActive: AppController.checkAdIsActive(adLocation: Constant.scannerSymbolDetailsInterstitialAd),
                onProceed: () {
                  Get.to(() => GapStockDetailScreen(stockData: data, isGapDown: false));
                },
              );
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
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          SharedWidgets.textSemiBold(
                            text: '${data.instrumentName ?? ''} ${AppString.dot}',
                            textSize: 16
                          ),
                          const SizedBox(width: 5),
                          SharedWidgets.textRegular(
                            text: AppController.getExchangeName(exchange: data.instrumentExchange ?? ''),
                            textSize: 13,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      SharedWidgets.textRegular(
                        text: data.companyName ?? '',
                        textSize: 12,
                      ),
                      const SizedBox(height: 3),
                      SharedWidgets.textRegular(
                        text: 'Open ${AppController.doubleFormat(value: (data.todayOpen ?? 0).toString())}',
                        textSize: 12
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SharedWidgets.textRegular(
                          text: AppController.doubleFormat(value: (data.currentPrice ?? 0).toString()),
                          textSize: 16
                      ),
                      const SizedBox(height: 2),
                      priceDiffText(
                        prevClose: data.prvClose ?? 0,
                        todayOpen: data.todayOpen ?? 0,
                        isGapDown: false
                      ),
                      const SizedBox(height: 3),
                      SharedWidgets.textRegular(
                        text: 'Prev. Close ${AppController.doubleFormat(value: (data.prvClose ?? 0).toString())}',
                        textSize: 12
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      )
    );
  }

  Widget gapDownList({
    required List<GapData> dataList,
  }) {
    return Visibility(
        visible: dataList.isNotEmpty,
        replacement: noDataLayout(),
        child: AdInjectorListView<GapData>(
          controller: scrollController2,
          physics: const BouncingScrollPhysics(),
          adInterval: 8,
          padding: AppDimensions.appPadding.copyWith(top: 0, left: 0, right: 0),
          dataList: dataList,
          adBuilder: () {
            return BannerAdWidget(
              isActive: AppController.checkAdIsActive(adLocation: Constant.gapUpDown),
              bannerAdSize: AppController.getBannerAdSize(adLocation: Constant.topMovers)
            );
          },
          separator: SharedWidgets.horizontalDivider(height: 0.5),
          itemBuilder: (context, data, index) {
            return InkWell(
              onTap: () {
                AppController.incrementAndShowInterstitialIfNeeded(
                  isActive: AppController.checkAdIsActive(adLocation: Constant.scannerSymbolDetailsInterstitialAd),
                  onProceed: () {
                    Get.to(() => GapStockDetailScreen(stockData: data, isGapDown: true));
                  },
                );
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
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            SharedWidgets.textSemiBold(
                              text: '${data.instrumentName ?? ''} ${AppString.dot}',
                              textSize: 16
                            ),
                            const SizedBox(width: 5),
                            SharedWidgets.textRegular(
                              text: AppController.getExchangeName(exchange: data.instrumentExchange ?? ''),
                              textSize: 13,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        SharedWidgets.textRegular(
                          text: data.companyName ?? '',
                          textSize: 12,
                        ),
                        const SizedBox(height: 3),
                        SharedWidgets.textRegular(
                          text: 'Open ${AppController.doubleFormat(value: (data.todayOpen ?? 0).toString())}',
                          textSize: 12
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SharedWidgets.textRegular(
                          text: AppController.doubleFormat(value: (data.currentPrice ?? 0).toString()),
                          textSize: 16
                        ),
                        const SizedBox(height: 2),
                        priceDiffText(
                          prevClose: data.prvClose ?? 0,
                          todayOpen: data.todayOpen ?? 0,
                          isGapDown: true
                        ),
                        const SizedBox(height: 3),
                        SharedWidgets.textRegular(
                          text: 'Prev. Close ${AppController.doubleFormat(value: (data.prvClose ?? 0).toString())}',
                          textSize: 12
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        )


      /*ListView.separated(
        padding: AppDimensions.appPadding.copyWith(top: 0),
        physics: const BouncingScrollPhysics(),
        itemCount: dataList.length,
        separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(height: 0.5),
        itemBuilder: (context, index) {
          final data = dataList[index];
          return InkWell(
            onTap: () {
              Get.to(() => GapStockDetailScreen(stockData: data, isGapDown: isGapDown));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          SharedWidgets.textSemiBold(
                            text: '${data.instrumentName ?? ''} ${AppString.dot}',
                            textSize: 16
                          ),
                          const SizedBox(width: 5),
                          SharedWidgets.textRegular(
                            text: data.instrumentExchange ?? '',
                            textSize: 13,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      SharedWidgets.textRegular(
                        text: data.companyName ?? '',
                        textSize: 12,
                      ),
                      const SizedBox(height: 3),
                      SharedWidgets.textRegular(
                        text: 'Open ${AppController.doubleFormat(value: (data.todayOpen ?? 0).toString())}',
                        textSize: 12
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SharedWidgets.textRegular(
                        text: AppController.doubleFormat(value: (data.currentPrice ?? 0).toString()),
                        textSize: 16
                      ),
                      const SizedBox(height: 2),
                      priceDiffText(
                        prevClose: data.prvClose ?? 0,
                        todayOpen: data.todayOpen ?? 0,
                        isGapDown: isGapDown
                      ),
                      const SizedBox(height: 3),
                      SharedWidgets.textRegular(
                        text: 'Prev. Close ${AppController.doubleFormat(value: (data.prvClose ?? 0).toString())}',
                        textSize: 12
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),*/
    );
  }

  Widget loadingLayout() {
    return Flexible(
      child: TabBarView(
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
      padding: AppDimensions.appPadding.copyWith(top: 0),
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
                      height: 13,
                      width: 130,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 13,
                      width: 160,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 13,
                      width: 100,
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
                    const SizedBox(height: 8),
                    Container(
                      height: 10,
                      width: 85,
                      decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10)
                      ),
                    ),
                    const SizedBox(height: 8),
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
    return Center(
      child: SharedWidgets.textMedium(
          text: 'No Data Found',
          textSize: 18
      ),
    );
  }

  Widget priceDiffText({
    required num prevClose,
    required num todayOpen,
    bool isGapDown = false,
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

    return SharedWidgets.textRegular(
        text: text,
        textColor: isGapDown ? Colors.red : Colors.green,
        textSize: 14
    );
  }

}
