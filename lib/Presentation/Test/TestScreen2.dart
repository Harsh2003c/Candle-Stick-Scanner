import 'package:css_flutter/Utils/InjectPackageName.dart';

void main() => runApp(MaterialApp(home: DemoPage()));

class DemoPage extends StatefulWidget {
  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Manage Notification',
        actionsPadding: EdgeInsets.only(right: 15),
        actionsList: [
          InkWell(
            borderRadius: BorderRadius.circular(5),
            onTap: () {
              SharedWidgets.showSelectScannerBottomSheet(
                context: context,
                selectedScanner: null,
                onSelectScanner: ({selectedScanner}) async {
                  // this.selectedScanner = selectedScanner;
                  // await Future.delayed(Duration(milliseconds: 500));
                  // showCreateNotificationBottomSheet();
                },
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.add,
                    color: AppColor.primaryColor,
                    size: 18,
                  ),
                  const SizedBox(width: 5),
                  SharedWidgets.textRegular(
                    text: 'Add',
                    textSize: 14,
                    textColor: AppColor.primaryColor,
                  )
                ],
              ),
            ),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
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
                      // controller: widget.tabController,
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
                      tabs: [
                        Tab(
                          child: Text('Alerts', style: SharedWidgets.textStyleMedium(textSize: 16)),
                        ),
                        Tab(
                          child: Text('Triggered', style: SharedWidgets.textStyleMedium(textSize: 16)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: 50,
                itemBuilder: (_, index) => ListTile(title: Text("Item $index")),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class HideableAppBar extends StatefulWidget implements PreferredSizeWidget {
  final ScrollController scrollController;
  final PreferredSizeWidget child;
  final Duration duration;
  final double hideOffset;
  final Color backgroundColor;
  final double elevation;

  HideableAppBar({
    Key? key,
    required this.scrollController,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.hideOffset = 10.0,
    this.backgroundColor = Colors.white,
    this.elevation = 4,
  }) : super(key: key);

  @override
  State<HideableAppBar> createState() => _HideableAppBarState();

  @override
  Size get preferredSize => Size(Constant.appBarWidth, Constant.appBarHeight);
}

class _HideableAppBarState extends State<HideableAppBar> {
  bool _isVisible = true;
  double _lastOffset = 0.0;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    final offset = widget.scrollController.offset;

    if (offset > _lastOffset + widget.hideOffset && _isVisible) {
      setState(() => _isVisible = false);
    } else if (offset < _lastOffset - widget.hideOffset && !_isVisible) {
      setState(() => _isVisible = true);
    }

    _lastOffset = offset;
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_handleScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      height: _isVisible ? widget.preferredSize.height : 0.0,
      duration: widget.duration,
      child: Material(
        color: widget.backgroundColor,
        elevation: widget.elevation,
        child: SizedBox(
          height: widget.child.preferredSize.height,
          child: widget.child,
        ),
      ),
    );
  }
}
