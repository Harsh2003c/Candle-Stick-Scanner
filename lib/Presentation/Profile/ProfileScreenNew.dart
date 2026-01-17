import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Presentation/Authentication/SignInScreen.dart';
import 'package:css_flutter/Presentation/Subscription/PurchaseSubscriptionScreen.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_review/in_app_review.dart';

class ProfileScreenNew extends StatefulWidget {
  const ProfileScreenNew({super.key});

  @override
  State<ProfileScreenNew> createState() => _ProfileScreenNewState();
}

class _ProfileScreenNewState extends State<ProfileScreenNew> with AutomaticKeepAliveClientMixin {

  ValueNotifier<bool> vnIsLoggedIn = ValueNotifier(true);

  late StreamSubscription<List<PurchaseDetails>> _sub;

  @override
  void initState() {
    super.initState();
    listenForSubscriptionPurchase();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      top: true,
      bottom: true,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: CustomAppBar(
          bgColor: Colors.transparent,
          title: 'Profile & App Center',
        ),
        body: Padding(
          padding: AppDimensions.appPadding.copyWith(bottom: 0),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // TODO : SignIn / User Details
                ValueListenableBuilder(
                  valueListenable: vnIsLoggedIn,
                  builder: (context, value, child) {
                    return Visibility(
                      visible: Constant.currentUser != null,
                      //TODO : Sign In
                      replacement: Material(
                        color: AppColor.cardBgColor,
                        borderRadius: BorderRadius.circular(5),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(5),
                          onTap: () {
                            Get.to(() => SignInScreen(
                              onSignedUpSuccess: () async {
                                updateUi();
                                await Future.delayed(Duration(milliseconds: 500));
                                SharedWidgets.showSnackBar(messageText: 'Signed In Successfully!');
                                if (Constant.currentUser != null && (
                                    (Constant.currentUser?.fullName ?? '').isEmpty ||
                                        (Constant.currentUser?.email ?? '').isEmpty ||
                                        (Constant.currentUser?.mobileNumber ?? '').isEmpty)) {
                                  AppController.showCompleteProfileBottomSheet(
                                    context: context,
                                    onProfileUpdated: () {
                                      updateUi();
                                    },
                                  );
                                }
                              },
                            ));
                            /*AppController.showLoginBottomSheet(
                              context: context,
                              onSignedUpSuccess: () {
                                updateUi();
                              },
                            );*/
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 18),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5)
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  AppIcons.icProfile,
                                  height: 28,
                                  width: 28,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: SharedWidgets.textMedium(
                                    text: 'Sign In',
                                    textSize: 18,
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: AppColor.gray.withValues(alpha: 0.5),
                                  size: 16,
                                )
                              ],
                            ),
                          ),
                        ),
                      ),

