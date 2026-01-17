import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class SelectScannerBottomSheet extends StatefulWidget {

  const SelectScannerBottomSheet({
    super.key,
    required this.onSelectScanner,
    this.selectedScanner,
    this.isCandleStick = true,
  });

  final Function({Scanners? selectedScanner}) onSelectScanner;
  final Scanners? selectedScanner;
  final bool? isCandleStick;

  @override
  State<SelectScannerBottomSheet> createState() => _SelectScannerBottomSheetState();
}

class _SelectScannerBottomSheetState extends State<SelectScannerBottomSheet> {

  ValueNotifier<String> vnSelectedScannerId = ValueNotifier('');
  Scanners? selectedScanner;

  List<Scanners> scanners = [];

  @override
  void initState() {
    super.initState();

    scanners = Constant.scanners.where((element) {
      return (element.scannerName ?? '').toLowerCase().contains('candlestick patterns') ||
          (element.scannerName ?? '').toLowerCase().contains('52-wk breakout');
          // || (element.scannerName ?? '').toLowerCase().contains('day breakout');
    }).toList();

    if (widget.selectedScanner != null) {
      selectedScanner = scanners.firstWhere((element) => element.scannerId == (widget.selectedScanner?.scannerId ?? ''));
      vnSelectedScannerId.value = selectedScanner?.scannerId ?? '';
    } else {
      if (widget.isCandleStick ?? false) {
        selectedScanner = scanners.firstWhere((element) => (element.scannerName ?? '').toLowerCase().contains('candlestick patterns'));
      } else {
        selectedScanner = scanners.firstWhere((element) => (element.scannerName ?? '').toLowerCase().contains('52-wk breakout'));
      }
      vnSelectedScannerId.value = selectedScanner?.scannerId ?? '';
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
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SharedWidgets.textSemiBold(
                    text: 'Select Scanner',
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
              const SizedBox(height: 10),
              Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder(
                          valueListenable: vnSelectedScannerId,
                          builder: (context, value, child) {
                            return Flexible(
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.symmetric(vertical: 15),
                                itemCount: scanners.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final scannerData = scanners[index];
                                  return InkWell(
                                    onTap: () {
                                      vnSelectedScannerId.value = scannerData.scannerId ?? '';
                                      selectedScanner = scannerData;
                                    },
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        SharedWidgets.textMedium(
                                          text: scannerData.scannerName ?? '',
                                          textSize: 16,
                                        ),
                                        Transform.scale(
                                          scale: 1.3,
                                          child: Radio(
                                            value: scannerData.scannerId,
                                            groupValue: vnSelectedScannerId.value,
                                            activeColor: AppColor.primaryColor,
                                            visualDensity: VisualDensity(vertical: -4, horizontal: -4),
                                            onChanged: (value) {
                                              vnSelectedScannerId.value = scannerData.scannerId ?? '';
                                              selectedScanner = scannerData;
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
              const SizedBox(height: 30),
              SharedWidgets.commonButton(
                title: 'Next',
                onClick: () {
                  if (selectedScanner == null) {
                    SharedWidgets.showSnackBar(messageText: 'Please select scanner');
                    return;
                  }
                  widget.onSelectScanner(selectedScanner: selectedScanner);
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
