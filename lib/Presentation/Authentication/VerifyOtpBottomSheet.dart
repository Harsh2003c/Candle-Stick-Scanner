import 'dart:async';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VerifyOtpBottomSheet extends StatefulWidget {

  const VerifyOtpBottomSheet({
    super.key,
    required this.codeSentTo,
    this.isEmailVerification = false,
    this.isFromSignUp = false,
    this.isFromSubscriptionPurchase = false,
    this.onOtpVerified,
    this.onSignedUpSuccess,
    this.signUpData,
    this.resendInMinutes = 1,
  });

  final bool isEmailVerification;
  final bool isFromSignUp;
  final bool isFromSubscriptionPurchase;
  final String codeSentTo;
  final Function()? onOtpVerified;
  final Function()? onSignedUpSuccess;
  final int resendInMinutes;
  final SignUpData? signUpData;

  @override
  State<VerifyOtpBottomSheet> createState() => _VerifyOtpBottomSheetState();
}

class _VerifyOtpBottomSheetState extends State<VerifyOtpBottomSheet> {

  final authBloc = getIt.get<AuthBloc>();

  TextEditingController otpController = TextEditingController();

  ValueNotifier<bool> vnIsResendOtp = ValueNotifier(false);
  ValueNotifier<bool> vnIsSendingOtp = ValueNotifier(false);
  ValueNotifier<int> timerValue = ValueNotifier<int>(60);
  ValueNotifier<bool> isResendButtonVisible = ValueNotifier<bool>(false);

  Timer? _timer;

  int otpAttempts = 0;

  bool isMaxAttemptsReached = false;

