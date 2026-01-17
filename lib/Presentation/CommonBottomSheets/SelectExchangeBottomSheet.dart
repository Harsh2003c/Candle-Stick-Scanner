import 'package:css_flutter/Utils/InjectPackageName.dart';

class SelectExchangeBottomSheet extends StatefulWidget {

  const SelectExchangeBottomSheet({
    super.key,
    required this.onSelectExchange,
    this.selectedExchange
  });

  final Function({ExchangeListResponse? selectedExchange}) onSelectExchange;
  final ExchangeListResponse? selectedExchange;

  @override
  State<SelectExchangeBottomSheet> createState() => _SelectExchangeBottomSheetState();
}

class _SelectExchangeBottomSheetState extends State<SelectExchangeBottomSheet> {

  ValueNotifier<String> vnSelectedExchangeId = ValueNotifier('');
  ExchangeListResponse? selectedExchange;

  @override
  void initState() {
    super.initState();
    if (widget.selectedExchange != null) {
      selectedExchange = Constant.exchangeList.firstWhere((element) => element.exchangeCode == (widget.selectedExchange?.exchangeCode ?? ''));
      vnSelectedExchangeId.value = selectedExchange?.exchangeCode ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SharedWidgets.textSemiBold(
                  text: 'Select Segment',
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
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ValueListenableBuilder(
                      valueListenable: vnSelectedExchangeId,
                      builder: (context, value, child) {
                        return Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: EdgeInsets.symmetric(vertical: 15),
                            itemCount: Constant.exchangeList.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final exchangeData = Constant.exchangeList[index];
                              return InkWell(
                                onTap: () {
                                  vnSelectedExchangeId.value = exchangeData.exchangeCode ?? '';
                                  selectedExchange = exchangeData;
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    SharedWidgets.textMedium(
                                      text: exchangeData.displayName ?? '',
                                      textSize: 16,
                                    ),
                                    Transform.scale(
                                      scale: 1.4,
                                      child: Radio(
                                        value: exchangeData.exchangeCode,
                                        groupValue: vnSelectedExchangeId.value,
                                        activeColor: AppColor.primaryColor,
                                        visualDensity: VisualDensity(vertical: -4, horizontal: -4),
                                        onChanged: (value) {
                                          vnSelectedExchangeId.value = exchangeData.exchangeCode ?? '';
                                          selectedExchange = exchangeData;
                                        },
                                      ),
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    )
                  ],
                ),
              )
            ),
            SharedWidgets.commonButton(
              title: 'Apply',
              onClick: () {
                widget.onSelectExchange(selectedExchange: selectedExchange);
                Get.back();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      )
    );
  }
}
