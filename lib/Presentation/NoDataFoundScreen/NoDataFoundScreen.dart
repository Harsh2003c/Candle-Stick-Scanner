
import '../../Utils/InjectPackageName.dart';

class NoDataFoundScreen extends StatefulWidget {

  final Function() onTryAgain;

  const NoDataFoundScreen({
    super.key,
    required this.onTryAgain,
  });

  @override
  State<NoDataFoundScreen> createState() => _NoDataFoundScreenState();
}

class _NoDataFoundScreenState extends State<NoDataFoundScreen> {
  ValueNotifier<bool> vnUpdateStatus = ValueNotifier(true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(AppIcons.icSomethingWentWrong),
          Padding(
            padding: const EdgeInsets.only(top: 15, bottom: 5, left: 10, right: 10),
            child: Column(
              children: [
                Text(
                  "Oops! Something Went Wrong",
                  textAlign: TextAlign.center,
                  style: SharedWidgets.textStyleSemiBold(
                    textSize: 26
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Something is not working, please try again and make sure you’re connected to internet.",
                  textAlign: TextAlign.center,
                  style: SharedWidgets.textStyleSemiBold(
                    textSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 15),
            child: Center(
              child: SizedBox(
                height: 45,
                width: 120,
                child: SharedWidgets.customButton(
                  title: "Try Again",
                  textSize: 13,
                  titleColor: AppColor.white,
                  buttonColor: AppColor.primaryColor,
                  onClick: () {
                    widget.onTryAgain();
                  },
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
