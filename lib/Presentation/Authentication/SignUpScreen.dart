import 'dart:io';
import 'dart:math';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Presentation/Authentication/SignInScreen.dart';
import 'package:css_flutter/Presentation/HomeScreen/HomeScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:css_flutter/Utils/ValidationHelper.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:event/event.dart' as value;

class SignUpScreen extends StatefulWidget {

  const SignUpScreen({
    super.key,
    this.onOtpVerified,
    this.onSignedUpSuccess,
    this.isFromSubscriptionPurchase = false,
    this.isFirstTimeAppOpen = false,
  });

  final Function()? onOtpVerified;
  final Function()? onSignedUpSuccess;
  final bool isFromSubscriptionPurchase;
  final bool isFirstTimeAppOpen;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {

  final authBloc = getIt.get<AuthBloc>();

  final _formKey = GlobalKey<FormState>();

  ValueNotifier<bool> vnTermsAndConditions = ValueNotifier<bool>(false);
  ValueNotifier vnUpdateUi = ValueNotifier(false);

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
    return WillPopScope(
      onWillPop: () {
        if (widget.isFirstTimeAppOpen) {
          Get.offAll(HomeScreen());
          return Future.value(false);
        } else {
          Get.back();
          return Future.value(false);
        }
        // return Future.value(true);
      },
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SafeArea(
          top: false,
          bottom: true,
          child: Scaffold(
            extendBodyBehindAppBar: true,
            extendBody: true,
            appBar: CustomAppBar(
              isBackButtonVisible: false,
              bgColor: Colors.transparent,
              actionsList: [
                SharedWidgets.circleSvgBtn(
                  icon: AppIcons.icClose,
                  iconHeight: 12,
                  iconPadding: EdgeInsets.all(10),
                  onTap: () {
                    if (widget.isFirstTimeAppOpen) {
                      Get.offAll(HomeScreen());
                      return Future.value(false);
                    } else {
                      Get.back();
                    }
                  },
                )
              ],
            ),
            body: Stack(
              children: [
                SingleChildScrollView(
                  child: Container(
                    height: Get.height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          HexColor.fromHex('#030712'),
                          HexColor.fromHex('#101828'),
                          HexColor.fromHex('#000000'),
                        ],
                      ),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 50, left: 15, right: 15),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                            AppIcons.icSignInCandles,
                        ),
                        // const SizedBox(height: 10),
                        SharedWidgets.textSemiBold(
                            text: 'Sign up',
                            textSize: 20
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 1.6,
                          width: 150,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                HexColor.fromHex('#00000000'),
                                HexColor.fromHex('#0A65E4'),
                                HexColor.fromHex('#00000000'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SharedWidgets.textRegular(
                            text: "India's #best Trading Scanner App",
                            textSize: 13,
                            textColor: AppColor.textGray
                        ),
                        const SizedBox(height: 20),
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
                          borderColor: AppColor.gray.withValues(alpha: 0.1),
                          bgColor: AppColor.white.withValues(alpha: 0.03),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ValueListenableBuilder(
                              valueListenable: vnUpdateUi,
                              builder: (context, value, child) {
                                return GestureDetector(
                                  onTap: () {
                                    AppController.showSelectCountryCodeBottomSheet(
                                      context: context,
                                      selectedCountry: selectCountry,
                                      onSelectCode: ({required selectedCode}) {
                                        selectCountry = selectedCode;
                                        vnUpdateUi.value = !vnUpdateUi.value;
                                      },
                                    );
                                  },
                                  child: Container(
                                    height: 55,
                                    decoration: BoxDecoration(
                                        color: AppColor.white.withValues(alpha: 0.03),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColor.gray.withValues(alpha: 0.1)
                                        )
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
                                );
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
                                borderColor: AppColor.gray.withValues(alpha: 0.1),
                                bgColor: AppColor.white.withValues(alpha: 0.03),
                                onCheckValidation: ({value}) {
                                  return ValidationHelper.checkMobileNoValidation(context, value!);
                                },
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 10),
                        CustomEditBox(
                          textEditingController: emailController,
                          hintText: 'Email ID',
                          inputFormatter: [],
                          onCheckValidation: ({value}) {
                            return ValidationHelper.checkEmailValidation(context, value!);
                          },
                          hintTextSize: 16,
                          borderColor: AppColor.gray.withValues(alpha: 0.1),
                          bgColor: AppColor.white.withValues(alpha: 0.03),
                        ),
                        const SizedBox(height: 10),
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
                                  fontSize: 14,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Terms & Conditions',
                                    style: SharedWidgets.textStyleSemiBold().copyWith(
                                        color: AppColor.primaryColor,
                                        fontSize: 14,
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColor.primaryColor
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        launchUrl(Uri.parse(Constant.getAppDataResponse?.appSettings?.termsLink ?? ''));
                                      },
                                  ),
                                ]
                            ))
                          ],
                        ),
                        const SizedBox(height: 30),
                        BlocConsumer(
                          bloc: authBloc,
                          listener: (context, state) {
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
                                  title: 'Continue',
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
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: AppColor.white.withValues(alpha: 0.1),
                                thickness: 1,
                              ),
                            ),
                            const SizedBox(width: 10),
                            SharedWidgets.textRegular(
                              text: 'or',
                              textSize: 14,
                              textColor: AppColor.textGray,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Divider(
                                color: AppColor.white.withValues(alpha: 0.1),
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        BlocConsumer(
                          bloc: authBloc,
                          listener: (context, state) {
                            if (state is SocialSignInLoadingState) {
                              isApiLoading = true;
                              SharedWidgets.openProgressDialog(context: context);
                            }
                            else if (state is SocialSignInCompleteState) {
                              Constant.subscriptionChangesEvent.broadcast(value.Value(Random().nextInt(900000) + 100000));
                              if (state.isSocialSignUp) {
                                isApiLoading = false;

                                if (widget.isFirstTimeAppOpen) {
                                  Get.offAll(HomeScreen());
                                  return;
                                }

                                Get.back();
                                Get.back();
                                // SharedWidgets.showSnackBar(messageText: 'Signed In Successfully!');

                                if (widget.onOtpVerified != null) {
                                  widget.onOtpVerified!();
                                } else if (widget.onSignedUpSuccess != null) {
                                  widget.onSignedUpSuccess!();
                                  Get.back();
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      if (Get.isSnackbarOpen) {
                                        Get.closeCurrentSnackbar();
                                      }
                                      authBloc.add(SocialSignInEvent(
                                        provider: 'google',
                                      ));
                                    },
                                    child: Container(
                                      height: 50,
                                      width: 50,
                                      decoration: BoxDecoration(
                                          color: AppColor.white.withValues(alpha: 0.07),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                              color: AppColor.gray.withValues(alpha: 0.15)
                                          )
                                      ),
                                      child: Center(
                                        child: SvgPicture.asset(
                                          AppIcons.icGoogle,
                                          height: 24,
                                          width: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Visibility(
                                  visible: Platform.isIOS,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 40),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: () {
                                          authBloc.add(SocialSignUpEvent(
                                            provider: 'apple',
                                          ));
                                        },
                                        child: Container(
                                          height: 50,
                                          width: 50,
                                          decoration: BoxDecoration(
                                              color: AppColor.white.withValues(alpha: 0.07),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(
                                                  color: AppColor.gray.withValues(alpha: 0.15)
                                              )
                                          ),
                                          child: Center(
                                            child: SvgPicture.asset(
                                              AppIcons.icApple2,
                                              height: 24,
                                              width: 24,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        Center(
                          child: SharedWidgets.commonTextButton(
                            title: 'Already have an account? Sign In',
                            titleSize: 17,
                            onClick: () {
                              Get.off(() => SignInScreen(isFirstTimeAppOpen: widget.isFirstTimeAppOpen));
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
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
