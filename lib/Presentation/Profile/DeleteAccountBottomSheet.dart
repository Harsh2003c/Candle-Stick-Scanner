import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DeleteAccountBottomSheet extends StatefulWidget {

  const DeleteAccountBottomSheet({
    super.key,
    this.onDeleteAcc,
  });

  final Function()? onDeleteAcc;

  @override
  State<DeleteAccountBottomSheet> createState() => _DeleteAccountBottomSheetState();
}

class _DeleteAccountBottomSheetState extends State<DeleteAccountBottomSheet> {

  final authBloc = getIt.get<AuthBloc>();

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
                    color: AppColor.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    AppIcons.icDelete,
                    height: 30,
                    width: 30,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: 250,
                  child: SharedWidgets.textSemiBold(
                    text: 'Are you sure you want to delete your account?',
                    textSize: 20,
                    maxLine: 4,
                    align: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 10),
                SharedWidgets.textRegular(
                  text: 'By deleting your account you will lose your data.',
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
                      child: BlocConsumer(
                        bloc: authBloc,
                        listener: (context, state) {
                          if (state is DeleteAccountCompleteState) {
                            Get.back();
                            Get.back();
                            SharedWidgets.showSnackBar(messageText: state.msg);
                            if (widget.onDeleteAcc != null) widget.onDeleteAcc!();
                          }
                        },
                        builder: (context, state) {
                          return SharedWidgets.commonButton(
                            title: 'Yes, Delete',
                            isLoadingButton: state is DeleteAccountLoadingState,
                            onClick: () {
                              authBloc.add(DeleteAccountEvent(userId: Constant.currentUser?.userId ?? ''));
                            },
                          );
                        },
                      ),
                    )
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
