import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/DeleteAccountBottomSheet.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:css_flutter/Utils/ValidationHelper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  final authBloc = getIt.get<AuthBloc>();

  final _formKey = GlobalKey<FormState>();

  TextEditingController nameController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  late MobileCodeResponse selectCountry;

  ValueNotifier vnUpdateUi = ValueNotifier(false);

  @override
  void initState() {
    super.initState();

    selectCountry = Constant.mobileCodes.firstWhere(
      (element) => element.mobileCode == (Constant.currentUser?.mobileCode ?? ''),
      orElse: () => Constant.mobileCodes.firstWhere(
        (element) => (element.countryCode ?? '').toLowerCase() == 'in',
        orElse: () => Constant.mobileCodes.first,
      ),
    );

    nameController.text = Constant.currentUser?.fullName ?? '';
    mobileNoController.text = Constant.currentUser?.mobileNumber ?? '';
    emailController.text = Constant.currentUser?.email ?? '';

  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: SafeArea(
        top: false,
        bottom: true,
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'Profile',
          ),
          bottomNavigationBar: bottomButtons(),
          body: SingleChildScrollView(
            padding: AppDimensions.appPadding.copyWith(top: 30),
            child: ValueListenableBuilder(
              valueListenable: vnUpdateUi,
              builder: (context, value, child) {
                return Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      CustomEditBox(
                        textEditingController: nameController,
                        hintText: 'Name',
                        onCheckValidation: ({value}) {
                          return ValidationHelper.checkBlankValidation(context, value!, AppString.errName);
                        },
                        hintTextSize: 16,
                        borderColor: AppColor.white.withValues(alpha: 0.03),
                        // bgColor: AppColor.white.withValues(alpha: 0.03),
                      ),
                      const SizedBox(height: 15),
                      CustomEditBox(
                        readOnly: Constant.currentUser?.isEmailVerified ?? false,
                        isShowSuffixIcon: true,
                        textEditingController: emailController,
                        hintText: 'Email',
                        textInputType: TextInputType.emailAddress,
                        hintTextSize: 16,
                        bgColor: !(Constant.currentUser?.isEmailVerified ?? false)
                            ? Colors.transparent
                            : AppColor.white.withValues(alpha: 0.03),
                        borderColor: (Constant.currentUser?.isEmailVerified ?? false)
                            ? Colors.transparent
                            : AppColor.white.withValues(alpha: 0.03),
                        onCheckValidation: ({value}) {
                          return ValidationHelper.checkEmailValidation(context, value!);
                        },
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
                                child: CircularProgressIndicator(strokeWidth: 1),
                              );
                            } else {
                              return Visibility(
                                visible: !(Constant.currentUser?.isEmailVerified ?? false),
                                replacement: Icon(
                                  Icons.check,
                                  color: Colors.green,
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
                      const SizedBox(height: 15),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SharedWidgets.genericDropDown<MobileCodeResponse>(
                            width: Get.width * 0.25,
                            isEnabled: !(Constant.currentUser?.isMobileVerified ?? false),
                            itemList: Constant.mobileCodes,
                            selectedItem: selectCountry,
                            getLabel: (item) => '${item.countryCode} - ${item.mobileCode}',
                            selectedItemTextStyle: SharedWidgets.textStyleRegular().copyWith(
                                color: AppColor.lightGray.withValues(alpha: 0.7),
                                fontSize: 16
                            ),
                            iconSize: 25,
                            backGroundColor: !(Constant.currentUser?.isMobileVerified ?? false)
                                ? Colors.transparent
                                : AppColor.white.withValues(alpha: 0.03),
                            borderColor: (Constant.currentUser?.isMobileVerified ?? false)
                                ? Colors.transparent
                                : AppColor.white.withValues(alpha: 0.03),
                            iconPadding: EdgeInsets.only(right: 5),
                            onSelectItem: ({selected}) {
                              selectCountry = selected!;
                            },
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomEditBox(
                              readOnly: Constant.currentUser?.isMobileVerified ?? false,
                              isShowSuffixIcon: true,
                              textEditingController: mobileNoController,
                              hintText: 'Mobile',
                              textInputType: TextInputType.number,
                              inputFormatter: [FilteringTextInputFormatter.digitsOnly],
                              hintTextSize: 16,
                              maxLength: 10,
                              bgColor: !(Constant.currentUser?.isMobileVerified ?? false)
                                  ? Colors.transparent
                                  : AppColor.white.withValues(alpha: 0.03),
                              borderColor: (Constant.currentUser?.isMobileVerified ?? false)
                                  ? Colors.transparent
                                  : AppColor.white.withValues(alpha: 0.03),
                              onCheckValidation: ({value}) {
                                return ValidationHelper.checkMobileNoValidation(context, value!);
                              },
                              suffix: BlocConsumer(
                                bloc: authBloc,
                                listener: (context, state) {
                                  if (state is SendOtpCompleteState&& !(state.isSendingOnEmail)) {
                                    AppController.showVerifyOtpBottomSheet(
                                      context: context,
                                      codeSentTo: '+${selectCountry.mobileCode} ${mobileNoController.text}',
                                      resendInMinutes: state.sendOtpResponse.validDurationMinutes ?? 1,
                                      onOtpVerified: () {
                                        SignUpData currentUser = Constant.currentUser!;
                                        currentUser.mobileCode = selectCountry.mobileCode;
                                        currentUser.mobileNumber = mobileNoController.text;
                                        currentUser.isMobileVerified = true;
                                        Constant.currentUser = currentUser;
                                        SharedPref.savePreferenceValue(Constant.keyCurrentUserData, currentUser.toJson()); // Update current user data
                                        vnUpdateUi.value = !vnUpdateUi.value;
                                      },
                                    );
                                  }
                                },
                                builder: (context, state) {
                                  if (state is SendOtpLoadingState && !(state.isSendingOnEmail)) {
                                    return Container(
                                      height: 15,
                                      width: 20,
                                      padding: EdgeInsets.all(15),
                                      child: CircularProgressIndicator(strokeWidth: 1),
                                    );
                                  }
                                  else {
                                    return Visibility(
                                      visible: (Constant.currentUser?.mobileNumber ?? '').isNotEmpty && (!(Constant.currentUser?.isMobileVerified ?? false)),
                                      replacement: Visibility(
                                        visible: (Constant.currentUser?.mobileNumber ?? '').isNotEmpty,
                                        child: Icon(
                                          Icons.check,
                                          color: Colors.green,
                                        ),
                                      ),
                                      child: SharedWidgets.commonTextButton(
                                        title: 'Verify',
                                        onClick: () {
                                          authBloc.add(SendOtpEvent(
                                            identifier: '${selectCountry.mobileCode} ${mobileNoController.text}',
                                          ));
                                        },
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        )
      ),
    );
  }

  Widget bottomButtons() {
    return Padding(
      padding: AppDimensions.appPadding.copyWith(bottom: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SharedWidgets.commonButton(
            title: 'Delete Account',
            buttonColor: Colors.transparent,
            titleColor: Colors.red,
            onClick: () {
              showDeleteAccBottomSheet();
            },
          ),
          const SizedBox(height: 10),

          BlocConsumer(
            bloc: authBloc,
            listener: (context, state) {
              if (state is EditProfileCompleteState) {
                SharedWidgets.showSnackBar(messageText: state.msg);
              }
            },
            builder: (context, state) {
              return SharedWidgets.commonButton(
                title: 'Save',
                isLoadingButton: state is EditProfileLoadingState,
                onClick: () {
                  if (!_formKey.currentState!.validate()) {
                    return;
                  }
                  final reqData = EditProfileReq(
                    userId: Constant.getUserId,
                    userName: nameController.text.trim(),
                    mobileCode: !(Constant.currentUser?.isMobileVerified ?? false) ? selectCountry.mobileCode : '',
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
          )
        ],
      ),
    );
  }

  void showDeleteAccBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return DeleteAccountBottomSheet();
      },
    );
  }

}
