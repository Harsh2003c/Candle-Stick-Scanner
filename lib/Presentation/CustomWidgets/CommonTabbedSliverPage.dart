import 'package:css_flutter/Presentation/CustomWidgets/SliverTabBarDelegate.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class CommonTabbedSliverPage extends StatefulWidget {
  final String title;
  final VoidCallback onInfoTap;
  final TabController tabController;
  final List<Tab> tabs;
  final Widget body;
  final ValueChanged<String?> onSearch;
  final Widget exchangeSelector;
  final bool hideSearchBar;
  final ScrollPhysics? scrollPhysics;

  const CommonTabbedSliverPage({
    super.key,
    required this.title,
    required this.onInfoTap,
    required this.tabController,
    required this.tabs,
    required this.onSearch,
    required this.exchangeSelector,
    this.scrollPhysics,
    this.hideSearchBar = false,
    required this.body,
  });

  @override
  State<CommonTabbedSliverPage> createState() => _CommonTabbedSliverPageState();
}

class _CommonTabbedSliverPageState extends State<CommonTabbedSliverPage> {

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: widget.tabs.length,
      child: Scaffold(
        body: SafeArea(
          top: true,
          child: Column(
            children: [
              Expanded(
                child: NestedScrollView(
                  physics: widget.scrollPhysics,
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    SliverAppBar(
                      automaticallyImplyLeading: false,
                      pinned: false,
                      floating: true,
                      snap: true,
                      backgroundColor: AppColor.appBgColor,
                      titleSpacing: 0,
                      foregroundColor: AppColor.appBgColor,
                      surfaceTintColor: AppColor.appBgColor,
                      shadowColor: AppColor.appBgColor,
                      title: CustomAppBar(
                        title: widget.title,
                        actionsPadding: const EdgeInsets.only(right: 15),
                        actionsList: [
                          SharedWidgets.circleSvgBtn(
                            icon: AppIcons.icInfo,
                            iconHeight: 20,
                            iconPadding: const EdgeInsets.all(5),
                            onTap: widget.onInfoTap,
                          ),
                        ],
                      ),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: StickyHeaderDelegate(
                        height: widget.hideSearchBar ? 70 : null,
                        child: Column(
                          children: [
                            Padding(
                              padding: AppDimensions.appPadding,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  color: AppColor.black,
                                  padding: const EdgeInsets.all(4),
                                  child: SizedBox(
                                    height: 45,
                                    child: TabBar(
                                      controller: widget.tabController,
                                      labelColor: AppColor.white,
                                      labelStyle: SharedWidgets.textStyleMedium(textSize: 18),
                                      unselectedLabelColor: AppColor.textGray,
                                      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                                      indicator: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: AppColor.textGray.withAlpha(77),
                                      ),
                                      indicatorSize: TabBarIndicatorSize.tab,
                                      dividerColor: Colors.transparent,
                                      tabs: widget.tabs,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Visibility(
                              visible: !widget.hideSearchBar,
                              child: Padding(
                                padding: AppDimensions.appPadding.copyWith(top: 10),
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: CustomEditBox(
                                        height: 43,
                                        hintText: 'Search Symbol',
                                        isShowPrefixIcon: true,
                                        prefixSvgIcon: AppIcons.icSearch,
                                        prefixIconSize: 30,
                                        bgColor: AppColor.cardColor,
                                        borderColor: Colors.transparent,
                                        borderRadius: 50,
                                        onTextChange: ({value}) => widget.onSearch(value),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    widget.exchangeSelector,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  body: widget.body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}