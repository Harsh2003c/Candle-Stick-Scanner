import 'package:css_flutter/Presentation/Subscription/PurchaseSubscriptionScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class RewardAdConfirmationBottomSheet extends StatefulWidget {

  const RewardAdConfirmationBottomSheet({
    super.key,
    required this.name,
    this.title,
    required this.onRewardEarned,
    this.isCandle = false,
    this.isFromNotification = false,
  });

  final bool isCandle;
  final bool isFromNotification;
  final String name;
  final String? title;
  final Function() onRewardEarned;

  @override
  State<RewardAdConfirmationBottomSheet> createState() => _RewardAdConfirmationBottomSheetState();
}

class _RewardAdConfirmationBottomSheetState extends State<RewardAdConfirmationBottomSheet> {

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        // padding: AppDimensions.appPadding.copyWith(bottom: MediaQuery.of(context).viewInsets.bottom),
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadiusGeometry.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  child: Image.asset(
                    AppImages.unlockFeatureImg,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: SharedWidgets.circleSvgBtn(
                    icon: AppIcons.icClose,
                    iconHeight: 12,
                    iconPadding: EdgeInsets.all(10),
                    onTap: () {
                      Get.back();
                    },
                  ),
                )
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: AppDimensions.appPadding.copyWith(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Column(
                children: [
                  SharedWidgets.textSemiBold(
                    text: widget.isFromNotification
                        ? 'Free alert limit ${Constant.maxNotificationLimit} reached.'
                        : 'Want to Unlock ${widget.name} ${widget.isCandle ? "Candlestick" : "Scanner"}?',
                    textSize: 20,
                    maxLine: 5,
                    align: TextAlign.center
                  ),
                  const SizedBox(height: 10),
                  Visibility(
                    visible: widget.isFromNotification,
                    child: SharedWidgets.textRegular(
                      text: 'Upgrade to Premium for unlimited alerts, faster notifications & smarter trading!',
                      textSize: 16,
                      maxLine: 6,
                      align: TextAlign.center,
                    )
                  ),
                  Visibility(
                    visible: !widget.isFromNotification,
                    child: Visibility(
                      visible: widget.isCandle,
                      replacement: SharedWidgets.textRegular(
                        text: 'Watch an ad to unlock a detailed explanation and live ${widget.name} Scanner,',
                        textSize: 16,
                        maxLine: 6,
                        align: TextAlign.center,
                      ),
                      child: SharedWidgets.textRegular(
                        text: 'Watch an ad to unlock detailed explanation and live scanner for the ${widget.name} Pattern.',
                        textSize: 16,
                        maxLine: 6,
                        align: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Visibility(
                        visible: !widget.isFromNotification,
                        replacement: Expanded(
                            child: SharedWidgets.commonButton(
                              title: 'Get Premium',
                              onClick: () {
                                Get.back();
                                Get.to(() => PurchaseSubscriptionScreen());
                              },
                            )
                        ),
                        child: Expanded(
                            child: SharedWidgets.commonButton(
                              title: 'Get Premium',
                              buttonColor: Colors.transparent,
                              titleColor: AppColor.primaryColor,
                              onClick: () {
                                Get.back();
                                Get.to(() => PurchaseSubscriptionScreen());
                              },
                            )
                        ),
                      ),
                      const SizedBox(width: 10),
                      Visibility(
                        visible: !widget.isFromNotification,
                        child: Expanded(
                            child: SharedWidgets.commonButton(
                              title: 'Watch Ads',
                              suffixSvgIcon: AppIcons.icPlay,
                              onClick: () {
                                Get.back();
                                getIt<AdService>().showRewardAd(
                                    onRewardEarned: () {
                                      widget.onRewardEarned();
                                    }
                                );
                              },
                            )
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            )
          ],
        ),
      )
    );
  }
}
