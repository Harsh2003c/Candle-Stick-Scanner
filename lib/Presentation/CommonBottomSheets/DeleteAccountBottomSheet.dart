import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DeleteAccountBottomSheet extends StatefulWidget {
  const DeleteAccountBottomSheet({super.key});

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
                  text: 'Delete Account',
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
                text: 'Your account and all related information will be permanently deleted.',
                textSize: 17,
                textColor: AppColor.lightGray.withValues(alpha: 0.5),
                maxLine: 3
            ),
            const SizedBox(height: 25),

            BlocConsumer(
              bloc: authBloc,
              listener: (context, state) {
                if (state is DeleteAccountCompleteState) {
                  Get.back();
                  Get.back();
                  SharedWidgets.showSnackBar(messageText: state.msg);
                }
              },
              builder: (context, state) {
                return SharedWidgets.commonButton(
                  title: 'Yes, Delete',
                  isLoadingButton: state is DeleteAccountLoadingState,
                  onClick: () {
                    authBloc.add(DeleteAccountEvent(userId: Constant.getUserId));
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
            const SizedBox(height: 20),
          ],
        ),
      )
    );
  }
}
