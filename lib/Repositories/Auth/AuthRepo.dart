import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Utils/Either.dart';

abstract class AuthRepo {
  Future<Either<String, SignUpData>> signUp({required SignUpReq reqData});
  Future<Either<String, SignUpData>> signIn({required SignInReq reqData});
  Future<Either<String, SignUpData>> socialSignup({required SignUpReq reqData});
  Future<Either<String, SendOtpResponse>> sendOtp({required String identifier});
  Future<Either<String, ApiResponse>> verifyOtp({required String identifier, required String otp});
  Future<Either<String, ApiResponse>> editProfile({required EditProfileReq reqData});
  Future<Either<String, ApiResponse>> deleteAccount({required String userId});
}