                      // TODO : User Details
                      child: Stack(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                            decoration: BoxDecoration(
                                color: AppColor.cardBgColor,
                                borderRadius: BorderRadius.circular(5)
                            ),
                            child: Row(
                              children: [
                                buildNameAvatar(Constant.currentUser?.fullName ?? ''),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SharedWidgets.textMedium(
                                          text: (Constant.currentUser?.fullName ?? '').isEmpty ? 'Hello User!' : Constant.currentUser?.fullName ?? '',
                                          textSize: 17
                                      ),
                                      Visibility(
                                        visible: (Constant.currentUser?.email ?? '').isNotEmpty,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            SvgPicture.asset(
                                              AppIcons.icMail,
                                            ),
                                            const SizedBox(width: 5),
                                            SharedWidgets.textRegular(
                                              text: Constant.currentUser?.email ?? '',
                                              textSize: 12,
                                            )
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: AppColor.gray.withValues(alpha: 0.5),
                                  size: 16,
                                )
                              ],
                            ),
                          ),
                          Positioned.fill(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(5),
                                  onTap: () {
                                    AppController.showProfileDetailsBottomSheet(
                                      context: context,
                                      onSignOut: () {
                                        updateUi();
                                      },
                                      onDeleteAcc: () {
                                        updateUi();
                                      },
                                      onProfileEdited: () {
                                        Get.back();
                                        updateUi();
                                      },
                                    );
                                  },
                                ),
                              )
                          )
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),

                // TODO : Premium
                ValueListenableBuilder(
                  valueListenable: vnIsLoggedIn,
                  builder: (context, value, child) {
                    return Material(
                      color: AppColor.cardBgColor,
                      borderRadius: BorderRadius.circular(5),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(5),
                        onTap: () {
                          Get.to(() => PurchaseSubscriptionScreen())!.then((value) {
                            vnIsLoggedIn.value = !vnIsLoggedIn.value;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5)
                          ),
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                AppIcons.icStars,
                                height: 36,
                                width: 36,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        SharedWidgets.textMedium(
                                          text: 'Premium',
                                          textSize: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Visibility(
                                          visible: SubscriptionManager.isPurchased && Constant.currentUser != null,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                                color: AppColor.teal,
                                                borderRadius: BorderRadius.circular(10)
                                            ),
                                            child: SharedWidgets.textMedium(
                                                text: 'ACTIVE',
                                                textSize: 10
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                    Visibility(
                                      replacement: SharedWidgets.textRegular(
                                          text: 'Renews on 22 Aug 2026',
                                          textSize: 12,
                                          fontStyle: FontStyle.italic
                                      ),
                                      child: SharedWidgets.textRegular(
                                        text: 'Unlock premium features for a full year',
                                        textSize: 12,
                                        // fontWeight: FontWeight.w300
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: AppColor.gray.withValues(alpha: 0.5),
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),

                // TODO : About, Refer, Rate
                Row(
                  children: [
                    // TODO : About
                    Flexible(
                      child: itemWidget(
                          icon: AppIcons.icInfo,
                          title: 'About',
                          onTap: () {
                            launchUrl(Uri.parse(Constant.getAppDataResponse?.appSettings?.aboutUsLink ?? ''));
                          }
                      ),
                    ),
                    const SizedBox(width: 8),
                    // TODO : Refer
                    Flexible(
                      child: FractionallySizedBox(
                        widthFactor: 0.99999,
                        child: itemWidget(
                            icon: AppIcons.icReferFriend,
                            title: 'Refer',
                            onTap: () {
                              AppController.shareApp();
                            }
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // TODO : Rate us
                    Flexible(
                      child: itemWidget(
                          icon: AppIcons.icRate,
                          title: 'Rate Us',
                          onTap: () {
                            InAppReview.instance.openStoreListing(appStoreId: '1551916401');
                          }
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // TODO : Ventures
                SharedWidgets.textSemiBold(
                    text: 'Our Ventures',
                    textSize: 18
                ),
                const SizedBox(height: 5),

                Container(
                  decoration: BoxDecoration(
                      color: AppColor.cardBgColor,
                      borderRadius: BorderRadius.circular(5)
                  ),
                  child: ListView.separated(
                    itemCount: (Constant.getAppDataResponse?.ventures ?? []).length,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    separatorBuilder: (context, index) => SharedWidgets.horizontalDivider(
                      horPadding: 15,
                      height: 0.5,
                      dividerColor: AppColor.gray.withValues(alpha: 0.5),
                    ),
                    itemBuilder: (context, index) {
                      Ventures? ventureData = Constant.getAppDataResponse?.ventures![index];
                      return Material(
                        color: AppColor.cardBgColor,
                        borderRadius: BorderRadius.circular(5),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(5),
                          onTap: () {
                            launchUrl(Uri.parse(Platform.isAndroid ? ventureData?.androidLink ?? '' : ventureData?.iosLink ?? ''));
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CachedImageView(
                                  height: 55,
                                  width: 60,
                                  imgUrl: '${ApiList.domain}${ventureData?.icon ?? ''}',
                                  loadingWidget: Shimmer.fromColors(
                                    baseColor: AppColor.shimmerBaseColor.withValues(alpha: 0.5),
                                    highlightColor: AppColor.shimmerHighlightColor.withValues(alpha: 0.5),
                                    child: Container(
                                      height: 55,
                                      width: 60,
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(15)
                                      ),
                                    ),
                                  ),
                                  errorWidget: Shimmer.fromColors(
                                    baseColor: AppColor.shimmerBaseColor.withValues(alpha: 0.5),
                                    highlightColor: AppColor.shimmerHighlightColor.withValues(alpha: 0.5),
                                    child: Container(
                                      height: 55,
                                      width: 60,
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(15)
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SharedWidgets.textSemiBold(
                                        text: ventureData?.appName ?? '',
                                        textSize: 17,
                                      ),
                                      SharedWidgets.textRegular(
                                          text: ventureData?.appDescription ?? '',
                                          textSize: 11,
                                          maxLine: 3,
                                          fontWeight: FontWeight.w300
                                      )
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: AppColor.gray.withValues(alpha: 0.5),
                                  size: 16,
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // TODO : Terms, Disclaimer, Contact Us
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SharedWidgets.commonTextButton(
                      title: 'Terms & Conditions',
                      titleColor: AppColor.blue,
                      titleSize: 13,
                      onClick: () {
                        launchUrl(Uri.parse(Constant.getAppDataResponse?.appSettings?.termsLink ?? ''));
                      },
                    ),
                    Visibility(
                      visible: (Constant.getAppDataResponse?.appSettings?.termsLink ?? '').isNotEmpty,
                      child: Row(
                        children: [
                          Container(
                            height: 15,
                            width: 0.3,
                            margin: EdgeInsets.symmetric(horizontal: 3),
                            color: AppColor.gray,
                          ),
                          SharedWidgets.commonTextButton(
                            title: 'Disclaimer',
                            titleColor: AppColor.blue,
                            titleSize: 13,
                            onClick: () {
                              launchUrl(Uri.parse(Constant.getAppDataResponse?.appSettings?.aboutUsLink ?? ''));
                            },
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 15,
                      width: 0.3,
                      margin: EdgeInsets.symmetric(horizontal: 3),
                      color: AppColor.gray,
                    ),
                    SharedWidgets.commonTextButton(
                      title: 'Contact Us',
                      titleColor: AppColor.blue,
                      titleSize: 13,
                      onClick: () {
                        launchUrl(
                          Uri(
                            scheme: 'mailto',
                            path: Constant.getAppDataResponse?.appSettings?.contactUsEmail ?? '',
                          ),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                    ),
                  ],
                ),

                // TODO : Version
                Center(
                  child: SharedWidgets.textRegular(
                      text: 'v${Constant.packageInfo?.version ?? ''}',
                      textColor: AppColor.gray.withValues(alpha: 0.5)
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget itemWidget({
    required String icon,
    required String title,
    required Function onTap,
    double? iconHeight,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(5),
      onTap: () => onTap(),
      child: Container(
        constraints: BoxConstraints(
            maxHeight: 85
        ),
        child: Ink(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
              color: AppColor.cardBgColor,
              borderRadius: BorderRadius.circular(5)
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SvgPicture.asset(
                icon,
                height: iconHeight,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SharedWidgets.textMedium(
                      text: title,
                      textSize: 14,
                      maxLine: 2
                  ),
                  // const SizedBox(width: 12),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: AppColor.gray.withValues(alpha: 0.5),
                    size: 16,
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildNameAvatar(String name, {double radius = 20, Color? backgroundColor, TextStyle? textStyle}) {
    final String firstLetter = (name.isNotEmpty) ? name.trim()[0].toUpperCase() : 'U';

    return Container(
      height: 55,
      width: 55,
      decoration: BoxDecoration(
          color: AppColor.black,
          borderRadius: BorderRadius.circular(12)
      ),
      child: Center(
        child: SharedWidgets.textSemiBold(
            text: firstLetter,
            textSize: 26
        ),
      ),
    );
  }

  void listenForSubscriptionPurchase() {
    _sub = SubscriptionManager().purchaseUpdates.listen((purchaseList) {
      for (final purchase in purchaseList) {
        if (purchase.status == PurchaseStatus.purchased || purchase.status == PurchaseStatus.restored) {
          printLog(tag: "IAP", msg: "Purchase Successful");
        } else if (purchase.status == PurchaseStatus.error || purchase.status == PurchaseStatus.canceled) {
          // Handle error case (optional)
          printLog(tag: "IAP", msg: "Purchase failed: ${purchase.error}");
        } else if (purchase.status == PurchaseStatus.pending) {
          // Pending → maybe show a loading indicator
          printLog(tag: "IAP", msg: "Purchase pending...");
        }
      }
      updateUi();
    });
    Constant.subscriptionChangesEvent.subscribe((args) {
      updateUi();
    });
  }

  void updateUi() {
    vnIsLoggedIn.value = !vnIsLoggedIn.value;
  }

  @override
  bool get wantKeepAlive => true;

}
