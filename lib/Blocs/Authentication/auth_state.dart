part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();
}

final class AuthInitial extends AuthState {
  @override
  List<Object> get props => [];
}

class SignUpLoadingState extends AuthState {
  @override
  List<Object> get props => [];
}

class SocialSignUpLoadingState extends AuthState {
  @override
  List<Object> get props => [];
}

class SignUpCompleteState extends AuthState {
  final SignUpData? signUpResponse;
  final bool isSocialSignUp;

  const SignUpCompleteState({
    this.signUpResponse,
    this.isSocialSignUp = false,
  });

  @override
  List<Object?> get props => [signUpResponse];
}

class SignUpErrorState extends AuthState {
  final String error;
  final bool isSocialSignUp;

  const SignUpErrorState({
    required this.error,
    this.isSocialSignUp = false,
  });

  @override
  List<Object> get props => [error];
}

class SignInLoadingState extends AuthState {
  @override
  List<Object> get props => [];
}

class SignInCompleteState extends AuthState {
  final SignUpData? signInResponse;

  const SignInCompleteState({this.signInResponse});

  @override
  List<Object?> get props => [signInResponse];
}

class SignInErrorState extends AuthState {
  final String error;

  const SignInErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

class SocialSignInLoadingState extends AuthState {
  @override
  List<Object> get props => [];
}

class SocialSignInCompleteState extends AuthState {
  final SignUpData? signUpResponse;
  final bool isSocialSignUp;

  const SocialSignInCompleteState({
    this.signUpResponse,
    this.isSocialSignUp = false,
  });

  @override
  List<Object?> get props => [signUpResponse];
}

class SocialSignInErrorState extends AuthState {
  final String error;

  const SocialSignInErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

class SendOtpLoadingState extends AuthState {
  final bool isSendingOnEmail;

  const SendOtpLoadingState({this.isSendingOnEmail = false});

  @override
  List<Object> get props => [isSendingOnEmail];
}

class SendOtpCompleteState extends AuthState {
  final SendOtpResponse sendOtpResponse;
  final SignUpData? signUpData;
  final bool isSendingOnEmail;

  const SendOtpCompleteState({
    required this.sendOtpResponse,
    this.signUpData,
    this.isSendingOnEmail = false,
  });

  @override
  List<Object> get props => [];
}

class SendOtpErrorState extends AuthState {
  final String error;

  const SendOtpErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

class VerifyOtpLoadingState extends AuthState {
  @override
  List<Object> get props => [];
}

class VerifyOtpCompleteState extends AuthState {

  @override
  List<Object> get props => [];
}

class VerifyOtpErrorState extends AuthState {
  final String error;

  const VerifyOtpErrorState({required this.error});

  @override
  List<Object> get props => [error];
}


class DeleteAccountLoadingState extends AuthState {
  @override
  List<Object> get props => [];
}

class DeleteAccountCompleteState extends AuthState {
  final String msg;

  const DeleteAccountCompleteState({required this.msg});

  @override
  List<Object> get props => [msg];
}

class DeleteAccountErrorState extends AuthState {
  final String error;

  const DeleteAccountErrorState({required this.error});

  @override
  List<Object> get props => [error];
}


class EditProfileLoadingState extends AuthState {
  @override
  List<Object> get props => [];
}

class EditProfileCompleteState extends AuthState {
  final bool isSuccess;
  final String msg;

  const EditProfileCompleteState({
    required this.msg,
    required this.isSuccess,
  });

  @override
  List<Object> get props => [msg, isSuccess];
}

class EditProfileErrorState extends AuthState {
  final String error;

  const EditProfileErrorState({required this.error});

  @override
  List<Object> get props => [error];
}
