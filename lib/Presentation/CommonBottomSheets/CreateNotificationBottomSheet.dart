import 'dart:convert';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Notification/NotificationResponseModels.dart';
import 'package:css_flutter/Blocs/Notification/notification_bloc.dart';
import 'package:css_flutter/Presentation/SelectSymbol/SelectSymbolScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateNotificationBottomSheet extends StatefulWidget {

  const CreateNotificationBottomSheet({
    super.key,
    required this.onNotificationCreated,
    this.selectedScanner,
    this.selectedPattern,
    this.selectedExchange,
    this.selectedSymbol,
    this.selectedTimeFrame,
    this.isShowCandlePattern = false,
    this.isBreakOut = false,
    this.isHigh = true,
  });

  final bool isShowCandlePattern;
  final bool isBreakOut;
  final bool isHigh;
  final Scanners? selectedScanner;
  final SymbolListResponse? selectedSymbol;
  final String? selectedPattern;
  final String? selectedTimeFrame;
  final String? selectedExchange;
  final Function({required NotificationDataResponse notificationData}) onNotificationCreated;

  @override
  State<CreateNotificationBottomSheet> createState() => _CreateNotificationBottomSheetState();
}

class _CreateNotificationBottomSheetState extends State<CreateNotificationBottomSheet> {

  final notificationBloc = getIt.get<NotificationBloc>();

  TextEditingController symbolController = TextEditingController();

  ValueNotifier<String> vnSelectedBreakout = ValueNotifier('high');
  final ValueNotifier<TimeFrame?> vnSelectedTimeFrame = ValueNotifier(null);

  late Patterns selectedPattern;
  late ExchangeListResponse selectedExchange;
  SymbolListResponse? selectedSymbol;

  bool isApiLoading = false;

  @override
  void initState() {
    super.initState();

    vnSelectedBreakout.value = widget.isHigh ? 'high' : 'low';

    printLog(tag: 'selectedSymbol', msg: '${jsonEncode(selectedSymbol)}');

    selectedPattern = Constant.patterns.firstWhere((element) {
      return (element.patternName ?? '').toLowerCase() == (widget.selectedPattern ?? '').toLowerCase();
    },
      orElse: () => Constant.patterns.first,
    );

    selectedExchange = Constant.exchangeList.firstWhere((element) {
      return (element.exchange ?? '').toLowerCase() == (widget.selectedExchange ?? '').toLowerCase();
    },
      orElse: () => Constant.exchangeList.firstWhere(
            (e) => e.exchange.toString().toLowerCase() == 'nse',
        orElse: () => Constant.exchangeList.first,
      ),
    );

    selectedSymbol = widget.selectedSymbol;
    symbolController.text = selectedSymbol?.instrument ?? '';
    if ((selectedSymbol?.id ?? '').isEmpty) {
      AppController.getSymbolList(exchangeId: selectedExchange.exchangeCode ?? '').then((value) {
        selectedSymbol = Constant.symbolList.firstWhereOrNull((element) {
          return (element.instrument ?? '').toLowerCase() == (widget.selectedSymbol?.instrument ?? '').toLowerCase();
        });
        symbolController.text = selectedSymbol?.instrument ?? '';
      });
    }

    vnSelectedTimeFrame.value = Constant.timeFrames.firstWhere((element) {
      return (element.timeFrame ?? '').toLowerCase() == (widget.selectedTimeFrame ?? '').toLowerCase();
    },
      orElse: () => Constant.timeFrames.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isApiLoading,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !isApiLoading) {
          Get.back();
        }
      },
      child: SafeArea(
        top: false,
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
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SharedWidgets.textSemiBold(
                      text: 'Add Preferences',
                      textSize: 20,
                    ),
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
              ),

