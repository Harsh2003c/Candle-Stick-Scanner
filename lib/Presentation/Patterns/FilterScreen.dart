import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/CreateFilterBottomSheet.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {

  ValueNotifier<bool> vnIsLoading = ValueNotifier(true);
  ValueNotifier<bool> vnUpdateList = ValueNotifier(true);

  late ExchangeListResponse selectedExchange;
  late TimeFrame selectedTimeFrame;
  SymbolListResponse? selectedSymbol;

  List<PatternFilterData> patterFilterList = [];

  bool isFiltersChanged = false;

  @override
  void initState() {
    super.initState();
    getFiltersList();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        Get.back(result: isFiltersChanged);
        return Future.value(false);
      },
      child: SafeArea(
        top: false,
        bottom: true,
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'Filter',
            onBackClick: () {
              Get.back(result: isFiltersChanged);
            },
            actionsPadding: EdgeInsets.only(right: 10),
            actionsList: [
              ValueListenableBuilder(
                valueListenable: vnUpdateList,
                builder: (context, value, child) {
                  return Visibility(
                    visible: patterFilterList.isNotEmpty,
                    child: SharedWidgets.commonTextButton(
                      title: 'Clear All',
                      onClick: () {
                        showDeleteFilterBottomSheet(isClearAll: true);
                      },
                    ),
                  );
                },
              )
            ],
          ),
          bottomNavigationBar: bottomNavButton(),
          body: filterListView(),
        )
      ),
    );
  }

  Widget filterListView() {
    return ValueListenableBuilder(
      valueListenable: vnIsLoading,
      builder: (context, value, child) {
        return ValueListenableBuilder(
          valueListenable: vnUpdateList,
          builder: (context, value, child) {
            return Visibility(
              visible: !vnIsLoading.value,
              replacement: Center(
                child: SharedWidgets.commonCircularIndicator(),
              ),
              child: Visibility(
                visible: patterFilterList.isNotEmpty,
                replacement: noFiltersLayout(),
                child: ListView.separated(
                  padding: AppDimensions.appPadding.copyWith(bottom: 15),
                  physics: const BouncingScrollPhysics(),
                  itemCount: patterFilterList.length,
                  separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(height: 0.5, verPadding: 5),
                  itemBuilder: (context, index) {
                    final filterData = patterFilterList[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            constraints: BoxConstraints(
                              maxWidth: Get.width * 0.8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SharedWidgets.textSemiBold(
                                        text: '${filterData.symbol.instrument} ${AppString.dot}',
                                        textSize: 17
                                    ),
                                    const SizedBox(width: 5),
                                    SharedWidgets.textRegular(
                                        text: filterData.exchange.exchange ?? '',
                                        textSize: 13
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  runSpacing: 10,
                                  spacing: 10,
                                  children: filterData.timeFrame.map((TimeFrame timeFrameData) {
                                    return Container(
                                      height: 25,
                                      constraints: BoxConstraints(
                                        maxWidth: 60
                                      ),
                                      padding: EdgeInsets.symmetric(horizontal: 8),
                                      decoration: BoxDecoration(
                                          color: AppColor.cardColor,
                                          borderRadius: BorderRadius.circular(15),
                                          border: Border.all(
                                              color: AppColor.white.withValues(alpha: 0.1)
                                          )
                                      ),
                                      child: Center(
                                        child: SharedWidgets.textRegular(
                                            text: timeFrameData.timeFrame ?? '',
                                            textSize: 12
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          SharedWidgets.circleSvgBtn(
                            icon: AppIcons.icDelete,
                            backgroundColor: Colors.red.withValues(alpha: 0.1),
                            onTap: () {
                              showDeleteFilterBottomSheet(index: index);
                            },
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget bottomNavButton() {
    return Padding(
      padding: const EdgeInsets.only(left: 15, right: 15, bottom: 20, top: 10),
      child: SharedWidgets.commonButton(
        title: 'Create New',
        onClick: () {
          showCreateFilterBottomSheet();
        },
      ),
    );
  }

  Widget noFiltersLayout() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
            AppIcons.icNoFilter,
          ),
          const SizedBox(height: 10),
          SharedWidgets.textMedium(
            text: "You Don't Have Any Filter's Created Yet",
            textSize: 18
          )
        ],
      ),
    );
  }

  void getFiltersList() async {
    vnIsLoading.value = true;
    patterFilterList = await AppController.getPatternFilterList();
    vnIsLoading.value = false;
    vnUpdateList.value = !vnUpdateList.value;
  }

  void saveFilter({required PatternFilterData filterData}) async {
    patterFilterList.insert(0, filterData);
    await SharedPref.removePrefData(Constant.keyPatternFilterList);
    await AppController.savePatternList(patternFilterList: patterFilterList);
    isFiltersChanged = true;
    vnUpdateList.value = !vnUpdateList.value;
  }

  void deleteFilter({required int index}) async {
    patterFilterList.removeAt(index);
    await SharedPref.removePrefData(Constant.keyPatternFilterList);
    await AppController.savePatternList(patternFilterList: patterFilterList);
    isFiltersChanged = true;
    vnUpdateList.value = !vnUpdateList.value;
  }

  void clearAllFilter() async {
    patterFilterList.clear();
    await SharedPref.removePrefData(Constant.keyPatternFilterList);
    isFiltersChanged = true;
    vnUpdateList.value = !vnUpdateList.value;
  }

  void showCreateFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      // isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return CreateFilterBottomSheet(
          onFilterCreated: ({patternFilterData}) {
            saveFilter(filterData: patternFilterData!);
          },
        );
      },
    );
  }

  void showDeleteFilterBottomSheet({bool isClearAll = false, int index = -1}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: AppColor.appBgColor,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return SafeArea(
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
                        text: isClearAll ? 'Clear' : 'Remove',
                        textSize: 20,
                      ),
                      SharedWidgets.circleSvgBtn(
                        icon: AppIcons.icClose,
                        iconHeight: 12,
                        iconPadding: EdgeInsets.all(10),
                        onTap: () {
                          Get.back(result: isFiltersChanged);
                        },
                      ),
                    ],
                  ),
                ),
                // const SizedBox(height: 15),
                SharedWidgets.textRegular(
                    text: isClearAll
                        ? 'Are you sure you want to clear all Filters?'
                        : 'Are you sure you want to remove this Filter?',
                    textSize: 16,
                    textColor: AppColor.textGray
                ),
                const SizedBox(height: 40),
                SharedWidgets.commonButton(
                  title: isClearAll ? 'Yes, Clear All' : 'Yes, Remove',
                  onClick: () {
                    if (isClearAll) {
                      clearAllFilter();
                    } else {
                      deleteFilter(index: index);
                    }
                    Get.back();
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

}
