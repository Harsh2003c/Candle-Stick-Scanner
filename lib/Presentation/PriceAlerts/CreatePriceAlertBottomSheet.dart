import 'package:css_flutter/Blocs/PriceAlerts/price_alerts_bloc.dart';
import 'package:css_flutter/Presentation/SelectSymbol/SelectSymbolScreen.dart';
import 'package:css_flutter/Utils/DecimalTextInputFormatter.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreatePriceAlertBottomSheet extends StatefulWidget {

  const CreatePriceAlertBottomSheet({
    super.key,
    required this.onAlertCreated,
    required this.onAlertDeleted,
    this.priceAlertData,
  });

  final Function({AlertListResponse? priceAlertData}) onAlertCreated;
  final Function({AlertListResponse? priceAlertData}) onAlertDeleted;
  final AlertListResponse? priceAlertData;

  @override
  State<CreatePriceAlertBottomSheet> createState() => _CreatePriceAlertBottomSheetState();
}

class _CreatePriceAlertBottomSheetState extends State<CreatePriceAlertBottomSheet> {

  final priceAlertBloc = getIt.get<PriceAlertsBloc>();

  late ExchangeListResponse selectedExchange;
  SymbolListResponse? selectedSymbol;

  TextEditingController symbolController = TextEditingController();
  TextEditingController alertPriceController = TextEditingController();

  ValueNotifier<bool> vnSymbolChange = ValueNotifier(false);

  bool isApiLoading = false;

