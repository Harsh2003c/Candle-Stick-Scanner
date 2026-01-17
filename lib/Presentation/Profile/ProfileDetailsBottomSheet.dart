import 'package:css_flutter/Utils/InjectPackageName.dart';

class ProfileDetailsBottomSheet extends StatefulWidget {

  const ProfileDetailsBottomSheet({
    super.key,
    this.onSignOut,
    this.onDeleteAcc,
    this.onProfileEdited,
  });

  final Function()? onSignOut;
  final Function()? onDeleteAcc;
  final Function()? onProfileEdited;

  @override
  State<ProfileDetailsBottomSheet> createState() => _ProfileDetailsBottomSheetState();
}

class _ProfileDetailsBottomSheetState extends State<ProfileDetailsBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        padding: AppDimensions.appPadding.copyWith(bottom: MediaQuery.of(context).viewInsets.bottom),
        decoration: BoxDecoration(
          color: AppColor.cardBgColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SharedWidgets.circleSvgBtn(
                      icon: AppIcons.icBackArrow,
                      iconPadding: EdgeInsets.all(10),
                      iconHeight: 15,
                      onTap: () {
                        Get.back();
                      },
                    ),
                    const SizedBox(width: 10),
                    SharedWidgets.textMedium(
                      text: 'Profile',
                      textSize: 17
                    )
                  ],
                ),
                InkWell(
                  onTap: () {
                    AppController.showEditProfileBottomSheet(
                      context: context,
                      onProfileEdited: () {
                        if (widget.onProfileEdited != null) widget.onProfileEdited!();
                      },
                    );
                  },
                  child: Row(
                    children: [
                      SharedWidgets.textRegular(
                        text: 'Edit',
                        textSize: 13,
                        textColor: AppColor.primaryColor
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        Icons.edit_outlined,
                        color: AppColor.primaryColor,
                        size: 18,
                      )
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            buildNameAvatar(Constant.currentUser?.fullName ?? ''),
            const SizedBox(height: 5),
            SharedWidgets.textSemiBold(
              text: (Constant.currentUser?.fullName ?? '').isEmpty ? 'Hello User!' : Constant.currentUser?.fullName ?? '',
              textSize: 20
            ),
            Visibility(
              visible: (Constant.currentUser?.email ?? '').isNotEmpty,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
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
            ),
            Visibility(
              visible: (Constant.currentUser?.mobileNumber ?? '').isNotEmpty,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    AppIcons.icPhone2,
                  ),
                  const SizedBox(width: 5),
                  SharedWidgets.textRegular(
                    text: '${Constant.currentUser?.mobileCode ?? ''} ${Constant.currentUser?.mobileNumber ?? ''}',
                    textSize: 12,
                  )
                ],
              ),
            ),
            const SizedBox(height: 30),

            SharedWidgets.commonButton(
              height: 50,
              title: 'Sign Out',
              titleColor: AppColor.red,
              buttonColor: AppColor.cardBgColor,
              isBorderButton: true,
              borderRadius: 35,
              borderColor: AppColor.red,
              // borderWidth: 0.6,
              onClick: () {
                AppController.showSignOutBottomSheet(
                  context: context,
                  onSignOut: () {
                    if (widget.onSignOut != null) widget.onSignOut!();
                    Get.back();
                  },
                );
              },
            ),
            const SizedBox(height: 10),
            SharedWidgets.commonButton(
              height: 50,
              title: 'Delete Account',
              titleColor: AppColor.red,
              buttonColor: AppColor.cardBgColor,
              borderRadius: 35,
              // borderWidth: 0.6,
              onClick: () {
                AppController.showDeleteAccBottomSheet(
                  context: context,
                  onDeleteAcc: widget.onDeleteAcc,
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget buildNameAvatar(String name, {double radius = 20, Color? backgroundColor, TextStyle? textStyle}) {
    final String firstLetter = (name.isNotEmpty) ? name.trim()[0].toUpperCase() : 'U';

    return Container(
      height: 70,
      width: 70,
      decoration: BoxDecoration(
        color: AppColor.black,
        shape: BoxShape.circle
        // borderRadius: BorderRadius.circular(12)
      ),
      child: Center(
        child: SharedWidgets.textSemiBold(
            text: firstLetter,
            textSize: 26
        ),
      ),
    );
  }

}
