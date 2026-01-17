import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/ValidationHelper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CompleteProfileBottomSheet extends StatefulWidget {

  const CompleteProfileBottomSheet({
    super.key,
    this.onProfileUpdated,
  });

  final Function()? onProfileUpdated;

  @override
  State<CompleteProfileBottomSheet> createState() => _CompleteProfileBottomSheetState();
}

class _CompleteProfileBottomSheetState extends State<CompleteProfileBottomSheet> {

  final authBloc = getIt.get<AuthBloc>();

  final _formKey = GlobalKey<FormState>();

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();

  late MobileCodeResponse selectCountry;

  bool isApiLoading = false;

  @override
  void initState() {
    super.initState();
    selectCountry = Constant.mobileCodes.firstWhere(
          (element) => element.mobileCode == '91',
      orElse: () => Constant.mobileCodes.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SafeArea(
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
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SharedWidgets.textSemiBold(
                        text: 'Complete Profile',
                        textSize: 20,
                      ),
                      SharedWidgets.circleSvgBtn(
                        icon: AppIcons.icClose,
                        iconHeight: 12,
                        iconPadding: EdgeInsets.all(10),
                        onTap: () {
                          if (!isApiLoading) {
                            Get.back();
                          }
                        },
                      ),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          SharedWidgets.textRegular(
                            text: 'Complete your profile to get the best experience',
                            textColor: AppColor.lightGray.withValues(alpha: 0.5),
                            textSize: 15,
                            maxLine: 4,
                          ),
                          Visibility(
                            visible: (Constant.currentUser?.fullName ?? '').isEmpty,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 15),
                              child: CustomEditBox(
                                textEditingController: nameController,
                                hintText: 'Your Name',
                                onCheckValidation: ({value}) {
                                  return ValidationHelper.checkBlankValidation(context, value!, AppString.errName);
                                },
                                hintTextSize: 16,
                                bgColor: AppColor.white.withValues(alpha: 0.03),
                                borderColor: Colors.transparent,
                              ),
                            ),
                          ),
                          Visibility(
                            visible: (Constant.currentUser?.email ?? '').isEmpty,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 15),
                              child: CustomEditBox(
                                textEditingController: emailController,
                                hintText: 'Email Address',
                                textInputType: TextInputType.emailAddress,
                                hintTextSize: 16,
                                bgColor: AppColor.white.withValues(alpha: 0.03),
                                borderColor: Colors.transparent,
                                onCheckValidation: ({value}) {
                                  return ValidationHelper.checkEmailValidation(context, value!);
                                },
                              ),
                            ),
                          ),
                          Visibility(
                            visible: (Constant.currentUser?.mobileNumber ?? '').isEmpty,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 15),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      AppController.showSelectCountryCodeBottomSheet(
                                        context: context,
                                        selectedCountry: selectCountry,
                                        onSelectCode: ({required selectedCode}) {
                                          selectCountry = selectedCode;
                                        },
                                      );
                                    },
                                    child: Container(
                                      height: 55,
                                      decoration: BoxDecoration(
                                          color: AppColor.white.withValues(alpha: 0.03),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Colors.transparent)
                                      ),
                                      padding: EdgeInsets.symmetric(horizontal: 15),
                                      child: Center(
                                        child: Row(
                                          children: [
                                            SharedWidgets.textRegular(text: '+${selectCountry.mobileCode ?? ' '}'
                                            ),
                                            Icon(
                                              Icons.keyboard_arrow_down,
                                              color: AppColor.white.withValues(alpha: 0.5),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CustomEditBox(
                                      textEditingController: mobileNoController,
                                      hintText: 'Mobile Number',
                                      textInputType: TextInputType.number,
                                      inputFormatter: [FilteringTextInputFormatter.digitsOnly],
                                      hintTextSize: 16,
                                      maxLength: 10,
                                      borderColor: Colors.transparent,
                                      bgColor: AppColor.white.withValues(alpha: 0.03),
                                      onCheckValidation: ({value}) {
                                        return ValidationHelper.checkMobileNoValidation(context, value!);
                                      },
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          BlocConsumer(
                            bloc: authBloc,
                            listener: (context, state) {

                              if (state is EditProfileLoadingState) {
                                isApiLoading = true;
                              } else if (state is EditProfileCompleteState) {
                                if (state.isSuccess) {
                                  Get.back();
                                  SharedWidgets.showSnackBar(messageText: state.msg);
                                  if (widget.onProfileUpdated != null) {
                                    widget.onProfileUpdated!();
                                  }
                                }
                              } else if (state is EditProfileErrorState) {
                                isApiLoading = false;
                              }
                            },
                            builder: (context, state) {
                              return SharedWidgets.commonButton(
                                title: 'Save',
                                isLoadingButton: state is EditProfileLoadingState,
                                onClick: () {
                                  if (_formKey.currentState!.validate()) {
                                    final reqData = EditProfileReq(
                                      userId: Constant.getUserId,
                                      userName: nameController.text.trim(),
                                      email: !(Constant.currentUser?.isEmailVerified ?? false) ? emailController.text.trim() : '',
                                    );
                                    authBloc.add(EditProfileEvent(
                                        reqData: reqData,
                                        currentUserData: Constant.currentUser!
                                    ));
                                  }
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 15),
                        ],
                      ),
                    )
                  )
                ],
              )
            ),
          )
        ),
      ),
    );
  }
}