              // TODO : Candle Pattern
              Visibility(
                visible: widget.isShowCandlePattern && !widget.isBreakOut,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SharedWidgets.textRegular(
                          text: 'Candle Pattern',
                          textSize: 16,
                          textColor: AppColor.textGray
                      ),
                      const SizedBox(height: 5),
                      SharedWidgets.genericDropDown<Patterns>(
                        width: Get.width,
                        selectedLabelWidth: Get.width,
                        selectedItemTextStyle: SharedWidgets.textStyleMedium(textSize: 16),
                        backGroundColor: AppColor.bottomSheetBackColor,
                        itemList: Constant.patterns,
                        selectedItem: selectedPattern,
                        getLabel: (item) => item.patternName.toString(),
                        onSelectItem: ({selected}) {
                          selectedPattern = selected!;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // TODO : Exchange
              const SizedBox(height: 10),
              SharedWidgets.textRegular(
                  text: 'Segment',
                  textSize: 16,
                  textColor: AppColor.textGray
              ),
              const SizedBox(height: 10),
              SharedWidgets.genericDropDown<ExchangeListResponse>(
                width: Get.width,
                disableSearch: true,
                selectedLabelWidth: Get.width,
                selectedItemTextStyle: SharedWidgets.textStyleMedium(textSize: 16),
                backGroundColor: AppColor.bottomSheetBackColor,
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

              // TODO : Symbol
              const SizedBox(height: 20),
              SharedWidgets.textRegular(
                  text: 'Symbol',
                  textSize: 16,
                  textColor: AppColor.textGray
              ),
              const SizedBox(height: 5),
              CustomEditBox(
                readOnly: true,
                textEditingController: symbolController,
                bgColor: AppColor.bottomSheetBackColor,
                hintText: 'Select Symbol',
                hintTextSize: 16,
                onTap: () {
                  Get.to(() => SelectSymbolScreen(
                    selectedExchange: selectedExchange,
                    selectedSymbol: selectedSymbol,
                    onSelectSymbol: ({selectedSymbol}) {
                      this.selectedSymbol = selectedSymbol;
                      symbolController.text = this.selectedSymbol?.instrument ?? '';
                    },
                  ));
                },
              ),

              // TODO : Time Frame
              Visibility(
                visible: !widget.isBreakOut,
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SharedWidgets.textRegular(
                        text: 'Time Frame',
                        textSize: 16,
                        textColor: AppColor.textGray
                      ),
                      const SizedBox(height: 10),
                      ValueListenableBuilder<TimeFrame?>(
                        valueListenable: vnSelectedTimeFrame, // ValueNotifier<TimeFrame?>
                        builder: (context, selected, child) {
                          return Wrap(
                            runSpacing: 10,
                            spacing: 10,
                            children: Constant.timeFrames.map((TimeFrame timeFrame) {
                              final isSelected = selected == timeFrame;
                              return GestureDetector(
                                onTap: () {
                                  vnSelectedTimeFrame.value = timeFrame;
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.ease,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                                  child: Text(
                                    timeFrame.timeFrame ?? '',
                                    style: SharedWidgets.textStyleRegular(
                                      textSize: 14,
                                      textColor:
                                      isSelected ? AppColor.primaryColor : AppColor.textGray,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      )

                      /*SharedWidgets.genericDropDown<TimeFrame>(
                        width: Get.width,
                        selectedLabelWidth: Get.width,
                        selectedItemTextStyle: SharedWidgets.textStyleMedium(textSize: 16),
                        backGroundColor: AppColor.bottomSheetBackColor,
                        itemList: Constant.timeFrames,
                        selectedItem: selectedTimeFrame,
                        getLabel: (item) => item.timeFrame.toString(),
                        onSelectItem: ({selected}) {
                          selectedTimeFrame = selected!;
                        },
                      ),*/
                    ],
                  ),
                )
              ),

              // TODO : High-Low Breakout
              Visibility(
                visible: widget.isBreakOut,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: ValueListenableBuilder(
                    valueListenable: vnSelectedBreakout,
                    builder: (context, value, child) {
                      return Column(
                        children: [
                          InkWell(
                            onTap: () {
                              vnSelectedBreakout.value = 'high';
                            },
                            child: Row(
                              children: [
                                Transform.scale(
                                  scale: 1.4,
                                  child: Radio(
                                    value: 'high',
                                    groupValue: vnSelectedBreakout.value,
                                    activeColor: AppColor.primaryColor,
                                    visualDensity: VisualDensity(vertical: -4, horizontal: -4),
                                    onChanged: (value) {
                                      vnSelectedBreakout.value = 'high';
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SharedWidgets.textMedium(
                                  text: (widget.selectedScanner?.scannerName ?? '').toLowerCase().contains('day breakout')
                                      ? 'Day High Breakout'
                                      : '52-Wk High Breakout',
                                  textSize: 16,
                                )
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                          InkWell(
                            onTap: () {
                              vnSelectedBreakout.value = 'low';
                            },
                            child: Row(
                              children: [
                                Transform.scale(
                                  scale: 1.4,
                                  child: Radio(
                                    value: 'low',
                                    groupValue: vnSelectedBreakout.value,
                                    activeColor: AppColor.primaryColor,
                                    visualDensity: VisualDensity(vertical: -4, horizontal: -4),
                                    onChanged: (value) {
                                      vnSelectedBreakout.value = 'low';
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SharedWidgets.textMedium(
                                  text: (widget.selectedScanner?.scannerName ?? '').toLowerCase().contains('day breakout')
                                      ? 'Day Low Breakout'
                                      : '52-Wk Low Breakout',
                                  textSize: 16,
                                )
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                )
              ),

              // TODO : Save
              BlocConsumer(
                bloc: notificationBloc,
                listener: (context, state) {
                  if (state is CreateNotificationAlertLoadingState) {
                    isApiLoading = true;
                  }
                  if (state is CreateNotificationAlertCompleteState) {
                    isApiLoading = false;
                    final notificationData = NotificationDataResponse(
                      id: state.notificationAlertResponse.id,
                      instrumentExchange: selectedExchange.exchange,
                      instrumentId: selectedSymbol?.id,
                      instrumentName: selectedSymbol?.instrument,
                      scannerName: widget.selectedScanner?.scannerName,
                      patternName: selectedPattern.patternName,
                      timeFrame: vnSelectedTimeFrame.value?.timeFrame,
                      isHighBreakout: vnSelectedBreakout.value == 'high',
                      isLowBreakout: vnSelectedBreakout.value == 'low',
                      isEnable: true,
                      highPrice: state.notificationAlertResponse.currentPrice,
                      lowPrice: state.notificationAlertResponse.currentPrice,
                      entryDateTime: DateTime.now().toIso8601String()
                    );
                    widget.onNotificationCreated(notificationData: notificationData);
                    Get.back();
                  }
                  if (state is CreateNotificationAlertErrorState) {
                    isApiLoading = false;
                  }
                },
                builder: (context, state) {
                  return SharedWidgets.commonButton(
                    title: 'Save',
                    isLoadingButton: state is CreateNotificationAlertLoadingState,
                    onClick: () {
                      if (checkValidations()) {
                        final reqData = CreateNotificationAlertReq(
                          userId: Constant.getUserId,
                          scannerId: widget.selectedScanner?.scannerId ?? '',
                          patternId: widget.isShowCandlePattern ? (selectedPattern.patternId ?? '') : '',
                          instrumentId: selectedSymbol?.id ?? '',
                          timeFrameId: widget.isShowCandlePattern ? (vnSelectedTimeFrame.value?.id ?? '') : '',
                          isHighBreakout: vnSelectedBreakout.value == 'high',
                          isLowBreakout: vnSelectedBreakout.value == 'low',
                        );
                        printLog(tag: 'reqData', msg: jsonEncode(reqData));
                        notificationBloc.add(CreateNotificationAlertEvent(reqData: reqData));
                      }
                    },
                  );
                },
              ),
              const SizedBox(height: 15),
            ],
          ),
        )
      ),
    );
  }

  bool checkValidations() {
    if (selectedExchange == null) {
      SharedWidgets.showSnackBar(messageText: 'Please select exchange.');
      return false;
    }
    else if (selectedSymbol == null) {
      SharedWidgets.showSnackBar(messageText: 'Please select symbol.');
      return false;
    }
    return true;
  }

}
