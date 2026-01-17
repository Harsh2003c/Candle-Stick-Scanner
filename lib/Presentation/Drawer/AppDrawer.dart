import 'dart:ui';

import 'package:css_flutter/Presentation/CommonBottomSheets/SignOutBottomSheet.dart';
import 'package:css_flutter/Presentation/Profile/ProfileScreen.dart';
import 'package:css_flutter/Presentation/Subscription/PurchaseSubscriptionScreen.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:in_app_review/in_app_review.dart';

class AppDrawer extends StatefulWidget {

  const AppDrawer({
    super.key,
    required this.scaffoldKey,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Get.width * 0.8,
      child: Drawer(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
          child: Container(
            width: 200.0,
            height: 200.0,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2)
              // color: Colors.grey[200]?.withValues(alpha: 0.05),
            ),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: AppDimensions.appPadding.copyWith(left: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (Constant.currentUser != null) {
                                widget.scaffoldKey.currentState?.closeDrawer();
                                Get.to(() => ProfileScreen());
                              }
                            },
                            child: Row(
                              children: [
                                Visibility(
                                  visible: Constant.currentUser != null,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: buildNameAvatar(
                                      Constant.currentUser?.fullName ?? '',
                                      backgroundColor: Colors.grey.withValues(alpha: 0.3),
                                      textStyle: SharedWidgets.textStyleSemiBold(
                                        textSize: 22
                                      )
                                    ),
                                  )
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SharedWidgets.textSemiBold(
                                      text: Constant.currentUser != null ? Constant.currentUser?.fullName ?? '' : 'Hi User!',
                                      textSize: 20,
                                    ),
                                    Visibility(
                                      visible: Constant.currentUser != null,
                                      child: SharedWidgets.textRegular(
                                        text: 'View Profile',
                                        textSize: 12,
                                        textColor: AppColor.primaryColor
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.currentUser == null,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: SharedWidgets.textRegular(
                                text: 'Sign in to Unlock personalized experience!',
                                textSize: 13,
                                textColor: AppColor.textGray,
                                maxLine: 3,
                              ),
                            ),
                          ),
                          Visibility(
                            visible: Constant.currentUser == null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              child: SharedWidgets.commonButton(
                                title: 'Sign in/Sign up',
                                buttonColor: AppColor.primaryColor.withValues(alpha: 0.2),
                                titleColor: AppColor.primaryColor,
                                titleStyle: SharedWidgets.textStyleSemiBold().copyWith(
                                  color: AppColor.primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16
                                ),
                                onClick: () {
                                  widget.scaffoldKey.currentState?.closeDrawer();
                                  AppController.showLoginBottomSheet(context: context);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          widget.scaffoldKey.currentState?.closeDrawer();
                          Get.to(() => PurchaseSubscriptionScreen());
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: SvgPicture.asset(
                                  AppIcons.icUpgrade2,
                                  height: 18,
                                  width: 18,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: SharedWidgets.textSemiBold(
                                  text: 'Upgrade to Premium',
                                  textSize: 16,
                                  textColor: AppColor.gold,
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 22,
                                color: AppColor.gold,
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    SharedWidgets.horizontalDivider(horPadding: 15, height: 0.5),
                    itemWidget(
                      title: 'About',
                      iconPath: AppIcons.icAbout,
                      onTap: () {
                        launchUrl(
                          Uri.parse(Constant.getAppDataResponse?.appSettings?.aboutUsLink ?? ''),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                    ),
                    SharedWidgets.horizontalDivider(horPadding: 15, height: 0.5),
                    itemWidget(
                      title: 'Contact Us',
                      iconPath: AppIcons.icPhone,
                      onTap: () {
                        final Uri emailUri = Uri(
                          scheme: 'mailto',
                          path: Constant.getAppDataResponse?.appSettings?.contactUsEmail ?? '',
                        );
                        launchUrl(
                          emailUri,
                          mode: LaunchMode.externalApplication,
                        );
                      },
                    ),
                    SharedWidgets.horizontalDivider(horPadding: 15, height: 0.5),
                    itemWidget(
                      title: 'Share App',
                      iconPath: AppIcons.icShare,
                      onTap: () {
                        widget.scaffoldKey.currentState?.closeDrawer();
                        AppController.shareApp();
                      },
                    ),
                    SharedWidgets.horizontalDivider(horPadding: 15, height: 0.5),
                    itemWidget(
                      title: 'Rate Us',
                      iconPath: AppIcons.icStar,
                      onTap: () async {
                        InAppReview.instance.openStoreListing(appStoreId: '1551916401');
                      },
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Visibility(
                      visible: Constant.currentUser != null,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(5),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                AppIcons.icSignOut,
                                height: 20,
                              ),
                              const SizedBox(width: 7),
                              SharedWidgets.textSemiBold(
                                text: 'Sign Out',
                                textSize: 18
                              )
                            ],
                          ),
                        ),
                        onTap: () {
                          widget.scaffoldKey.currentState?.closeDrawer();
                          showSignOutBottomSheet();
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SharedWidgets.commonTextButton(
                          title: 'Privacy Notice',
                          titleSize: 12,
                          textDecoration: TextDecoration.underline,
                          textDecorationColor: AppColor.white,
                          titleColor: AppColor.white.withValues(alpha: 0.7),
                          onClick: () {
                            launchUrl(
                              Uri.parse(Constant.getAppDataResponse?.appSettings?.privacyLink ?? ''),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                        ),
                        const SizedBox(width: 5),
                        Container(
                          height: 15,
                          width: 2,
                          color: AppColor.white.withValues(alpha: 0.2),
                        ),
                        const SizedBox(width: 5),
                        SharedWidgets.commonTextButton(
                          title: 'Terms and Conditions',
                          titleSize: 12,
                          textDecoration: TextDecoration.underline,
                          textDecorationColor: AppColor.white,
                          titleColor: AppColor.white.withValues(alpha: 0.7),
                          onClick: () {
                            launchUrl(
                              Uri.parse(Constant.getAppDataResponse?.appSettings?.termsLink ?? ''),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget itemWidget({
    required String title,
    required String iconPath,
    required Function onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 15),
          child: Row(
            children: [
              SvgPicture.asset(
                iconPath,
                height: 35,
                width: 35,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SharedWidgets.textRegular(
                  text: title,
                  textSize: 14,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: AppColor.white,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget buildNameAvatar(String name, {double radius = 20, Color? backgroundColor, TextStyle? textStyle}) {
    final String firstLetter = (name.isNotEmpty) ? name.trim()[0].toUpperCase() : '?';
    return SizedBox(
      height: 48,
      width: 48,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor ?? Colors.blueGrey.shade300,
        child: Text(
          firstLetter,
          style: textStyle ??
            TextStyle(
              fontSize: radius, // Make font size proportional to avatar
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
        ),
      ),
    );
  }

  void showSignOutBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return SignOutBottomSheet();
      },
    );
  }

}
