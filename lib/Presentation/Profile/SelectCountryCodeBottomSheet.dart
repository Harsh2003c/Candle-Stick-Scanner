import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class SelectCountryCodeBottomSheet extends StatefulWidget {

  const SelectCountryCodeBottomSheet({
    super.key,
    this.onSelectCode,
    this.selectedCountry,
  });

  final Function({required MobileCodeResponse selectedCode})? onSelectCode;
  final MobileCodeResponse? selectedCountry;

  @override
  State<SelectCountryCodeBottomSheet> createState() => _SelectCountryCodeBottomSheetState();
}

class _SelectCountryCodeBottomSheetState extends State<SelectCountryCodeBottomSheet> {

  TextEditingController searchController = TextEditingController();

  List<MobileCodeResponse> originalList = List.from(Constant.mobileCodes);
  List<MobileCodeResponse> filteredList = List.from(Constant.mobileCodes);

  ValueNotifier<bool> vnUpdateUi = ValueNotifier(false);

  MobileCodeResponse? selectCountry;

  @override
  void initState() {
    super.initState();
    if (widget.selectedCountry != null) {
      selectCountry = widget.selectedCountry;
      filteredList.removeWhere((element) => element.mobileCode == widget.selectedCountry?.mobileCode);
      filteredList.insert(0, selectCountry!);
    } else {
      selectCountry = Constant.mobileCodes.firstWhereOrNull(
        (element) => element.mobileCode == (Constant.currentUser?.mobileCode ?? ''),
      );
    }
    originalList.removeWhere((element) => element.mobileCode == (Constant.currentUser?.mobileCode ?? ''));
    filteredList.removeWhere((element) => element.mobileCode == (Constant.currentUser?.mobileCode ?? ''));

  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        decoration: BoxDecoration(
          color: AppColor.cardBgColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        constraints: BoxConstraints(maxHeight: Get.height * 0.85),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SharedWidgets.textSemiBold(
                          text: 'Select Country',
                          textSize: 20
                      ),
                      SharedWidgets.circleSvgBtn(
                        icon: AppIcons.icClose,
                        iconHeight: 12,
                        iconPadding: EdgeInsets.all(10),
                        onTap: () {
                          Get.back();
                        },
                      )
                    ],
                  ),
                  const SizedBox(height: 15),
                  CustomEditBox(
                    textEditingController: searchController,
                    borderColor: Colors.transparent,
                    bgColor: AppColor.white.withValues(alpha: 0.03),
                    borderRadius: 18,
                    isShowPrefixIcon: true,
                    prefixSvgIcon: AppIcons.icSearch,
                    hintText: 'Search Country Code',
                    onTextChange: ({value}) {
                      searchMobileCode(searchText: value ?? '');
                    },
                  ),
                  const SizedBox(height: 15),
                  /*Visibility(
                    visible: selectCountry != null,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                SharedWidgets.textRegular(
                                  text: selectCountry?.countryName ?? '',
                                  textSize: 16,
                                ),
                                const SizedBox(width: 5),
                                SvgPicture.asset(
                                  AppIcons.icSelectedCode,
                                )
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          SharedWidgets.textRegular(
                            text: selectCountry?.mobileCode ?? '',
                            textSize: 16,
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),*/
                ],
              ),
            ),

            Flexible(
              child: ValueListenableBuilder(
                valueListenable: vnUpdateUi,
                builder: (context, value, child) {
                  return ListView.separated(
                    itemCount: filteredList.length,
                    shrinkWrap: true,
                    separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(
                      height: 0.5,
                      horPadding: 15,
                      dividerColor: AppColor.gray.withValues(alpha: 0.2),
                    ),
                    itemBuilder: (context, index) {
                      final data = filteredList[index];
                      bool isSelected = data.mobileCode == selectCountry?.mobileCode;
                      return Material(
                        color: AppColor.cardBgColor,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: isSelected ? 15 : 0),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(isSelected ? 7 : 0),
                            onTap: () {
                              if (widget.onSelectCode != null) widget.onSelectCode!(selectedCode: data);
                              Get.back();
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 15, horizontal: isSelected ? 10 : 25),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColor.primaryColor.withValues(alpha: 0.1) : null,
                                borderRadius: BorderRadius.circular(isSelected ? 7 : 0),
                                border: Border.all(
                                  color: isSelected ? AppColor.primaryColor : Colors.transparent
                                )
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Visibility(
                                          visible: isSelected,
                                          child: Padding(
                                            padding: const EdgeInsets.only(right: 5),
                                            child: Icon(
                                              Icons.check_circle,
                                              color: AppColor.primaryColor,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: SharedWidgets.textRegular(
                                            text: data.countryCode ?? '',
                                            textSize: 16,
                                            textColor: isSelected ? AppColor.primaryColor : AppColor.white,
                                            // fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  SharedWidgets.textRegular(
                                    text: '+${data.mobileCode ?? ''}',
                                    textSize: 16,
                                    textColor: isSelected ? AppColor.primaryColor : AppColor.white,
                                      // fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  void searchMobileCode({required String searchText}) {
    filteredList = originalList.where((element) {
      return (element.mobileCode ?? '').toLowerCase().contains(searchText.toLowerCase())
          || (element.countryCode ?? '').toLowerCase().contains(searchText.toLowerCase())
          || (element.mobileCode ?? '').toLowerCase().contains(searchText.toLowerCase());
    }).toList();
    vnUpdateUi.value = !vnUpdateUi.value;
  }

}
