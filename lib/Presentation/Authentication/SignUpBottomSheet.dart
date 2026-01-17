import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:css_flutter/Utils/ValidationHelper.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpBottomSheet extends StatefulWidget {

  const SignUpBottomSheet({
    super.key,
    this.onOtpVerified,
    this.isFromSubscriptionPurchase = false,
  });

  final Function()? onOtpVerified;
  final bool isFromSubscriptionPurchase;

  @override
  State<SignUpBottomSheet> createState() => _SignUpBottomSheetState();
}

class _SignUpBottomSheetState extends State<SignUpBottomSheet> {

  final authBloc = getIt.get<AuthBloc>();

  final _formKey = GlobalKey<FormState>();
  ValueNotifier<bool> vnTermsAndConditions = ValueNotifier<bool>(false);

  TextEditingController fullNameController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  late MobileCodeResponse selectCountry;

  int otpAttempts = 0;

  bool isApiLoading = false;
  bool isMaxAttemptsReached = false;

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
      child: PopScope(
        canPop: !isApiLoading,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && !isApiLoading) {
            Get.back();
          }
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
                        text: 'Sign Up',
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
                  const SizedBox(height: 5),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          SharedWidgets.textRegular(
                              text: 'Create your account to access exclusive insights!',
                              textSize: 17,
                              textColor: AppColor.lightGray.withValues(alpha: 0.5),
                              maxLine: 3
                          ),
                          const SizedBox(height: 25),
                          CustomEditBox(
                            textEditingController: fullNameController,
                            textCapitalization: TextCapitalization.words,
                            hintText: 'Full Name',
                            inputFormatter: [],
                            onCheckValidation: ({value}) {
                              return ValidationHelper.checkBlankValidation(
                                  context,
                                  value!,
                                  AppString.errName
                              );
                            },
                            hintTextSize: 16,
                            borderColor: Colors.transparent,
                            bgColor: AppColor.white.withValues(alpha: 0.03),
                          ),
                          const SizedBox(height: 20),
                          Row(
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
                          const SizedBox(height: 20),
                          CustomEditBox(
                            textEditingController: emailController,
                            hintText: 'Email ID',
                            inputFormatter: [],
                            onCheckValidation: ({value}) {
                              return ValidationHelper.checkEmailValidation(context, value!);
                            },
                            hintTextSize: 16,
                            borderColor: Colors.transparent,
                            bgColor: AppColor.white.withValues(alpha: 0.03),
                          ),
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              ValueListenableBuilder(
                                valueListenable: vnTermsAndConditions,
                                builder: (context, value, child) => Theme(
                                  data: ThemeData(unselectedWidgetColor: AppColor.textGray),
                                  child: Checkbox(
                                    visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                                    value: vnTermsAndConditions.value,
                                    activeColor: AppColor.primaryColor,
                                    hoverColor: AppColor.textGray,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(AppDimensions.checkBoxRadius)
                                    ),
                                    onChanged: (value) {
                                      vnTermsAndConditions.value = value ?? false;
                                    },
                                  ),
                                ),
                              ),
                              RichText(text: TextSpan(
                                  text: 'I agree to the ',
                                  style: SharedWidgets.textStyleSemiBold().copyWith(
                                    fontSize: 16,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Terms & Conditions',
                                      style: SharedWidgets.textStyleSemiBold().copyWith(
                                          color: AppColor.primaryColor,
                                          fontSize: 16,
                                          decoration: TextDecoration.underline,
                                          decorationColor: AppColor.primaryColor
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {

                                        },
                                    ),
                                  ]
                              ))
                            ],
                          ),
                          const SizedBox(height: 50),
                          BlocConsumer(
                            bloc: authBloc,
                            listener: (context, state) {
                              printLog(tag: 'state.runtimeType', msg: state.runtimeType.toString());
                              if (state is SendOtpCompleteState) {
                                isApiLoading = false;
                                otpAttempts++;
                                isMaxAttemptsReached = otpAttempts >= (state.sendOtpResponse.allowedAttempts ?? 0);
                                if (isMaxAttemptsReached) {
                                  SharedPref.savePreferenceValue(Constant.keyLastOtpSentOn, DateTime.now().toIso8601String());
                                }
                                AppController.showVerifyOtpBottomSheet(
                                  context: context,
                                  signUpData: state.signUpData,
                                  isEmailVerification: true,
                                  codeSentTo: emailController.text.trim(),
                                  onOtpVerified: widget.onOtpVerified,
                                  isFromSubscriptionPurchase: widget.isFromSubscriptionPurchase,
                                  resendInMinutes: state.sendOtpResponse.validDurationMinutes ?? 1,
                                );
                              }
                              if (state is SignUpLoadingState) {
                                isApiLoading = true;
                              }
                              if (state is SignUpCompleteState) {
                                if (state.isSocialSignUp == false) {
                                  canSendOtp().then((value) {
                                    isMaxAttemptsReached = !value;
                                    if (isMaxAttemptsReached) {
                                      SharedWidgets.showSnackBar(messageText: AppString.maxOtpAttemptsError, isError: true);
                                    } else {
                                      authBloc.add(SendOtpEvent(
                                        identifier: emailController.text.trim(), // To remove '+' from mobile code
                                        signUpData: state.signUpResponse
                                      ));
                                    }
                                  });
                                }
                              }
                            },
                            builder: (context, state) {
                              return ValueListenableBuilder(
                                valueListenable: vnTermsAndConditions,
                                builder: (context, value, child) {
                                  return SharedWidgets.commonButton(
                                    title: 'Register',
                                    isLoadingButton: state is SignUpLoadingState || state is SendOtpLoadingState,
                                    buttonColor: value ? AppColor.primaryColor : AppColor.textGray.withValues(alpha: 0.7),
                                    onClick: () {
                                      // printLog(tag: 'Constant.clientToken', msg: Constant.clientToken);
                                      if (vnTermsAndConditions.value == false) {
                                        return;
                                      }
                                      if (_formKey.currentState!.validate()) {
                                        /*AppController.showVerifyOtpBottomSheet(
                                          context: context,
                                          isEmailVerification: true,
                                          codeSentTo: emailController.text.trim(),
                                        );*/
                                        authBloc.add(SignUpEvent(reqData: SignUpReq(
                                          fullName: fullNameController.text.trim(),
                                          email: emailController.text.trim(),
                                          mobileCode: (selectCountry.mobileCode ?? '').trim(),
                                          mobileNumber: mobileNoController.text.trim(),
                                          fcmToken: Constant.fcmToken,
                                          deviceId: Constant.deviceUniqueId,
                                          ipAddress: Constant.deviceIpAddress,
                                          deviceOs: Constant.devicePlatform,
                                          appVersion: Constant.packageInfo?.version ?? "1.0.0",
                                        )));
                                      }
                                    },
                                  );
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
                              if (state is SocialSignUpLoadingState) {
                                isApiLoading = true;
                                SharedWidgets.openProgressDialog(context: context);
                              }
                              else if (state is SignUpCompleteState) {
                                if (state.isSocialSignUp) {
                                  isApiLoading = false;
                                  Get.back();
                                  Get.back();
                                  SharedWidgets.showSnackBar(messageText: 'Signed Up Successfully!');

                                  if (widget.onOtpVerified != null) {
                                    widget.onOtpVerified!();
                                  } else {
                                    if (Constant.currentUser != null && ((Constant.currentUser?.fullName ?? '').isEmpty || (Constant.currentUser?.email ?? '').isEmpty)) {
                                      AppController.showCompleteProfileBottomSheet(context: context);
                                    }
                                  }

                                }
                              }
                              else if (state is SignUpErrorState) {
                                isApiLoading = false;
                                if (state.isSocialSignUp) {
                                  Get.back();
                                  SharedWidgets.showSnackBar(messageText: state.error, isError: true);
                                }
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
                                        onClick: () {
                                          authBloc.add(SocialSignUpEvent(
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
                                          onClick: () {
                                            authBloc.add(SocialSignUpEvent(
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
                              title: 'Already have an account? Sign In',
                              titleSize: 17,
                              onClick: () {
                                Get.back();
                                AppController.showLoginBottomSheet(context: context);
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
          )
        ),
      ),
    );
  }

  Future<bool> canSendOtp() async {
    final String storeTimeString = await SharedPref.readPreferenceValue(Constant.keyLastOtpSentOn, PrefEnum.string) ?? '';
    if (storeTimeString.isEmpty) {
      return true;
    }
    final storedTime = DateTime.parse(storeTimeString);
    final now = DateTime.now();
    final difference = now.difference(storedTime);
    final bool canSendOtp = difference.inMinutes >= 15;
    if (canSendOtp) {
      SharedPref.remove(Constant.keyLastOtpSentOn);
    }
    return canSendOtp;
  }

}
