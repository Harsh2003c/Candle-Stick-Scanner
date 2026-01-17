import 'dart:convert';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:css_flutter/Utils/ValidationHelper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditProfileBottomSheet extends StatefulWidget {

  const EditProfileBottomSheet({
    super.key,
    this.isDismissable = true,
    this.onProfileEdited,
  });

  final bool isDismissable;
  final Function()? onProfileEdited;

  @override
  State<EditProfileBottomSheet> createState() => _EditProfileBottomSheetState();
}

class _EditProfileBottomSheetState extends State<EditProfileBottomSheet> {

  final authBloc = getIt.get<AuthBloc>();

  TextEditingController nameController = TextEditingController(text: Constant.currentUser?.fullName ?? '');
  TextEditingController mobileNoController = TextEditingController(text: Constant.currentUser?.mobileNumber ?? '');
  TextEditingController emailController = TextEditingController(text: Constant.currentUser?.email ?? '');

  MobileCodeResponse? selectCountry;

  ValueNotifier vnUpdateUi = ValueNotifier(false);

  bool isShowMobileNoError = false;
  bool isApiLoading = false;

  final _formKey = GlobalKey<FormState>();
  final mobileNoFormKey = GlobalKey<FormState>();
  final emailNoFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    if (Constant.mobileCodes.isNotEmpty) {
      selectCountry = Constant.mobileCodes.firstWhere(
        (element) => element.mobileCode == (Constant.currentUser?.mobileCode ?? ''),
        orElse: () => Constant.mobileCodes.firstWhere(
          (element) => (element.countryCode ?? '').toLowerCase() == 'in',
          orElse: () => Constant.mobileCodes.first,
        ),
      );
    } else {
      isApiLoading = true;
      vnUpdateUi.value = !vnUpdateUi.value;
      AppController.getMobileCodes().then((value) {
        Constant.mobileCodes = value;
        selectCountry = Constant.mobileCodes.firstWhere(
          (element) => element.mobileCode == (Constant.currentUser?.mobileCode ?? ''),
          orElse: () => Constant.mobileCodes.firstWhere(
            (element) => (element.countryCode ?? '').toLowerCase() == 'in',
            orElse: () => Constant.mobileCodes.first,
          ),
        );
        isApiLoading = false;
        vnUpdateUi.value = !vnUpdateUi.value;
      });
    }

  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.isDismissable,
      child: SafeArea(
        bottom: true,
        child: ValueListenableBuilder(
          valueListenable: vnUpdateUi,
          builder: (context, value, child) {
            return Container(
                padding: AppDimensions.appPadding.copyWith(bottom: MediaQuery.of(context).viewInsets.bottom),
                decoration: BoxDecoration(
                  color: AppColor.cardBgColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Visibility(
                  visible: !isApiLoading,
                  replacement: SizedBox(
                    height: Get.height * 0.4,
                    width: Get.width,
                    child: Center(child: SharedWidgets.commonCircularIndicator())
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Visibility(
                              visible: widget.isDismissable,
                              child: SharedWidgets.circleSvgBtn(
                                icon: AppIcons.icBackArrow,
                                iconPadding: EdgeInsets.all(10),
                                iconHeight: 15,
                                onTap: () {
                                  Get.back();
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            SharedWidgets.textMedium(
                                text: 'Edit Profile',
                                textSize: 17
                            )
                          ],
                        ),
                        const SizedBox(height: 20),

                        //TODO : Name
                        CustomEditBox(
                          height: 53,
                          textEditingController: nameController,
                          isShowPrefixIcon: true,
                          prefixSvgIcon: AppIcons.icProfile2,
                          prefixIconSize: 10,
                          borderColor: Colors.transparent,
                          borderRadius: 25,
                          bgColor: AppColor.textFieldBgColor,
                          onCheckValidation: ({value}) {
                            return ValidationHelper.checkBlankValidation(context, value!, AppString.errName);
                          },
                        ),
                        const SizedBox(height: 10),

                        //TODO : Country Code & Mobile Number
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 53,
                              padding: EdgeInsets.only(left: 10),
                              decoration: BoxDecoration(
                                  color: AppColor.textFieldBgColor,
                                  borderRadius: BorderRadius.circular(25)
                              ),
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    AppIcons.icPhone2,
                                    height: 24,
                                    colorFilter: ColorFilter.mode(AppColor.gray.withValues(alpha: 0.5), BlendMode.srcIn),
                                  ),
                                  const SizedBox(width: 15),

                                  //TODO : Country Code
                                  IgnorePointer(
                                    ignoring: (Constant.currentUser?.mobileNumber ?? '').isNotEmpty && ((Constant.currentUser?.isMobileVerified ?? false)),
                                    child: GestureDetector(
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
                                      child: Row(
                                        children: [
                                          SharedWidgets.textRegular(text: '+${selectCountry?.mobileCode ?? ' '}'
                                          ),
                                          Icon(
                                            Icons.keyboard_arrow_down,
                                            color: AppColor.white.withValues(alpha: 0.5),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),

                                  //TODO : Mobile Number
                                  Flexible(
                                    child: Form(
                                      key: mobileNoFormKey,
                                      child: CustomEditBox(
                                        readOnly: (Constant.currentUser?.mobileNumber ?? '').isNotEmpty && ((Constant.currentUser?.isMobileVerified ?? false)),
                                        textEditingController: mobileNoController,
                                        hintText: 'Mobile Number',
                                        borderColor: Colors.transparent,
                                        bgColor: Colors.transparent,
                                        isShowSuffixIcon: true,
                                        textInputType: TextInputType.number,
                                        inputFormatter: [FilteringTextInputFormatter.digitsOnly],
                                        onCheckValidation: ({value}) {
                                          if (value == null || value.isEmpty || value.length < 10) {
                                            isShowMobileNoError = true;
                                          } else {
                                            isShowMobileNoError = false;
                                          }
                                          vnUpdateUi.value = !vnUpdateUi.value;
                                          return null;
                                        },
                                        suffix: BlocConsumer(
                                          bloc: authBloc,
                                          listener: (context, state) {
                                            if (state is SendOtpCompleteState && !state.isSendingOnEmail) {
                                              AppController.showVerifyOtpBottomSheet(
                                                context: context,
                                                codeSentTo: '+${selectCountry?.mobileCode} ${mobileNoController.text.trim()}',
                                                onOtpVerified: () {
                                                  SignUpData currentUser = Constant.currentUser!;
                                                  currentUser.mobileCode = selectCountry?.mobileCode;
                                                  currentUser.mobileNumber = mobileNoController.text.trim();
                                                  currentUser.isMobileVerified = true;
                                                  Constant.currentUser = currentUser;
                                                  SharedPref.savePreferenceValue(Constant.keyCurrentUserData, currentUser.toJson()); // Update current user data
                                                  vnUpdateUi.value = !vnUpdateUi.value;
                                                  Get.back();
                                                },
                                              );
                                            }
                                          },
                                          builder: (context, state) {
                                            if (state is SendOtpLoadingState && !state.isSendingOnEmail) {
                                              return Container(
                                                height: 15,
                                                width: 20,
                                                padding: EdgeInsets.all(15),
                                                child: CircularProgressIndicator(strokeWidth: 1, color: AppColor.primaryColor),
                                              );
                                            } else {
                                              return Visibility(
                                                visible: (Constant.currentUser?.mobileNumber ?? '').isNotEmpty && (!(Constant.currentUser?.isMobileVerified ?? false)),
                                                replacement: Visibility(
                                                  visible: (Constant.currentUser?.mobileNumber ?? '').isNotEmpty && (Constant.currentUser?.isMobileVerified ?? false),
                                                  child: Icon(
                                                    Icons.check,
                                                    color: Colors.green,
                                                  ),
                                                ),
                                                child: SharedWidgets.commonTextButton(
                                                  title: 'Verify',
                                                  onClick: () {
                                                    if (mobileNoFormKey.currentState!.validate() && !isShowMobileNoError) {
                                                      authBloc.add(SendOtpEvent(
                                                        identifier: '${selectCountry?.mobileCode} ${mobileNoController.text.trim()}',
                                                      ));
                                                    }
                                                  },
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            Visibility(
                              visible: isShowMobileNoError,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: SharedWidgets.textRegular(
                                  text: AppString.errMobileNumber,
                                  textSize: 12,
                                  textColor: AppColor.red,
                                ),
                              )
                            )
                          ],
                        ),
                        const SizedBox(height: 10),

                        //TODO : Email
                        CustomEditBox(
                          readOnly: ((Constant.currentUser?.email ?? '').isNotEmpty && (Constant.currentUser?.isEmailVerified ?? false)),
                          textEditingController: emailController,
                          hintText: 'Email',
                          isShowPrefixIcon: true,
                          prefixSvgIcon: AppIcons.icMail,
                          borderColor: Colors.transparent,
                          borderRadius: 25,
                          bgColor: AppColor.textFieldBgColor,
                          isShowSuffixIcon: true,
                          suffix: BlocConsumer(
                            bloc: authBloc,
                            listener: (context, state) {
                              if (state is SendOtpCompleteState && state.isSendingOnEmail) {
                                AppController.showVerifyOtpBottomSheet(
                                    context: context,
                                    codeSentTo: emailController.text,
                                    isEmailVerification: true,
                                    onOtpVerified: () {
                                      SignUpData currentUser = Constant.currentUser!;
                                      currentUser.email = emailController.text;
                                      currentUser.isEmailVerified = true;
                                      Constant.currentUser = currentUser;
                                      SharedPref.savePreferenceValue(Constant.keyCurrentUserData, currentUser.toJson()); // Update current user data
                                      vnUpdateUi.value = !vnUpdateUi.value;
                                    },
                                  );
                              }
                            },
                            builder: (context, state) {
                              if (state is SendOtpLoadingState && state.isSendingOnEmail) {
                                return Container(
                                  height: 15,
                                  width: 20,
                                  padding: EdgeInsets.all(15),
                                  child: CircularProgressIndicator(strokeWidth: 1, color: AppColor.primaryColor),
                                );
                              } else {
                                return Visibility(
                                  visible: ((Constant.currentUser?.email ?? '').isNotEmpty && !(Constant.currentUser?.isEmailVerified ?? false)),
                                  replacement: Visibility(
                                    visible: (Constant.currentUser?.email ?? '').isNotEmpty,
                                    child: Icon(
                                      Icons.check,
                                      color: Colors.green,
                                    ),
                                  ),
                                  child: SharedWidgets.commonTextButton(
                                    title: 'Verify',
                                    onClick: () {
                                      authBloc.add(SendOtpEvent(
                                        identifier: emailController.text.trim(),
                                        isSendingOnEmail: true,
                                      ));
                                    },
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 30),

                        //TODO : Save
                        BlocConsumer(
                          bloc: authBloc,
                          listener: (context, state) {
                            if (state is EditProfileCompleteState) {
                              if (state.isSuccess) {
                                if (widget.onProfileEdited != null) {
                                  widget.onProfileEdited!();
                                }
                                Get.back();
                                SharedWidgets.showSnackBar(messageText: state.msg);
                            }
                          }
                            vnUpdateUi.value = !vnUpdateUi.value;
                          },
                          builder: (context, state) {
                            return SharedWidgets.commonButton(
                              height: 50,
                              title: 'Save Changes',
                              isLoadingButton: state is EditProfileLoadingState,
                              onClick: () {
                                final reqData = EditProfileReq(
                                  userId: Constant.getUserId,
                                  userName: nameController.text.trim(),
                                  mobileCode: !(Constant.currentUser?.isMobileVerified ?? false) ? selectCountry?.mobileCode : '',
                                  mobileNumber: !(Constant.currentUser?.isMobileVerified ?? false) ? mobileNoController.text.trim() : '',
                                  email: !(Constant.currentUser?.isEmailVerified ?? false) ? emailController.text.trim() : '',
                                );
                                authBloc.add(EditProfileEvent(
                                  reqData: reqData,
                                  currentUserData: Constant.currentUser!
                                ));
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                )
            );
          },
        ),
      ),
    );
  }

  Widget textFieldLayout({
    Function? onClick,
    double? height,
    String? hintText,
    String? errorText,
    TextEditingController? controller,
    TextInputType? textInputType,
    Function({String? value})? onCheckValidation,
    bool readOnly = false,
    bool isShowError = false,
    Widget? suffixIcon
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8.0),
      onTap: () {
        printLog(tag: 'InkWell', msg: '');
        if (onClick != null) {
          onClick();
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        readOnly: readOnly,
                        controller: controller,
                        cursorColor: AppColor.primaryColor,
                        keyboardType: textInputType,
                        onTap: () {
                          if (onClick != null) {
                            onClick();
                          }
                        },
                        style: SharedWidgets.textStyleSemiBold(
                          textColor: AppColor.textBlack,
                          textSize: 15,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          errorText: null,
                          suffixIcon: suffixIcon,
                          contentPadding: const EdgeInsets.symmetric(vertical: 15.0),
                          hintText: hintText,
                          hintStyle: SharedWidgets.textStyleMedium(
                            textSize: 14,
                            textColor: AppColor.textGray.withValues(alpha: 0.60),
                          ),
                          border: InputBorder.none,
                          fillColor: Colors.transparent,
                        ),
                        validator: (value) {
                          if (onCheckValidation != null) {
                            return onCheckValidation(value: value);
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Visibility(
              visible: isShowError,
              child: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: SharedWidgets.textRegular(
                  text: errorText ?? '',
                  textSize: 12,
                  textColor: AppColor.red,
                ),
              )
          )
        ],
      ),
    );
  }

}
