import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/ValidationHelper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignInBottomSheet extends StatefulWidget {

  const SignInBottomSheet({
    super.key,
    this.onOtpVerified,
    this.onSignedUpSuccess,
    this.isFromSubscriptionPurchase = false,
  });

  final Function()? onOtpVerified;
  final Function()? onSignedUpSuccess;
  final bool isFromSubscriptionPurchase;

  @override
  State<SignInBottomSheet> createState() => _SignInBottomSheetState();
}

class _SignInBottomSheetState extends State<SignInBottomSheet> {

  final authBloc = getIt.get<AuthBloc>();

  final _formKey = GlobalKey<FormState>();

  late MobileCodeResponse selectCountry;

  ValueNotifier<bool> vnIsLoginWithMobileNo = ValueNotifier<bool>(true);

  TextEditingController mobileNoController = TextEditingController();
  TextEditingController emailController = TextEditingController();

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
    return GestureDetector(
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
                  children: [
                    SharedWidgets.textSemiBold(
                      text: 'Sign In',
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
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 15),
                        ValueListenableBuilder(
                          valueListenable: vnIsLoginWithMobileNo,
                          builder: (context, value, child) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SharedWidgets.textRegular(
                                  text: 'Sign in with your ${value ? 'mobile' : 'email'}.',
                                  textSize: 17,
                                  textColor: AppColor.lightGray.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 15),
                                Visibility(
                                  visible: vnIsLoginWithMobileNo.value,
                                  replacement: CustomEditBox(
                                    textEditingController: emailController,
                                    hintText: 'Email Address',
                                    inputFormatter: [],
                                    onCheckValidation: ({value}) {
                                      return ValidationHelper.checkEmailValidation(context, value!);
                                    },
                                    hintTextSize: 16,
                                    borderColor: Colors.transparent,
                                    bgColor: AppColor.white.withValues(alpha: 0.03),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SharedWidgets.genericDropDown<MobileCodeResponse>(
                                        width: Get.width * 0.25,
                                        itemList: Constant.mobileCodes,
                                        selectedItem: selectCountry,
                                        getLabel: (item) => '${item.countryCode} - ${item.mobileCode}',
                                        selectedItemTextStyle: SharedWidgets.textStyleRegular().copyWith(
                                            color: AppColor.lightGray.withValues(alpha: 0.7),
                                            fontSize: 16
                                        ),
                                        iconSize: 25,
                                        backGroundColor: AppColor.white.withValues(alpha: 0.03),
                                        borderColor: Colors.transparent,
                                        iconPadding: EdgeInsets.only(right: 5),
                                        onSelectItem: ({selected}) {
                                          selectCountry = selected!;
                                          printLog(tag: 'selected', msg: '$selected');
                                        },
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: CustomEditBox(
                                          textEditingController: mobileNoController,
                                          hintText: 'Mobile',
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
                                const SizedBox(height: 10),
                                Center(
                                  child: SharedWidgets.commonTextButton(
                                    title: vnIsLoginWithMobileNo.value ? 'Login via Email ID' : 'Login via Mobile No',
                                    titleColor: AppColor.primaryColor,
                                    titleSize: 17,
                                    fontWeight: FontWeight.w400,
                                    onClick: () {
                                      vnIsLoginWithMobileNo.value = !vnIsLoginWithMobileNo.value;
                                      mobileNoController.clear();
                                      emailController.clear();
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 10),

                        BlocConsumer(
                          bloc: authBloc,
                          listener: (context, state) {
                            if (state is SendOtpCompleteState) {
                              AppController.showVerifyOtpBottomSheet(
                                context: context,
                                isEmailVerification: !vnIsLoginWithMobileNo.value,
                                isFromSubscriptionPurchase: widget.isFromSubscriptionPurchase,
                                codeSentTo: vnIsLoginWithMobileNo.value
                                    ? '+${selectCountry.mobileCode} ${mobileNoController.text}'
                                    : emailController.text.trim(),
                                resendInMinutes: state.sendOtpResponse.validDurationMinutes ?? 1,
                                onOtpVerified: widget.onOtpVerified,
                                onSignedUpSuccess: widget.onSignedUpSuccess,
                              );
                            }
                          },
                          builder: (context, state) {
                            return SharedWidgets.commonButton(
                              title: 'Send Code',
                              isLoadingButton: state is SendOtpLoadingState,
                              onClick: () {
                                if (_formKey.currentState!.validate()) {
                                  authBloc.add(SendOtpEvent(
                                    identifier: vnIsLoginWithMobileNo.value
                                        ? '${selectCountry.mobileCode} ${mobileNoController.text}'
                                        : emailController.text.trim(), // To remove '+' from mobile code
                                  ));
                                }
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 25),
                        Row(
                          children: [
                            Expanded(child: SharedWidgets.horizontalDivider()),
                            const SizedBox(width: 10),
                            SharedWidgets.textRegular(
                              text: 'Continue with',
                              textSize: 15,
                              textColor: AppColor.lightGray.withValues(alpha: 0.4),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: SharedWidgets.horizontalDivider()),
                          ],
                        ),
                        const SizedBox(height: 15),
                        BlocConsumer(
                          bloc: authBloc,
                          listener: (context, state) {
                            if (state is SocialSignInLoadingState) {
                              isApiLoading = true;
                              SharedWidgets.openProgressDialog(context: context);
                            }
                            else if (state is SocialSignInCompleteState) {
                              if (state.isSocialSignUp) {
                                isApiLoading = false;
                                Get.back();
                                Get.back();
                                SharedWidgets.showSnackBar(messageText: 'Signed In Successfully!');

                                if (widget.onOtpVerified != null) {
                                  widget.onOtpVerified!();
                                } else if (widget.onSignedUpSuccess != null) {
                                  widget.onSignedUpSuccess!();
                                }
                                else {
                                  if (Constant.currentUser != null && ((Constant.currentUser?.fullName ?? '').isEmpty || (Constant.currentUser?.email ?? '').isEmpty)) {
                                    AppController.showCompleteProfileBottomSheet(context: context);
                                  }
                                }
                              }
                            }
                            if (state is SocialSignInErrorState) {
                              isApiLoading = false;

                              Get.back();
                              SharedWidgets.showSnackBar(messageText: state.error, isError: true);
                            }
                          },
                          builder: (context, state) {
                            return Row(
                              children: [
                                Expanded(
                                    child: SharedWidgets.commonButton(
                                      title: 'Google',
                                      prefixSvgIcon: AppIcons.icGoogle,
                                      buttonColor: Colors.transparent,
                                      textSize: 18,
                                      onClick: () async {
                                        if (Get.isSnackbarOpen) {
                                          Get.closeCurrentSnackbar();
                                        }
                                        authBloc.add(SocialSignInEvent(
                                          provider: 'google',
                                        ));
                                      },
                                    )
                                ),
                                Visibility(
                                  visible: Platform.isIOS,
                                  child: Expanded(
                                      child: SharedWidgets.commonButton(
                                        title: 'Apple',
                                        prefixSvgIcon: AppIcons.icApple,
                                        buttonColor: Colors.transparent,
                                        textSize: 18,
                                        onClick: () async {
                                          if (Get.isSnackbarOpen) {
                                            Get.closeCurrentSnackbar();
                                          }
                                          authBloc.add(SocialSignInEvent(
                                            provider: 'apple',
                                          ));
                                        },
                                      )
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 5),
                        Center(
                          child: SharedWidgets.commonTextButton(
                            title: 'Don\'t have an account? Sign Up',
                            titleSize: 17,
                            onClick: () {
                              Get.back();
                              AppController.showSignUpBottomSheet(
                                context: context,
                                isFromSubscriptionPurchase: widget.isFromSubscriptionPurchase,
                                onOtpVerified: widget.onOtpVerified,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
