import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:css_flutter/Presentation/Authentication/SignInScreen.dart';
import 'package:css_flutter/Presentation/CustomWidgets/ShinyButton.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:intl/intl.dart';

class PurchaseSubscriptionScreen extends StatefulWidget {
  const PurchaseSubscriptionScreen({super.key});

  @override
  State<PurchaseSubscriptionScreen> createState() => _PurchaseSubscriptionScreenState();
}

class _PurchaseSubscriptionScreenState extends State<PurchaseSubscriptionScreen> {

  ValueNotifier<bool> vnUpdateUi = ValueNotifier(false);
  late StreamSubscription<List<PurchaseDetails>> _sub;

  @override
  void initState() {
    super.initState();
    _sub = SubscriptionManager().purchaseUpdates.listen((event) {
      vnUpdateUi.value = !vnUpdateUi.value;
      /*if (SubscriptionManager.isPurchased) {
        SharedWidgets.showSnackBar(
          messageText: "You're a Premium User Now!",
        );
      }*/
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        appBar: CustomAppBar(
          elevation: 0,
          bgColor: Colors.transparent,
          backBtnIcon: AppIcons.icClose,
          appBarHeight: 200,
          backBtnPadding: EdgeInsets.only(left: 15, top: 20),
        ),
        bottomNavigationBar: bottomButtons(),
        body: ValueListenableBuilder(
          valueListenable: vnUpdateUi,
          builder: (context, value, child) {
            return SizedBox(
              height: Get.height,
              child: Stack(
                children: [
                  Image.asset(
                      height: Get.height * 0.3,
                      width: Get.width,
                      fit: BoxFit.cover,
                      'assets/images/subscription_bg.png'
                  ),
                  Positioned(
                      top: Get.height * 0.14,
                      left: 0,
                      right: 0,
                      height: Get.height,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 15),
                        child: Column(
                          children: [
                            SharedWidgets.textSemiBold(
                              text: SubscriptionManager.isPurchased && Constant.currentUser != null
                                  ? 'Premium Plan Active'
                                  : 'Upgrade to Premium!',
                              textSize: 26,
                            ),
                            const SizedBox(height: 3),
                            Visibility(
                              visible: !SubscriptionManager.isPurchased,
                              child: SharedWidgets.textRegular(
                                  text: 'Unlock advanced candlestick analysis and real-time pattern alerts for smarter trading decisions',
                                  textSize: 14,
                                  maxLine: 4,
                                  align: TextAlign.center
                              ),
                            ),
                            const SizedBox(height: 10),
                            Visibility(
                              visible: (SubscriptionManager().subscriptionProduct?.price ?? '').isNotEmpty,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SharedWidgets.textSemiBold(
                                      text: '${SubscriptionManager().subscriptionProduct?.price ?? ''}/',
                                      textSize: 32,
                                      textColor: AppColor.gold
                                  ),
                                  SharedWidgets.textRegular(
                                      text: 'Year',
                                      textColor: AppColor.gold
                                  )
                                ],
                              ),
                            ),
                            SharedWidgets.horizontalDivider(
                              verPadding: 8,
                              dividerColor: Colors.grey[800],
                            ),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.only(top: 10, left: 10, right: 10),
                              itemCount: (Constant.subscriptionPlanDetails?.description ?? []).length,
                              separatorBuilder: (context, index) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Icon(
                                        Icons.check,
                                        color: AppColor.candleGreen,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        Constant.subscriptionPlanDetails?.description?[index] ?? '',
                                        style: SharedWidgets.textStyleRegular(
                                          textSize: 17,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      )
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget itemLayout({required String title}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check,
          color: AppColor.white.withValues(alpha: 0.5),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: SharedWidgets.textStyleRegular(
              textSize: 17,
              textColor: AppColor.white.withValues(alpha: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget bottomButtons() {
    return ValueListenableBuilder(
      valueListenable: vnUpdateUi,
      builder: (context, value, child) {
        return Padding(
          padding: AppDimensions.appPadding.copyWith(bottom: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Visibility(
                visible: SubscriptionManager.isPurchased && Constant.currentUser != null,
                replacement: SizedBox(
                  width: Get.width,
                  child: ShinyButton(
                    label: 'UPGRADE',
                    textColor: AppColor.black,
                    textStyle: SharedWidgets.textStyleSemiBold(textColor: AppColor.black),
                    backgroundColor: AppColor.gold,
                    onPressed: () {
                      // Constant.isAdBlocked = true;
                      // Constant.subscriptionChangesEvent.broadcast(eventValue.Value(Random().nextInt(900000) + 100000));
                      // return;
                      if (Constant.currentUser == null) {
                        Get.to(() => SignInScreen(
                          onSignedUpSuccess: () {
                            if (Constant.currentUser != null) {
                              if (!SubscriptionManager.isPurchased) {
                                SubscriptionManager().buySubscription();
                              }
                              vnUpdateUi.value = !vnUpdateUi.value;
                            } else {
                            }
                          },
                        ));
                        /*AppController.showLoginBottomSheet(
                          context: context,
                          isFromSubscriptionPurchase: true,
                          onOtpVerified: () {
                            // printLog(tag: "", msg: "onOtpVerified");
                            if (Constant.currentUser != null && ((Constant.currentUser?.fullName ?? '').isEmpty || (Constant.currentUser?.email ?? '').isEmpty)) {
                              AppController.showCompleteProfileBottomSheet(
                                context: context,
                                onProfileUpdated: () {
                                  SubscriptionManager().buySubscription();
                                },
                              );
                            } else {
                              SubscriptionManager().buySubscription();
                            }
                          },
                        );*/
                      } else {
                        SubscriptionManager().buySubscription();
                      }
                    },
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      border: Border.all(color: AppColor.gold),
                      borderRadius: BorderRadius.circular(10)
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SharedWidgets.textMedium(
                              text: 'Next Annual Payment'
                          ),
                          SharedWidgets.textRegular(
                            text: '${SubscriptionManager().subscriptionProduct?.price ?? ''}/Year',
                            textSize: 12,
                          )
                        ],
                      ),
                      SharedWidgets.textSemiBold(
                        text: getPlanExpiryDate(),
                      )
                    ],
                  ),
                ),
                /*child: SharedWidgets.commonButton(
                  title: 'Subscribe',
                  onClick: () {
                    // Constant.isAdBlocked = true;
                    // Constant.subscriptionChangesEvent.broadcast(eventValue.Value(Random().nextInt(900000) + 100000));
                    // return;
                    if (Constant.currentUser == null) {
                      AppController.showLoginBottomSheet(
                        context: context,
                        isFromSubscriptionPurchase: true,
                        onOtpVerified: () {
                          // printLog(tag: "", msg: "onOtpVerified");
                          if (Constant.currentUser != null && ((Constant.currentUser?.fullName ?? '').isEmpty || (Constant.currentUser?.email ?? '').isEmpty)) {
                            AppController.showCompleteProfileBottomSheet(
                              context: context,
                              onProfileUpdated: () {
                                SubscriptionManager().buySubscription();
                              },
                            );
                          } else {
                            SubscriptionManager().buySubscription();
                          }
                        },
                      );
                    } else {
                      SubscriptionManager().buySubscription();
                    }
                  },
                ),*/
              ),
              const SizedBox(height: 10),
              Visibility(
                visible: Constant.currentUser != null && SubscriptionManager.isPurchased,
                child: SharedWidgets.commonButton(
                  title: 'Cancel Subscription?',
                  buttonColor: Colors.transparent,
                  titleColor: AppColor.gold,
                  textSize: 15,
                  onClick: () {
                    if (Platform.isAndroid) {
                      launchUrl(Uri.parse("https://play.google.com/store/account/subscriptions"));
                    } else {
                      launchUrl(Uri.parse("https://apps.apple.com/account/subscriptions"));
                    }
                  },
                ),
              ),
              Visibility(
                visible: Constant.currentUser == null,
                child: SharedWidgets.commonButton(
                  title: 'Already have Subscription?',
                  buttonColor: Colors.transparent,
                  titleColor: AppColor.gold,
                  textSize: 15,
                  onClick: () async {
                    // await SubscriptionManager().restore();
                    // return;

                    Get.to(() => SignInScreen(
                      onSignedUpSuccess: () {
                        if (Constant.currentUser != null && (
                            (Constant.currentUser?.fullName ?? '').isEmpty ||
                                (Constant.currentUser?.email ?? '').isEmpty ||
                                (Constant.currentUser?.mobileNumber ?? '').isEmpty)) {
                          AppController.showCompleteProfileBottomSheet(
                            context: context,
                            onProfileUpdated: () {
                              SubscriptionManager().restore();
                            },
                          );
                        }
                      },
                    ));

                    /*if (Constant.currentUser == null) {
                      AppController.showLoginBottomSheet(
                        context: context,
                        isFromSubscriptionPurchase: true,
                        onOtpVerified: () {
                          SubscriptionManager().restore();
                        },
                      );
                    } else {
                      SubscriptionManager().restore();
                    }*/
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String getPlanExpiryDate() {
    try {
      if (SubscriptionManager().purchaseDetails?.transactionDate == null) {
        return '';
      }
      DateTime purchaseDate;
      var localData = jsonDecode(SubscriptionManager().purchaseDetails?.verificationData.localVerificationData ?? '');
      if (Platform.isIOS && (localData['purchaseDate'] ?? '').toString().isNotEmpty) {
        purchaseDate = DateTime.fromMillisecondsSinceEpoch(localData['purchaseDate']);
      }
      else {
        purchaseDate = DateTime.fromMillisecondsSinceEpoch((localData['purchaseTime'] ?? ''));
      }
      printLog(tag: "duration", msg: "${Constant.subscriptionPlanDetails?.duration}");
      final expiryDate = purchaseDate.add(Duration(days: (Constant.subscriptionPlanDetails?.duration ?? 30).toInt()));
      return DateFormat('dd MMM’yy').format(expiryDate);
    } catch (e) {
      return '';
    }
  }

}
