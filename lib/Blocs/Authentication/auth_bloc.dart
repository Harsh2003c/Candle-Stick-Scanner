import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Repositories/Auth/AuthRepo.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:equatable/equatable.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {

  final _authRepo = getIt.get<AuthRepo>();

  AuthBloc() : super(AuthInitial()) {
    on<SignUpEvent>(signUpEvent);
    on<SignInEvent>(signInEvent);
    on<SocialSignUpEvent>(socialSignUpEvent);
    on<SocialSignInEvent>(socialSignInEvent);
    on<SendOtpEvent>(sendOtpEvent);
    on<VerifyOtpEvent>(verifyOtpEvent);
    on<EditProfileEvent>(editProfileEvent);
    on<DeleteAccountEvent>(deleteAccEvent);
  }

  FutureOr<void> signUpEvent(SignUpEvent event, Emitter<AuthState> emit) async {
    try {
      emit(SignUpLoadingState());
      Either<String, SignUpData> response = await _authRepo.signUp(reqData: event.reqData);
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error, isError: true);
          emit(SignUpErrorState(error: error));
          return;
        },
        (signUpResponse) {
          /*Constant.currentUser = signUpResponse; // Update current user
          Constant.clientToken = Constant.currentUser?.jwtToken ?? '';
          SharedPref.removePrefData(Constant.keyGuestLoginData); // Clear guest login data
          SharedPref.savePreferenceValue(Constant.keyCurrentUserData, signUpResponse.toJson()); // Save current user data*/
          emit(SignUpCompleteState(signUpResponse: signUpResponse));
        },
      );
    } catch (e) {
      emit(SignUpErrorState(error: e.toString()));
    }
  }

  FutureOr<void> signInEvent(SignInEvent event, Emitter<AuthState> emit) async {
    try {
      emit(SignInLoadingState());
      Either<String, SignUpData> response = await _authRepo.signIn(reqData: event.reqData);
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error, isError: true);
          emit(SignInErrorState(error: error));
          return;
        },
        (signInResponse) {
          Constant.guestData = null;
          Constant.currentUser = signInResponse; // Update current user
          SharedPref.removePrefData(Constant.keyGuestLoginData); // Clear guest login data
          Constant.clientToken = Constant.currentUser?.jwtToken ?? '';
          SharedPref.savePreferenceValue(Constant.keyCurrentUserData, signInResponse.toJson()); // Save current user data
          emit(SignInCompleteState(signInResponse: signInResponse));
        },
      );
    } catch (e) {
      emit(SignInErrorState(error: e.toString()));
    }
  }

  FutureOr<void> socialSignInEvent(SocialSignInEvent event, Emitter<AuthState> emit) async {
    try {
      emit(SocialSignInLoadingState());

      final ({String? email, String idToken}) result;

      if (event.provider == 'google') {
        result = await AppController.signInWithGoogle();
      } else {
        result = await AppController.signInWithApple();
      }

      // printLog(tag: 'signInWithGoogle', msg: idToken);
      if ((result.idToken ?? '').isEmpty) {
        // SharedWidgets.showSnackBar(messageText: AppString.errorMsg);
        emit(SocialSignInErrorState(error: "Sign in failed"));
        return;
      }
      final reqData = SignUpReq(
        provider: event.provider,
        providerToken: result.idToken,
        fcmToken: Constant.fcmToken,
        deviceId: Constant.deviceUniqueId,
        ipAddress: Constant.deviceIpAddress,
        deviceOs: Constant.devicePlatform,
        appVersion: Constant.packageInfo?.version ?? "1.0.0",
      );
      Either<String, SignUpData> response = await _authRepo.socialSignup(reqData: reqData);
      response.fold(
        (error) {
          Get.closeCurrentSnackbar();
          emit(SocialSignInErrorState(error: error));
          return;
        },
        (signUpResponse) async {
          Constant.guestData = null;
          Constant.currentUser = signUpResponse; // Update current user
          SharedPref.removePrefData(Constant.keyGuestLoginData); // Clear guest login data
          Constant.clientToken = Constant.currentUser?.jwtToken ?? '';
          SharedPref.savePreferenceValue(Constant.keyCurrentUserData, signUpResponse.toJson()); // Save current user data
          emit(SocialSignInCompleteState(
            signUpResponse: signUpResponse,
            isSocialSignUp: true,
          ));
        },
      );
    } catch (e) {
      emit(SocialSignInErrorState(error: e.toString()));
    }
  }

  FutureOr<void> socialSignUpEvent(SocialSignUpEvent event, Emitter<AuthState> emit) async {
    try {
      emit(SocialSignUpLoadingState());
      final ({String? email, String idToken}) result;
      if (event.provider == 'google') {
        result = await AppController.signInWithGoogle();
      } else {
        result = await AppController.signInWithApple();
      }

      printLog(tag: 'c', msg: result.idToken);
      if (result.idToken.isEmpty) {
        // SharedWidgets.showSnackBar(messageText: AppString.errorMsg);
        emit(SignUpErrorState(error: "Sign in failed", isSocialSignUp: true));
        return;
      }
      final reqData = SignUpReq(
        provider: event.provider,
        providerToken: result.idToken,
        fcmToken: Constant.fcmToken,
        deviceId: Constant.deviceUniqueId,
        ipAddress: Constant.deviceIpAddress,
        deviceOs: Constant.devicePlatform,
        appVersion: Constant.packageInfo?.version ?? "1.0.0",
      );
      Either<String, SignUpData> response = await _authRepo.socialSignup(reqData: reqData);
      response.fold(
        (error) {
          // SharedWidgets.showSnackBar(messageText: error);
          emit(SignUpErrorState(error: error, isSocialSignUp: true));
          return;
        },
        (signUpResponse) async {
          Constant.guestData = null;
          Constant.currentUser = signUpResponse; // Update current user
          SharedPref.removePrefData(Constant.keyGuestLoginData); // Clear guest login data
          Constant.clientToken = Constant.currentUser?.jwtToken ?? '';
          SharedPref.savePreferenceValue(Constant.keyCurrentUserData, signUpResponse.toJson()); // Save current user data
          emit(SignUpCompleteState(
            signUpResponse: signUpResponse,
            isSocialSignUp: true,
          ));
        },
      );
    } catch (e) {
      emit(SignUpErrorState(error: e.toString(), isSocialSignUp: true));
    }
  }

  FutureOr<void> sendOtpEvent(SendOtpEvent event, Emitter<AuthState> emit) async {
    try {
      emit(SendOtpLoadingState(isSendingOnEmail: event.isSendingOnEmail));
      Either<String, SendOtpResponse> response = await _authRepo.sendOtp(identifier: event.identifier);
      response.fold(
         (error) {
          // SharedWidgets.showSnackBar(messageText: error, isError: true);
          SharedWidgets.showSnackBar(
            messageText: event.isSendingOnEmail
                ? 'Your email is not registered. Please sign up to continue.'
                : 'Your mobile number is not registered. Please sign up to continue.',
            isError: true,
          );
          emit(SendOtpErrorState(error: error));
          return;
        },
        (sendOtpResponse) {
          emit(SendOtpCompleteState(
            sendOtpResponse: sendOtpResponse,
            signUpData: event.signUpData,
            isSendingOnEmail: event.isSendingOnEmail
          ));
        },
      );
    } catch (e) {
      emit(SendOtpErrorState(error: e.toString()));
    }
  }

  FutureOr<void> verifyOtpEvent(VerifyOtpEvent event, Emitter<AuthState> emit) async {
    try {
      emit(VerifyOtpLoadingState());
      Either<String, ApiResponse> response = await _authRepo.verifyOtp(
        identifier: event.identifier,
        otp: event.otp
      );
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error, isError: true);
          emit(VerifyOtpErrorState(error: error));
          return;
        },
        (verifyOtpResponse) {
          if (verifyOtpResponse.status) {
            if (event.signUpData != null) {
              Constant.guestData = null;
              Constant.currentUser = event.signUpData; // Update current user
              SharedPref.removePrefData(Constant.keyGuestLoginData); // Clear guest login data
              Constant.clientToken = Constant.currentUser?.jwtToken ?? '';
              SharedPref.savePreferenceValue(Constant.keyCurrentUserData, event.signUpData!.toJson()); // Save current user data
            }
            emit(VerifyOtpCompleteState());
          } else {
            emit(VerifyOtpErrorState(error: verifyOtpResponse.message));
          }
        },
      );
    } catch (e) {
      emit(VerifyOtpErrorState(error: e.toString()));
    }
  }

  FutureOr<void> editProfileEvent(EditProfileEvent event, Emitter<AuthState> emit) async {
    try {
      emit(EditProfileLoadingState());
      Either<String, ApiResponse> response = await _authRepo.editProfile(reqData: event.reqData);
      response.fold(
        (error) {
          SharedWidgets.showSnackBar(messageText: error);
          // emit(EditProfileErrorState(error: error));
          emit(EditProfileCompleteState(msg: error, isSuccess: false));
          // return;
        },
        (editProfileResponse) {
          if (editProfileResponse.status) {
            SignUpData currentUser = Constant.currentUser!;
            if (!(event.currentUserData.isEmailVerified ?? false)) {
              currentUser.email = event.reqData.email ?? '';
            }
            if (!(event.currentUserData.isMobileVerified ?? false)) {
              currentUser.mobileCode = event.reqData.mobileCode ?? '';
              currentUser.mobileNumber = event.reqData.mobileNumber ?? '';
            }
            currentUser.fullName = event.reqData.userName ?? '';
            Constant.currentUser = currentUser; // Update current user
            SharedPref.savePreferenceValue(Constant.keyCurrentUserData, currentUser.toJson()); // Update current user data
            emit(EditProfileCompleteState(msg: editProfileResponse.message, isSuccess: true));
          } else {
            emit(EditProfileCompleteState(msg: editProfileResponse.message, isSuccess: false));
          }
        },
      );
    } catch (e) {
      emit(EditProfileErrorState(error: e.toString()));
    }
  }

  FutureOr<void> deleteAccEvent(DeleteAccountEvent event, Emitter<AuthState> emit) async {
    try {
      emit(DeleteAccountLoadingState());

      final response = await _authRepo.deleteAccount(userId: event.userId);

      if (response.isLeft()) {
        final error = response.fold((l) => l, (r) => '');
        SharedWidgets.showSnackBar(messageText: error, isError: true);
        emit(DeleteAccountErrorState(error: error));
        return;
      }

      final deleteAccResponse = response.fold((l) => null, (r) => r)!;

      if (deleteAccResponse.status) {
        final deviceUniqueId = await AppController.getDeviceUniqueId() ?? '';
        // final localIp = await AppController.getLocalIp();
        final packageInfoModel = await AppController.getPackageInfo();

        final guestLoginReq = GuestLoginReq(
          fcmToken: Constant.fcmToken,
          deviceId: deviceUniqueId,
          ipAddress: Constant.deviceIpAddress,
          deviceOs: Platform.isIOS ? 'ios' : 'android',
          appVersion: packageInfoModel.version ?? '1.0.0',
        );

        await SharedPref.clearAllSharedPrefs();
        Constant.currentUser = null;

        Constant.guestData = await AppController.guestLoginApi(reqData: guestLoginReq);

        Constant.clientToken = Constant.guestData?.jwtToken ?? '';
        Constant.isGuestLogin = true;
        await SharedPref.savePreferenceValue(
          Constant.keyGuestLoginData,
          Constant.guestData ?? GuestSessionResponse(),
        );

        emit(DeleteAccountCompleteState(msg: deleteAccResponse.message));
      } else {
        emit(DeleteAccountErrorState(error: deleteAccResponse.message));
      }
    } catch (e) {
      emit(DeleteAccountErrorState(error: e.toString()));
    }
  }

}
