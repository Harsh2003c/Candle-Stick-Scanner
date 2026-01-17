import 'package:css_flutter/Blocs/PriceAlerts/price_alerts_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectSymbolScreen extends StatefulWidget {

  const SelectSymbolScreen({
    super.key,
    required this.onSelectSymbol,
    required this.selectedExchange,
    this.selectedSymbol,
  });

  final Function({SymbolListResponse? selectedSymbol}) onSelectSymbol;
  final SymbolListResponse? selectedSymbol;
  final ExchangeListResponse selectedExchange;

  @override
  State<SelectSymbolScreen> createState() => _SelectSymbolScreenState();
}

class _SelectSymbolScreenState extends State<SelectSymbolScreen> {

  final priceAlertBloc = getIt.get<PriceAlertsBloc>();

  TextEditingController searchController = TextEditingController();

  int selectedIndex = -1;

  late SymbolListResponse selectedSymbol;
  
  @override
  void initState() {
    super.initState();
    priceAlertBloc.add(FetchSymbolListEvent(exchangeId: widget.selectedExchange.exchangeCode ?? ''));

    if (widget.selectedSymbol != null) {
      selectedSymbol = widget.selectedSymbol!;
    }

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
            title: 'Select Symbols',
          ),
          bottomNavigationBar: bottomSaveBtn(),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: AppDimensions.appPadding,
                child: CustomEditBox(
                  textEditingController: searchController,
                  hintText: 'Search',
                  hintTextSize: 16,
                  bgColor: AppColor.gray.withValues(alpha: 0.1),
                  borderColor: Colors.transparent,
                  isShowPrefixIcon: true,
                  prefixSvgIcon: AppIcons.icSearch,
                  onTextChange: ({value}) {
                    printLog(tag: 'onTextChange', msg: '');
                    priceAlertBloc.add(SearchSymbolEvent(filter: value ?? ''));
                  },
                ),
              ),
              BlocBuilder(
                bloc: priceAlertBloc,
                builder: (context, state) {
                  printLog(tag: 'state.runtimeType', msg: state.runtimeType.toString());
                  if (state is FetchSymbolsLoadingState) {
                    return loadingLayout();
                  }
                  else if (state is FetchSymbolsCompleteState) {
                    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                      if (!state.isChangeSelectedSymbol) {
                        if (widget.selectedSymbol != null) {
                          priceAlertBloc.add(SelectSymbolEvent(symbolId: widget.selectedSymbol?.id ?? ''));
                        }
                      }
                    });
                    return symbolListLayout(
                      state: state,
                      symbolList: state.filteredSymbolList
                    );
                  }
                  else {
                    return Expanded(
                      child: Center(
                        child: SharedWidgets.textMedium(
                          text: 'No Symbols Found.',
                          textSize: 18
                        ),
                      ),
                    );
                  }
                },
              )
            ],
          ),
        )
      ),
    );
  }

  Widget symbolListLayout({
    required FetchSymbolsCompleteState state,
    required List<SymbolListResponse> symbolList
  }) {
    return Flexible(
        child: Visibility(
          visible: symbolList.isNotEmpty,
          replacement: Center(
            child: SharedWidgets.textMedium(
                text: 'No Symbols Found.',
                textSize: 18
            ),
          ),
          child: ListView.builder(
            padding: EdgeInsets.symmetric(vertical: 15),
            physics: const BouncingScrollPhysics(),
            itemCount: symbolList.length,
            // separatorBuilder: (context, index) => const SizedBox(height: 15),
            itemBuilder: (context, index) {
              SymbolListResponse symbolData = symbolList[index];
              return InkWell(
                onTap: () {
                  selectedSymbol = symbolList[index];
                  FocusScope.of(context).unfocus();
                  priceAlertBloc.add(SelectSymbolEvent(symbolId: symbolData.id ?? ''));
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
                  child: Row(
                    children: [
                      Transform.scale(
                        scale: 1.4,
                        child: Radio(
                          value: symbolData.id,
                          groupValue: state.selectedSymbolId,
                          activeColor: AppColor.primaryColor,
                          visualDensity: VisualDensity(vertical: -4, horizontal: -4),
                          onChanged: (value) {
                            selectedSymbol = symbolList[index];
                            FocusScope.of(context).unfocus();
                            priceAlertBloc.add(SelectSymbolEvent(symbolId: symbolData.id ?? ''));
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      SharedWidgets.textRegular(
                          text: symbolData.instrument ?? '',
                          textSize: 16
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        )
    );
  }

  Widget bottomSaveBtn() {
    return Padding(
      padding: AppDimensions.appPadding.copyWith(bottom: 20),
      child: SharedWidgets.commonButton(
        title: 'Save',
        onClick: () {
          widget.onSelectSymbol(selectedSymbol: selectedSymbol);
          Get.back();
        },
      ),
    );
  }

  Widget loadingLayout() {
    return Flexible(
      child: ListView.builder(
        itemCount: 20,
        padding: EdgeInsets.symmetric(vertical: 15),
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
            child: Shimmer.fromColors(
              baseColor: AppColor.shimmerBaseColor,
              highlightColor: AppColor.shimmerHighlightColor,
              child: Row(
                children: [
                  Container(
                    height: 28,
                    width: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColor.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 15,
                    width: 100,
                    decoration: BoxDecoration(
                        color: AppColor.white,
                        borderRadius: BorderRadius.circular(10)
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

}
