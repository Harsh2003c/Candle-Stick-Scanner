import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:css_flutter/main.dart';

class SignOutBottomSheet extends StatefulWidget {

  const SignOutBottomSheet({
    super.key,
    this.onSignOut,
  });

  final Function()? onSignOut;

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
          padding: AppDimensions.appPadding.copyWith(bottom: MediaQuery.of(context).viewInsets.bottom, top: 0),
          constraints: BoxConstraints(maxHeight: Get.height * 0.95),
          decoration: BoxDecoration(
            color: AppColor.cardBgColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    height: 5,
                    width: 60,
                    decoration: BoxDecoration(
                      color: AppColor.textGray.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColor.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(
                      AppIcons.icSignOut,
                      height: 30,
                      width: 30,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SharedWidgets.textSemiBold(
                    text: 'Are you sure you want to sign out?',
                    textSize: 20,
                    align: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  SharedWidgets.textRegular(
                    text: 'Don’t worry, your data and preferences will stay saved.',
                    textColor: AppColor.lightGray.withValues(alpha: 0.5),
                    textSize: 14,
                    maxLine: 4,
                    align: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: SharedWidgets.commonButton(
                          title: 'No',
                          isBorderButton: true,
                          borderColor: AppColor.textGray,
                          buttonColor: AppColor.black,
                          titleColor: AppColor.white,
                          onClick: () {
                            Get.back();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ValueListenableBuilder(
                          valueListenable: vnIsLoading,
                          builder: (context, value, child) {
                            return SharedWidgets.commonButton(
                              title: 'Yes, Sign Out',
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

                                  final isSignedInWithGoogle = await googleSignIn.isSignedIn();
                                  if (isSignedInWithGoogle) {
                                    await googleSignIn.disconnect();
                                    await googleSignIn.signOut();
                                  }
                                  Constant.currentUser = null;
                                  Constant.guestData = await AppController.guestLoginApi(reqData: guestLoginReq);
                                  Constant.clientToken = Constant.guestData?.jwtToken ?? '';
                                  Constant.isGuestLogin = true;
                                  await SharedPref.savePreferenceValue(Constant.keyGuestLoginData, Constant.guestData ?? GuestSessionResponse());
                                  vnIsLoading.value = false;
                                  if (widget.onSignOut != null) {
                                    widget.onSignOut!();
                                  }
                                  Get.back();
                                } catch (e) {
                                  SharedWidgets.showSnackBar(messageText: e.toString());
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
              /*Positioned(
                  top: 0,
                  right: 0,
                  child: SharedWidgets.circleSvgBtn(
                    icon: AppIcons.icClose,
                    iconHeight: 12,
                    iconPadding: EdgeInsets.all(10),
                    onTap: () {
                      Get.back();
                    },
                  )
              )*/
            ],
          ),
        )
    );
  }
}