  @override
  void initState() {
    super.initState();

    startTimer(widget.resendInMinutes);
    /*canSendOtp().then((value) {
      isMaxAttemptsReached = !value;
      if (isMaxAttemptsReached) {
        vnIsSendingOtp.value = false;
        vnIsResendOtp.value = false;
        vnIsSendingOtp.value = false;
        isResendButtonVisible.value = true;
        SharedWidgets.showSnackBar(messageText: AppString.maxOtpAttemptsError);
      } else {
        authBloc.add(SendOtpEvent(
          identifier: widget.isEmailVerification
              ? widget.codeSentTo
              : widget.codeSentTo.substring(1), // To remove '+' from mobile code
        ));
      }
    });*/
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: BlocConsumer(
        bloc: authBloc,
        listener: (context, state) {
          if (state is SendOtpCompleteState) {
            otpAttempts++;
            vnIsResendOtp.value = false;
            vnIsSendingOtp.value = false;
            isMaxAttemptsReached = otpAttempts >= (state.sendOtpResponse.allowedAttempts ?? 0);
            startTimer(state.sendOtpResponse.validDurationMinutes ?? 1);

            if (isMaxAttemptsReached) {
              SharedPref.savePreferenceValue(Constant.keyLastOtpSentOn, DateTime.now().toIso8601String());
            }

          }
          else if (state is SendOtpErrorState) {
            vnIsResendOtp.value = false;
            vnIsSendingOtp.value = false;
            isResendButtonVisible.value = true;
          }
          else if (state is VerifyOtpCompleteState) {
            if (widget.onOtpVerified != null && !widget.isFromSubscriptionPurchase) {
              widget.onOtpVerified!();
              Get.back();
            } else {
              if (widget.signUpData == null) {
                authBloc.add(SignInEvent(reqData: SignInReq(
                  loginId: widget.isEmailVerification
                      ? widget.codeSentTo
                      : widget.codeSentTo.substring(1),
                  fcmToken: Constant.fcmToken,
                  deviceId: Constant.deviceUniqueId,
                  ipAddress: Constant.deviceIpAddress,
                  deviceOs: Constant.devicePlatform,
                  appVersion: Constant.packageInfo?.version ?? "1.0.0",
                )));
              } else {
                Get.back();
                Get.back();
                if (widget.onOtpVerified != null) {
                  widget.onOtpVerified!();
                } else {
                  SharedWidgets.showSnackBar(messageText: 'Signed Up Successfully!');
                }
              }
            }
          } else if (state is SignInCompleteState) {

            Get.back();
            Get.back();
            if (widget.onOtpVerified != null) {
              widget.onOtpVerified!();
            } else {
              SharedWidgets.showSnackBar(messageText: 'Signed In Successfully!');
              if (widget.onSignedUpSuccess != null) {
                widget.onSignedUpSuccess!();
              }
            }
          }
        },
        builder: (context, state) {
          return Container(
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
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
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              AppImages.imgVerifyPhoneNo,
                              height: 80,
                            ),
                            const SizedBox(height: 10),
                            Center(
                              child: SharedWidgets.textSemiBold(
                                text: widget.isEmailVerification ? 'Verify email' : 'Verify phone number',
                                textSize: 20,
                              ),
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
                            Center(
                              child: RichText(
                                textAlign: TextAlign.center,
                                  text: TextSpan(
                                  children: [
                                    TextSpan(
                                        text: 'We sent a verification code to ${maskSensitive(widget.codeSentTo)}',
                                        style: SharedWidgets.textStyleRegular().copyWith(
                                          fontSize: 15,
                                          color: AppColor.lightGray.withValues(alpha: 0.5),
                                        )
                                    ),
                                    /*WidgetSpan(
                                        child: SharedWidgets.svgIconButton(
                                          bottomPadding: 0,
                                          height: 22,
                                          icon: AppIcons.icEdit,
                                          onClick: () {
                                            Get.back();
                                          },
                                        )
                                    )*/
                                  ]
                              )),
                            ),
                            const SizedBox(height: 30),
                            Center(
                              child: SharedWidgets.otpLayout(
                                controller: otpController,
                                otpLength: 6,
                              ),
                            ),
                            const SizedBox(height: 30),
                            ValueListenableBuilder<int>(
                              valueListenable: timerValue,
                              builder: (context, value, child) {
                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [

                                    SharedWidgets.textMedium(
                                        text: 'Didn’t receive a code? ',
                                        textSize: 16
                                    ),

                                    ValueListenableBuilder(
                                      valueListenable: vnIsSendingOtp,
                                      builder: (context, value, child) {
                                        return Visibility(
                                          visible: !value,
                                          replacement: Container(
                                            height: 20,
                                            width: 20,
                                            margin: const EdgeInsets.only(left: 10),
                                            child: SharedWidgets.commonCircularIndicator(strokeWidth: 2),
                                          ),
                                          child: ValueListenableBuilder(
                                            valueListenable: isResendButtonVisible,
                                            builder: (context, value, child) {
                                              int totalSeconds = timerValue.value;
                                              String displayTime = '${(totalSeconds ~/ 60)}:${(totalSeconds % 60).toString().padLeft(2, '0')}';
                                              return Visibility(
                                                visible: isResendButtonVisible.value,
                                                replacement: Row(
                                                  children: [
                                                    SharedWidgets.textMedium(
                                                      text: 'Resend in ',
                                                      textSize: 16,
                                                      textColor: AppColor.textGray.withValues(alpha: 0.5),
                                                    ),
                                                    SharedWidgets.textMedium(
                                                      text: displayTime,
                                                      textSize: 16,
                                                      textColor: AppColor.textGray.withValues(alpha: 0.5),
                                                    )
                                                  ],
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.only(left: 5),
                                                  child: InkWell(
                                                    onTap: () {
                                                      if (!vnIsResendOtp.value) {
                                                        if (isMaxAttemptsReached) {
                                                          SharedWidgets.showSnackBar(messageText: AppString.maxOtpAttemptsError, isError: true);
                                                          return;
                                                        }
                                                        vnIsResendOtp.value = true;
                                                        vnIsSendingOtp.value = true;
                                                        authBloc.add(SendOtpEvent(
                                                          identifier: widget.isEmailVerification
                                                              ? widget.codeSentTo
                                                              : widget.codeSentTo.substring(1), // To remove '+' from mobile code
                                                        ));
                                                      }
                                                    },
                                                    child: SharedWidgets.textSemiBold(
                                                        text: 'Resend OTP',
                                                        textColor: AppColor.primaryColor,
                                                        textSize: 16
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 30),
                            SharedWidgets.commonButton(
                              title: 'Verify',
                              isLoadingButton: state is VerifyOtpLoadingState || state is SignInLoadingState,
                              isDisabled: isMaxAttemptsReached,
                              onClick: () {
                                printLog(tag: 'Constant.clientToken', msg: Constant.clientToken);
                                if (otpController.text.trim().isNotEmpty) {
                                  authBloc.add(VerifyOtpEvent(
                                    otp: otpController.text.trim(),
                                    identifier: widget.isEmailVerification ? widget.codeSentTo : widget.codeSentTo.substring(1),
                                    signUpData: widget.signUpData
                                  ));
                                } else {
                                  SharedWidgets.showSnackBar(messageText: 'Please enter OTP.');
                                }
                              },
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      )
                  )
                ],
              ),
            ),
          );
        },
      )
    );
  }

  void startTimer(int minutes) {
    if (_timer != null) _timer?.cancel();
    isResendButtonVisible.value = false;
    timerValue.value = 60 * minutes;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timerValue.value == 0) {
        isResendButtonVisible.value = true;
        _timer?.cancel();
      } else {
        timerValue.value--;
      }
    });
  }

  String maskSensitive(String input) {
    printLog(tag: "widget.isEmailVerification", msg: "${widget.isEmailVerification}");
    if (widget.isEmailVerification) {
      // Handle email masking
      final parts = input.split('@');
      if (parts.length != 2) return input; // invalid email

      final username = parts[0];
      final domain = parts[1];

      if (username.length <= 2) {
        return '${username[0]}***@$domain';
      }

      final visibleStart = username.substring(0, 2);
      final visibleEnd = username.length > 4 ? username.substring(username.length - 1) : '';
      final stars = '*' * (username.length - visibleStart.length - visibleEnd.length);

      return '$visibleStart$stars$visibleEnd@$domain';
    } else {
      // Handle phone number masking
      input = input.replaceAll(' ', '');

      if (input.length < 10) return input; // invalid phone

      final countryCode = input.substring(0, input.length - 10);
      final number = input.substring(input.length - 10);

      final start = number.substring(0, 2);
      final end = number.substring(8);

      return '$countryCode $start******$end';
    }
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
