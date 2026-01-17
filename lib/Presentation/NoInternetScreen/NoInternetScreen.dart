import 'package:restart_app/restart_app.dart';

import '../../Utils/InjectPackageName.dart';

class NoInternetScreen extends StatefulWidget {
  const NoInternetScreen({super.key});

  @override
  State<NoInternetScreen> createState() => _NoInternetScreenState();
}

class _NoInternetScreenState extends State<NoInternetScreen> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: AppDimensions.appPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(AppIcons.icNoInternet),
            Padding(
              padding: const EdgeInsets.only(top: 15, bottom: 10),
              child: SharedWidgets.textSemiBold(
                text: "No Internet Connection!",
                textSize: 28
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 25),
              child: SharedWidgets.textMedium(
                text: "Please Check Your Internet Connection and try again",
                textSize: 14,
                align: TextAlign.center,
                maxLine: 2,
                textColor: AppColor.textWhite,
              ),
            ),
            Center(
              child: SizedBox(
                height: 45,
                width: 120,
                child: SharedWidgets.customButton(
                  title: "Try Again",
                  // textSize: 13,
                  // titleColor: AppColor.white,
                  // buttonColor: AppColor.primaryColor,
                  onClick: () async {
                    Restart.restartApp();
                    // Get.offAll(const SplashScreen());
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
