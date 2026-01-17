import 'dart:convert';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Presentation/SelectSymbol/SelectSymbolScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class CreateFilterBottomSheet extends StatefulWidget {

  const CreateFilterBottomSheet({
    super.key,
    required this.onFilterCreated,
  });

  final Function({PatternFilterData? patternFilterData}) onFilterCreated;

  @override
  State<CreateFilterBottomSheet> createState() => _CreateFilterBottomSheetState();
}

class _CreateFilterBottomSheetState extends State<CreateFilterBottomSheet> {

  TextEditingController symbolController = TextEditingController();

  final ValueNotifier<Set<TimeFrame>> vnSelectedTimeFrames = ValueNotifier({});

  late ExchangeListResponse selectedExchange;
  SymbolListResponse? selectedSymbol;

  List<TimeFrame> timeFrames = List.from(Constant.timeFrames);
  Set<TimeFrame> selectedTimeFrames = {};

  @override
  void initState() {
    super.initState();

    timeFrames.insert(0, TimeFrame(timeFrame: 'All'));

    // Set "All" as default selected
    vnSelectedTimeFrames.value = {
      timeFrames.firstWhere((tf) => tf.timeFrame?.toLowerCase() == "all")
    };

    selectedExchange = Constant.exchangeList.firstWhere(
      (element) => (element.exchange ?? '').toLowerCase() == 'nse',
      orElse: () => Constant.exchangeList.first,
    );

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
                      text: 'Create Filter',
                      textSize: 20,
                    ),
                    SharedWidgets.circleSvgBtn(
                      icon: AppIcons.icClose,
                      iconHeight: 12,
                      iconPadding: EdgeInsets.all(10),
                      onTap: () {
                        Get.back();
                      },
                    ),
                  ],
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
                      symbolController.text = this.selectedSymbol?.tradingSymbol ?? '';
                    },
                  ));
                },
              ),

              Padding(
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
                    ValueListenableBuilder<Set<TimeFrame>>(
                      valueListenable: vnSelectedTimeFrames,
                      builder: (context, selectedSet, child) {
                        return Wrap(
                          runSpacing: 10,
                          spacing: 10,
                          children: timeFrames.map((TimeFrame timeFrame) {
                            final isSelected = selectedSet.contains(timeFrame);
                            final isAll = timeFrame.timeFrame?.toLowerCase() == "all";

                            return GestureDetector(
                              onTap: () {
                                final updatedSet = <TimeFrame>{};

                                if (isAll) {
                                  // If tapping "All", select only "All"
                                  updatedSet.add(timeFrame);
                                } else {
                                  updatedSet.addAll(selectedSet);
                                  updatedSet.removeWhere((tf) => tf.timeFrame?.toLowerCase() == "all");

                                  if (isSelected) {
                                    updatedSet.remove(timeFrame);
                                  } else {
                                    updatedSet.add(timeFrame);
                                  }

                                  // Check if all non-"All" timeframes are selected
                                  final nonAllFrames = timeFrames
                                      .where((tf) => tf.timeFrame?.toLowerCase() != "all")
                                      .toSet();

                                  if (updatedSet.containsAll(nonAllFrames)) {
                                    // Replace with only "All"
                                    updatedSet.clear();
                                    updatedSet.add(
                                      timeFrames.firstWhere((tf) => tf.timeFrame?.toLowerCase() == "all"),
                                    );
                                  }
                                }

                                vnSelectedTimeFrames.value = updatedSet;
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
                                    textColor: isSelected
                                        ? AppColor.primaryColor
                                        : AppColor.textGray,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              SharedWidgets.commonButton(
                title: 'Apply',
                onClick: () {
                  if (selectedSymbol == null) {
                    SharedWidgets.showSnackBar(messageText: 'Please select symbol.');
                    return;
                  }
                  if (vnSelectedTimeFrames.value.isEmpty) {
                    SharedWidgets.showSnackBar(messageText: 'Please select time frame.');
                    return;
                  }
                  List<TimeFrame> timeFramesList = List.from(timeFrames);
                  if (vnSelectedTimeFrames.value.toList().any((element) {
                    return (element.timeFrame?.toLowerCase() == 'all');
                  })) {
                    timeFramesList = List.from(timeFrames);
                    timeFramesList.removeWhere((element) => element.timeFrame?.toLowerCase() == 'all');
                  } else {
                    timeFramesList = List.from(vnSelectedTimeFrames.value.toList());
                  }
                  // printLog(tag: 'timeFramesList', msg: jsonEncode(timeFramesList));
                  Get.back();
                  widget.onFilterCreated(
                    patternFilterData: PatternFilterData(
                      exchange: selectedExchange,
                      symbol: selectedSymbol!,
                      timeFrame: timeFramesList
                    )
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        )
      ),
    );
  }
}
