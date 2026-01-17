import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

import 'AuthRepo.dart';

class AuthRepoImpl implements AuthRepo {

  @override
  Future<Either<String, SignUpData>> signUp({required SignUpReq reqData}) async {
    return handleApiResponse<SignUpData>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.signUpUrl,
        requestModel: reqData,
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return SignUpData.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, SignUpData>> signIn({required SignInReq reqData}) async {
    return handleApiResponse<SignUpData>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.signInUrl,
        requestModel: reqData,
        authorized: false
      ),
      isLogResponse: true,
      fromJson: (json) {
        return SignUpData.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, SignUpData>> socialSignup({required SignUpReq reqData}) {
    return handleApiResponse<SignUpData>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.socialSignUpUrl,
        requestModel: reqData,
      ),
      isLogResponse: true,
      fromJson: (json) {
        return SignUpData.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, SendOtpResponse>> sendOtp({required String identifier,}) {
    return handleApiResponse<SendOtpResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.sendOtpUrl,
        requestModel: {
          'identifier': identifier,
          'device_id': Constant.deviceUniqueId
        },
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return SendOtpResponse.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, ApiResponse>> verifyOtp({required String identifier, required String otp}) {
    return handleApiResponse<ApiResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.verifyOtpUrl,
        requestModel: {
          'identifier': identifier,
          'otp': otp,
        },
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return ApiResponse.fromJson(json, (p0) => null);
      },
    );
  }

  @override
  Future<Either<String, ApiResponse>> editProfile({required EditProfileReq reqData}) {
    return handleApiResponse<ApiResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.editProfileUrl,
        requestModel: reqData,
        hideErrMsg: true
      ),
      isLogResponse: true,
      fromJson: (json) {
        return ApiResponse.fromJson(json, (p0) => null);
      },
    );
  }

  @override
  Future<Either<String, ApiResponse>> deleteAccount({required String userId}) {
    return handleApiResponse<ApiResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.deleteAccountUrl,
        requestModel: {
          'user_id': userId,
        },
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return ApiResponse.fromJson(json, (p0) => null);
      },
    );
  }

}