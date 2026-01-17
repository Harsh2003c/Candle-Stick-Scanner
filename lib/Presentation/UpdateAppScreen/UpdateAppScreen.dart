
import 'dart:io';

import '../../Utils/InjectPackageName.dart';

class UpdateAppScreen extends StatefulWidget {

  final bool isMajor;

  const UpdateAppScreen({
    super.key,
    this.isMajor = false
  });

  @override
  State<UpdateAppScreen> createState() => _UpdateAppScreenState();
}

class _UpdateAppScreenState extends State<UpdateAppScreen> {
  bool? isLoginValid = false;
  String? clientToken;
  ValueNotifier<bool> vnUpdateStatus = ValueNotifier(true);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(AppIcons.icUpdateApp),
            Padding(
              padding: const EdgeInsets.only(top: 15, bottom: 10),
              child: SharedWidgets.textSemiBold(
                text: "Update Required!!",
                textSize: 28,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 15, left: 30, right: 30),
              child: Text(
                "Time to level up your app experience! Update now to enjoy smoother experience, fresh features and much more.",
                textAlign: TextAlign.center,
                style: SharedWidgets.textStyleRegular(
                  textSize: 14,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SharedWidgets.commonButton(
                title: 'Update',
                onClick: () {
                  openAppInStore();
                },
              ),
              const SizedBox(
                height: 12,
              ),
              Visibility(
                visible: !widget.isMajor,
                child: SharedWidgets.commonButton(
                  title: 'Skip',
                  isBorderButton: true,
                  titleColor: AppColor.primaryColor,
                  buttonColor: Colors.transparent,
                  onClick: () {
                    Get.back();
                  },
                ),
              ),
              SizedBox(
                height: Platform.isIOS ? 18 : 10,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void openAppInStore() async {
    try {
      // final packageInfo = await AppController.getPackageInfo();
      // final appId = packageInfo.packageName;
      final appUrl = Platform.isIOS
          ? Uri.parse(Constant.getAppDataResponse?.appSettings?.iosLiveUrl ?? '')
          : Uri.parse('${Constant.getAppDataResponse?.appSettings?.iosLiveUrl}');
      printLog(tag: "check app url",msg: "$appUrl");
      await launchUrl(appUrl, mode: LaunchMode.externalApplication);
    } catch (ex, st) {
      printLog(tag: "OpenAppInStoreError:", msg: "$ex ---- $st", fromCatch: true);
      SharedWidgets.showSnackBar(messageText: AppString.errorMsg);
    }
  }
}
