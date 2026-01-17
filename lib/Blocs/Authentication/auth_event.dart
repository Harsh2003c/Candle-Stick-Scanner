part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
}

class SignUpEvent extends AuthEvent {
  final SignUpReq reqData;

  const SignUpEvent({required this.reqData});

  @override
  List<Object> get props => [reqData];
}

class SignInEvent extends AuthEvent {
  final SignInReq reqData;

  const SignInEvent({required this.reqData});

  @override
  List<Object> get props => [reqData];
}

class SocialSignUpEvent extends AuthEvent {
  //TODO: Bases on Google/Apple login -> 'google' or 'apple'
  final String provider;

  const SocialSignUpEvent({
    required this.provider,
  });

  @override
  List<Object> get props => [provider];
}

class SocialSignInEvent extends AuthEvent {
  //TODO: Bases on Google/Apple login -> 'google' or 'apple'
  final String provider;

  const SocialSignInEvent({
    required this.provider,
  });

  @override
  List<Object> get props => [provider];
}

class SendOtpEvent extends AuthEvent {
  final String identifier;
  final SignUpData? signUpData;
  final bool isSendingOnEmail;

  const SendOtpEvent({
    required this.identifier,
    this.signUpData,
    this.isSendingOnEmail = false,
  });

  @override
  List<Object> get props => [identifier];
}

class VerifyOtpEvent extends AuthEvent {
  final String identifier;
  final String otp;
  final SignUpData? signUpData;

  const VerifyOtpEvent({
    required this.identifier,
    required this.otp,
    this.signUpData,
  });

  @override
  List<Object> get props => [identifier, otp];
}

class EditProfileEvent extends AuthEvent {
  final SignUpData currentUserData;
  final EditProfileReq reqData;

  const EditProfileEvent({
    required this.reqData,
    required this.currentUserData,
  });

  @override
  List<Object> get props => [reqData];
}

class DeleteAccountEvent extends AuthEvent {
  final String userId;

  const DeleteAccountEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}