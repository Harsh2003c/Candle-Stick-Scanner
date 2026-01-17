import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';

class SignOutBottomSheet extends StatefulWidget {
  const SignOutBottomSheet({super.key});

  @override
  State<SignOutBottomSheet> createState() => _SignOutBottomSheetState();
}

class _SignOutBottomSheetState extends State<SignOutBottomSheet> {

  ValueNotifier<bool> vnIsLoading = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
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
              Row(
                children: [
                  SharedWidgets.textSemiBold(
                    text: 'Sign Out',
                    textSize: 20,
                  ),
                  const Spacer(),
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
              SharedWidgets.textRegular(
                  text: "You'll no longer receive notification or personalized recommendations.",
                  textSize: 17,
                  textColor: AppColor.lightGray.withValues(alpha: 0.5),
                  maxLine: 3
              ),
              const SizedBox(height: 25),
              ValueListenableBuilder(
                valueListenable: vnIsLoading,
                builder: (context, value, child) {
                  return SharedWidgets.commonButton(
                    title: 'Continue to Sign Out',
                    isLoadingButton: value,
                    onClick: () async {
                      try {
                        vnIsLoading.value = true;
                        String deviceUniqueId = await AppController.getDeviceUniqueId() ?? '';
                        // String localIp = await AppController.getLocalIp();
                        PackageInfoModel packageInfoModel = await AppController.getPackageInfo();

                        final guestLoginReq = GuestLoginReq(
                          fcmToken: Constant.fcmToken,
                          deviceId: deviceUniqueId,
                          ipAddress: Constant.deviceIpAddress,
                          deviceOs: Platform.isIOS ? 'ios' : 'android',
                          appVersion: packageInfoModel.version ?? '1.0.0',
                        );

                        await SharedPref.clearAllSharedPrefs();
                        Constant.currentUser = null;
                        Constant.guestData = await AppController.guestLoginApi(reqData: guestLoginReq);
                        Constant.clientToken = Constant.guestData?.jwtToken ?? '';
                        Constant.isGuestLogin = true;
                        await SharedPref.savePreferenceValue(Constant.keyGuestLoginData, Constant.guestData ?? GuestSessionResponse());
                        vnIsLoading.value = true;
                        Get.back();
                      } catch (e) {
                        SharedWidgets.showSnackBar(messageText: e.toString());
                      }
                    },
                  );
                },
              ),
              const SizedBox(height: 15),
              SharedWidgets.commonButton(
                title: 'Cancel',
                buttonColor: AppColor.white.withValues(alpha: 0.15),
                onClick: () {
                  Get.back();
                },
              ),
              //AgaB0$6AtPhVIRxA2txpyVAuQaC0$aC0$
              const SizedBox(height: 20),
            ],
          ),
        )
    );
  }
}
