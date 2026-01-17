import 'package:css_flutter/Utils/InjectPackageName.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.scrollController1,
    this.scrollController2,
    this.appBarTitle,
    this.title,
    this.actionsList,
    this.titleSpacing = 5,
    this.leadingWidth,
    this.leading,
    this.bgColor,
    this.backBtnColor,
    this.isVisible = true,
    this.isBackButtonVisible = true,
    this.onBackClick,
    this.isShowSearchIcon = false,
    this.onSearch,
    this.elevation = 1.3,
    this.initialSearchTxt,
    this.actionsPadding,
    this.backBtnIcon,
    this.appBarHeight,
    this.backBtnPadding,
  });

  final ScrollController? scrollController1; // Optional controller
  final ScrollController? scrollController2; // Optional controller
  final Widget? appBarTitle;
  final Widget? leading;
  final List<Widget>? actionsList;
  final String? title;
  final String? initialSearchTxt;
  final String? backBtnIcon;
  final double? titleSpacing;
  final double? leadingWidth;
  final double elevation;
  final double? appBarHeight;
  final bool isVisible;
  final bool isBackButtonVisible;
  final bool isShowSearchIcon;
  final Color? bgColor, backBtnColor;
  final EdgeInsets? actionsPadding;
  final EdgeInsets? backBtnPadding;
  final Function()? onBackClick;
  final Function({String? searchText})? onSearch;

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => Size(Constant.appBarWidth, appBarHeight ?? Constant.appBarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  final ValueNotifier<bool> vnIsSearch = ValueNotifier(false);
  final ValueNotifier<bool> vnIsAppBarVisible = ValueNotifier(true);

  TextEditingController searchEditingController = TextEditingController();
  FocusNode fnSearch = FocusNode();
  CancelableOperation? cancellableOperation;

  String searchText = "";
  double lastOffset = 0.0;
  List<Widget>? actions = [];

  @override
  void initState() {
    super.initState();

    if ((widget.initialSearchTxt ?? '').isNotEmpty) {
      searchEditingController.text = widget.initialSearchTxt ?? '';
      vnIsSearch.value = true;
      widget.onSearch?.call(searchText: widget.initialSearchTxt);
    }

    if (widget.scrollController1 != null) {
      attachToScrollController(widget.scrollController1!);
    }

    Constant.manageAppBarVisibilityEvent.subscribe((args) {
      if (args.value == 1) {
        if (widget.scrollController2 != null) {
          attachToScrollController(widget.scrollController2!);
        }
        else if (widget.scrollController1 != null) {
          attachToScrollController(widget.scrollController1!);
        }
      }
    });

  }

  /// Attach scroll listener to hide/show app bar based on scroll direction
  void attachToScrollController(ScrollController controller, {double sensitivity = 1}) {
    controller.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (controller.offset <= 1) {
        vnIsAppBarVisible.value = true;
        return;
      }
      if (controller.position.userScrollDirection == ScrollDirection.reverse) {
        vnIsAppBarVisible.value = false;
      }
      if (controller.position.userScrollDirection == ScrollDirection.forward) {
        vnIsAppBarVisible.value = true;
      }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    actions = [];

    if (widget.isShowSearchIcon) {
      actions!.add(
        Padding(
          key: const Key("search_icon"),
          padding: const EdgeInsets.only(right: 8.0),
          child: SharedWidgets.svgIconButton(
            icon: '',
            iconColor: AppColor.white,
            onClick: () {
              vnIsSearch.value = true;
            },
          ),
        ),
      );
    }

    if (widget.actionsList != null) {
      actions?.addAll(widget.actionsList!);
    }

    return ValueListenableBuilder<bool>(
      valueListenable: vnIsAppBarVisible,
      builder: (_, isVisible, _) {
        final double fullHeight = widget.appBarHeight ?? Constant.appBarHeight + MediaQuery.of(context).viewPadding.top;
        final double collapsedHeight = MediaQuery.of(context).viewPadding.top;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: (isVisible ? fullHeight : collapsedHeight),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: ClipRect(
              key: const ValueKey("visible_appbar"),
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: 1.0,
                child: ValueListenableBuilder<bool>(
                  valueListenable: vnIsSearch,
                  builder: (vnContext, isSearchMode, child) {
                    return AppBar(
                      systemOverlayStyle: SystemUiOverlayStyle(
                        statusBarColor: AppColor.appBgColor,
                        statusBarIconBrightness: Brightness.light,
                        statusBarBrightness: Brightness.dark,
                      ),
                      centerTitle: false,
                      actionsPadding: widget.actionsPadding ?? Constant.appBarActionsPadding,
                      surfaceTintColor: AppColor.appBgColor,
                      elevation: widget.elevation,
                      shadowColor: AppColor.textBlack.withOpacity(0.4),
                      backgroundColor: widget.bgColor ?? AppColor.appBgColor,
                      titleSpacing: widget.titleSpacing ?? 5,
                      leadingWidth: widget.leadingWidth ?? 50,
                      leading: widget.isBackButtonVisible
                          ? Container(
                        margin: widget.backBtnPadding ?? EdgeInsets.only(left: 15),
                            child: SharedWidgets.circleSvgBtn(
                              icon: widget.backBtnIcon ?? AppIcons.icBackArrow,
                              iconHeight: 16,
                              iconPadding: const EdgeInsets.all(12),
                              onTap: () {
                                if (widget.onBackClick != null) {
                                  widget.onBackClick!();
                                } else {
                                  Navigator.pop(context);
                                }
                              },
                            ),
                          )
                          : widget.leading,
                      title: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Visibility(
                          visible: isSearchMode,
                          replacement: widget.appBarTitle ??
                              SharedWidgets.textSemiBold(
                                text: widget.title ?? "",
                                textColor: AppColor.white,
                                textSize: 19,
                              ),
                          child: searchAppBar(),
                        ),
                      ),
                      automaticallyImplyLeading: isSearchMode,
                      actions: isSearchMode ? [] : actions,
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget searchAppBar() {
    return SizedBox(
      height: Constant.appBarHeight - 10,
      child: TextFormField(
        controller: searchEditingController,
        focusNode: fnSearch,
        keyboardType: TextInputType.text,
        autocorrect: true,
        autofocus: (widget.initialSearchTxt ?? '').isEmpty,
        cursorColor: AppColor.white,
        style: TextStyle(
          color: AppColor.white,
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
          hintText: AppString.search,
          hintStyle: TextStyle(
            color: AppColor.white,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          suffixIcon: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              if (searchEditingController.text.isNotEmpty) {
                searchEditingController.clear();
                fnSearch.requestFocus();
                widget.onSearch?.call(searchText: "");
              } else {
                vnIsSearch.value = false;
              }
            },
            child: Icon(
              Icons.cancel_outlined,
              size: 24,
              color: AppColor.white,
            ),
          ),
        ),
        onChanged: (value) {
          if (searchText != value) {
            searchText = value;
            fromCancelable(search(value)).then((searchText) {
              widget.onSearch?.call(searchText: searchText);
            });
          }
        },
      ),
    );
  }

  Future<dynamic> fromCancelable(Future<dynamic> future) async {
    cancellableOperation?.cancel();
    cancellableOperation = CancelableOperation.fromFuture(future, onCancel: () {});
    return cancellableOperation!.value;
  }

  Future<String> search(String searchText) async {
    return Future.delayed(const Duration(milliseconds: 500), () => searchText);
  }
}