  @override
  void initState() {
    super.initState();
    Constant.symbolList.clear();
    selectedExchange = Constant.exchangeList.firstWhere((element) {
        return element.exchange.toString().toLowerCase() == widget.priceAlertData?.exchange.toString().toLowerCase();
      },
      orElse: () => Constant.exchangeList.firstWhere(
            (e) => e.exchange.toString().toLowerCase() == 'nse',
        orElse: () => Constant.exchangeList.first,
      ),
    );

    if (widget.priceAlertData != null) {
      symbolController.text = widget.priceAlertData?.symbol ?? '';
      alertPriceController.text = AppController.doubleFormat(value: (widget.priceAlertData?.triggerPrice ?? 0).toString());
    }
    
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: PopScope(
        canPop: !isApiLoading,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && !isApiLoading) {
            Get.back();
          }
        },
        child: SafeArea(
          bottom: true,
          child: Container(
            padding: AppDimensions.appPadding.copyWith(bottom: MediaQuery.of(context).viewInsets.bottom),
            constraints: BoxConstraints(maxHeight: Get.height * 0.95),
            decoration: BoxDecoration(
              color: AppColor.bottomSheetBackColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SharedWidgets.textSemiBold(
                      text: 'Set Alert',
                      textSize: 20,
                    ),
                    const Spacer(),
                    SharedWidgets.circleSvgBtn(
                      icon: AppIcons.icClose,
                      iconHeight: 12,
                      iconPadding: EdgeInsets.all(10),
                      onTap: () {
                        if (!isApiLoading) {
                          Get.back();
                        }
                      },
                    ),
                  ],
                ),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        SharedWidgets.textMedium(
                            text: 'Segment',
                            textSize: 18,
                            textColor: AppColor.textGray
                        ),
                        const SizedBox(height: 5),
                        SharedWidgets.genericDropDown<ExchangeListResponse>(
                          isEnabled: isAllowedToUpdate,
                          width: Get.width,
                          disableSearch: true,
                          selectedLabelWidth: Get.width,
                          selectedItemTextStyle: SharedWidgets.textStyleMedium(textSize: 16),
                          backGroundColor: isAllowedToUpdate ? AppColor.bottomSheetBackColor : AppColor.white.withValues(alpha: 0.06),
                          itemList: Constant.exchangeList,
                          selectedItem: selectedExchange,
                          getLabel: (item) => item.displayName.toString(),
                          onSelectItem: ({selected}) {
                            selectedExchange = selected!;
                            selectedSymbol = null;
                            Constant.symbolList.clear();
                            symbolController.clear();
                          },
                        ),
                        const SizedBox(height: 20),
                        SharedWidgets.textMedium(
                            text: 'Symbol',
                            textSize: 18,
                            textColor: AppColor.textGray
                        ),
                        const SizedBox(height: 5),
                        CustomEditBox(
                          readOnly: true,
                          textEditingController: symbolController,
                          bgColor: isAllowedToUpdate ? AppColor.bottomSheetBackColor : AppColor.white.withValues(alpha: 0.06),
                          hintText: 'Select Symbol',
                          hintTextSize: 16,
                          onTap: () {
                            if (isAllowedToUpdate) {
                              Get.to(() => SelectSymbolScreen(
                                selectedExchange: selectedExchange,
                                selectedSymbol: selectedSymbol,
                                onSelectSymbol: ({selectedSymbol}) {
                                  this.selectedSymbol = selectedSymbol;
                                  symbolController.text = this.selectedSymbol?.tradingSymbol ?? '';
                                  vnSymbolChange.value = !vnSymbolChange.value;
                                  alertPriceController.clear();
                                },
                              ));
                            }
                          },
                        ),
                        const SizedBox(height: 20),
                        SharedWidgets.textMedium(
                            text: 'Alert Price',
                            textSize: 18,
                            textColor: AppColor.textGray
                        ),
                        const SizedBox(height: 5),
                        ValueListenableBuilder(
                          valueListenable: vnSymbolChange,
                          builder: (context, value, child) {
                            return CustomEditBox(
                              textEditingController: alertPriceController,
                              bgColor: AppColor.bottomSheetBackColor,
                              hintText: 'Alert Price',
                              hintTextSize: 16,
                              textInputType: TextInputType.numberWithOptions(decimal: true),
                              inputFormatter: [
                                FilteringTextInputFormatter.allow(RegExp(r'^[0-9]+\.?[0-9]*')),
                                DecimalTextInputFormatter(decimalRange: selectedSymbol?.decimalDigits),
                              ],
                            );
                          },
                        ),

                        Visibility(
                          visible: widget.priceAlertData != null,
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SharedWidgets.textMedium(
                                      text: 'Last Created',
                                      textSize: 15,
                                      textColor: AppColor.textGray
                                  ),
                                  SharedWidgets.textMedium(
                                    text: (widget.priceAlertData?.entryDateTime ?? '').formatDate(DateFormats.istFormat),
                                    textSize: 17,
                                  ),
                                ],
                              ),
                            )
                        ),

                        const SizedBox(height: 25),

                        BlocConsumer(
                          bloc: priceAlertBloc,
                          listener: (context, state) {
                            if (state is CreatePriceAlertLoadingState || state is DeletePriceAlertLoadingState) {
                              isApiLoading = true;
                            }
                            else if (state is CreatePriceAlertErrorState || state is DeletePriceAlertErrorState) {
                              isApiLoading = false;
                            }
                            else if (state is CreatePriceAlertCompleteState) {
                              isApiLoading = false;
                              Get.back();
                              widget.onAlertCreated(priceAlertData: state.alertData);
                            }
                            else if (state is DeletePriceAlertCompleteState) {
                              isApiLoading = false;
                              Get.back();
                              widget.onAlertDeleted(priceAlertData: state.alertData);
                            }
                          },
                          builder: (context, state) {
                            return Visibility(
                              visible: widget.priceAlertData == null,
                              replacement: Row(
                                children: [
                                  Expanded(
                                      child: SharedWidgets.commonButton(
                                        title: 'Delete',
                                        titleColor: AppColor.red,
                                        buttonColor: Colors.transparent,
                                        isLoadingButton: state is DeletePriceAlertLoadingState,
                                        onClick: () {
                                          priceAlertBloc.add(DeletePriceAlertEvent(alertData: widget.priceAlertData!));
                                        },
                                      )
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                      child: SharedWidgets.commonButton(
                                        title: 'Save',
                                        isLoadingButton: state is CreatePriceAlertLoadingState,
                                        onClick: () {
                                          if (isPriceUnchanged) {
                                            Get.back();
                                            return;
                                          }
                                          if (alertPriceController.text.trim().isEmpty) {
                                            SharedWidgets.showSnackBar(messageText: 'Enter valid alert price.');
                                            return;
                                          }
                                          CreatePriceAlertReq reqData = CreatePriceAlertReq(
                                            id: widget.priceAlertData?.id ?? '',
                                            userId: Constant.getUserId,
                                            alertPrice: double.parse(alertPriceController.text.trim()),
                                            instrumentId: '',
                                          );
                                          priceAlertBloc.add(CreatePriceAlertEvent(reqData: reqData));
                                        },
                                      )
                                  )
                                ],
                              ),
                              child: SharedWidgets.commonButton(
                                title: 'Create Alert',
                                isLoadingButton: state is CreatePriceAlertLoadingState,
                                onClick: () {
                                  if (selectedSymbol == null) {
                                    SharedWidgets.showSnackBar(messageText: 'Please select Symbol.');
                                    return;
                                  }
                                  if (alertPriceController.text.trim().isEmpty) {
                                    SharedWidgets.showSnackBar(messageText: 'Enter valid alert price.');
                                    return;
                                  }
                                  CreatePriceAlertReq reqData = CreatePriceAlertReq(
                                    userId: Constant.getUserId,
                                    alertPrice: double.parse(alertPriceController.text.trim()),
                                    instrumentId: selectedSymbol?.id ?? '',
                                  );
                                  priceAlertBloc.add(CreatePriceAlertEvent(reqData: reqData));
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  )
                )
              ],
            ),
          )
        ),
      ),
    );
  }

  //TODO : "Exchange" and "Symbol" are not allowed to Update
  bool get isAllowedToUpdate => widget.priceAlertData == null;

  //TODO : Check if the alert price is same as existing alert price
  bool get isPriceUnchanged {
    return widget.priceAlertData != null && (double.parse(alertPriceController.text.trim()) == widget.priceAlertData?.triggerPrice);
  }

}
