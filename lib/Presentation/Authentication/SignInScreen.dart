import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Presentation/Authentication/SignUpScreen.dart';
import 'package:css_flutter/Presentation/HomeScreen/HomeScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/ValidationHelper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignInScreen extends StatefulWidget {

  const SignInScreen({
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
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {

  final authBloc = getIt.get<AuthBloc>();

  final _formKey = GlobalKey<FormState>();

  late MobileCodeResponse selectCountry;

  ValueNotifier<bool> vnIsLoginWithMobileNo = ValueNotifier<bool>(true);

  TextEditingController mobileNoController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  ValueNotifier vnUpdateUi = ValueNotifier(false);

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
    return WillPopScope(
      onWillPop: () {
        if (widget.isFirstTimeAppOpen) {
          Get.offAll(HomeScreen());
          return Future.value(false);
        } else {
          return Future.value(true);
        }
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
                    } else {
                      Get.back();
                    }
                  },
                )
              ],
            ),
            bottomNavigationBar: bottomWidget(),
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
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 50, left: 15, right: 15),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          AppIcons.icSignInCandles
                        ),
                        const SizedBox(height: 10),
                        SharedWidgets.textSemiBold(
                          text: 'Sign in',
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
                        const SizedBox(height: 40),
                        ValueListenableBuilder(
                          valueListenable: vnIsLoginWithMobileNo,
                          builder: (context, value, child) {
                            return Visibility(
                              visible: vnIsLoginWithMobileNo.value,
                              replacement: CustomEditBox(
                                textEditingController: emailController,
                                hintText: 'Email Address',
                                inputFormatter: [],
                                onCheckValidation: ({value}) {
                                  return ValidationHelper.checkEmailValidation(context, value!);
                                },
                                hintTextSize: 16,
                                borderColor: AppColor.gray.withValues(alpha: 0.1),
                                bgColor: AppColor.white.withValues(alpha: 0.03),
                              ),
                              child: Row(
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
                                      hintText: 'Mobile Number',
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
                            );
                          },
                        ),
                        const SizedBox(height: 20),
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
                              title: 'Continue',
                              isLoadingButton: state is SendOtpLoadingState,
                              onClick: () {
                                if (_formKey.currentState!.validate()) {
                                  authBloc.add(SendOtpEvent(
                                    isSendingOnEmail: !vnIsLoginWithMobileNo.value,
                                    identifier: vnIsLoginWithMobileNo.value
                                        ? '${selectCountry.mobileCode} ${mobileNoController.text}'
                                        : emailController.text.trim(), // To remove '+' from mobile code
                                  ));
                                }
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
                              if (state.isSocialSignUp) {
                                isApiLoading = false;

                                if (widget.isFirstTimeAppOpen) {
                                  Get.offAll(HomeScreen());
                                  return;
                                }

                                Get.back();
                                Get.back();
                                SharedWidgets.showSnackBar(messageText: 'Signed In Successfully!');

                                if (widget.onOtpVerified != null) {
                                  widget.onOtpVerified!();
                                } else if (widget.onSignedUpSuccess != null) {
                                  widget.onSignedUpSuccess!();
                                }
                                else {
                                  if (Constant.currentUser != null && (
                                      (Constant.currentUser?.fullName ?? '').isEmpty ||
                                          (Constant.currentUser?.email ?? '').isEmpty ||
                                          (Constant.currentUser?.mobileNumber ?? '').isEmpty)) {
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
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 20),
                                  child: Material(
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
                                ),
                                Visibility(
                                  visible: Platform.isIOS,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: () {
                                          if (Get.isSnackbarOpen) {
                                            Get.closeCurrentSnackbar();
                                          }
                                          authBloc.add(SocialSignInEvent(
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
                                Padding(
                                  padding: const EdgeInsets.only(left: 20),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () {
                                        vnIsLoginWithMobileNo.value = !vnIsLoginWithMobileNo.value;
                                        mobileNoController.clear();
                                        emailController.clear();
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
                                        child: ValueListenableBuilder(
                                          valueListenable: vnIsLoginWithMobileNo,
                                          builder: (context, value, child) {
                                            return Center(
                                              child: SvgPicture.asset(
                                                !vnIsLoginWithMobileNo.value ? AppIcons.icPhone3 : AppIcons.icMail2,
                                                height: !vnIsLoginWithMobileNo.value ? 20 : 15,
                                                width: 20,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget bottomWidget() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        /*Center(
          child: SharedWidgets.commonTextButton(
            title: 'Don\'t have an account? Sign Up',
            titleSize: 17,
            onClick: () {
              Get.off(() => SignUpScreen(
                isFirstTimeAppOpen: widget.isFirstTimeAppOpen,
                onSignedUpSuccess: () {
                  if (widget.onSignedUpSuccess != null) {
                    widget.onSignedUpSuccess!();
                  }
                },
              ));
            },
          ),
        ),
        const SizedBox(height: 20),*/
        SharedWidgets.textMedium(
          text: 'By continuing, you agree to our',
          textSize: 14,
          textColor: AppColor.gray.withValues(alpha: 0.8)
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                launchUrl(
                  Uri.parse(Constant.getAppDataResponse?.appSettings?.termsLink ?? ''),
                  mode: LaunchMode.externalApplication,
                );
              },
              child: SharedWidgets.textRegular(
                text: 'Terms of Service',
                textDecoration: TextDecoration.underline,
                textSize: 12,
                decorationColor: Colors.white.withValues(alpha: 0.4),
                fontWeight: FontWeight.w200
              ),
            ),
            const SizedBox(width: 5),
            SharedWidgets.textRegular(
              text: '&',
              textColor: AppColor.gray.withValues(alpha: 0.8)
            ),
            const SizedBox(width: 5),
            GestureDetector(
              onTap: () {
                launchUrl(
                  Uri.parse(Constant.getAppDataResponse?.appSettings?.privacyLink ?? ''),
                  mode: LaunchMode.externalApplication,
                );
              },
              child: SharedWidgets.textRegular(
                  text: 'Privacy Policy',
                  textDecoration: TextDecoration.underline,
                  textSize: 12,
                  decorationColor: Colors.white.withValues(alpha: 0.4),
                  fontWeight: FontWeight.w200
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

}
