import 'package:css_flutter/Utils/AppStrings.dart';
import 'package:flutter/cupertino.dart';

class ValidationHelper {
  static String? checkEmailValidation(BuildContext context, String value) {
    if (value.isEmpty) {
      return AppString.errEmail;
    } else if (value.isNotEmpty && !Regex.email.hasMatch(value.trim())) {
      return AppString.errInvalidEmail;
    } else {
      return null;
    }
  }

  static String? checkMobileNoValidation(BuildContext context, String value) {
    if (value.isEmpty) {
      return AppString.errMobileNumber;
    } else if (value.length < 10) {
      return AppString.errMobileNumberMinLength;
    } else {
      return null;
    }
  }

  static String? checkBlankValidation(BuildContext context, String value, String errMsg) {
    if (value.isEmpty) {
      return errMsg;
    } else {
      return null;
    }
  }

  static String? checkPasswordValidation(BuildContext context, String value, String errorMessageKey) {
    if (value.isEmpty) {
      return AppString.errPassword;
    } else if (value.toString().trim().length < 8) {
      return AppString.errPasswordRegexMismatch;
    } else if (!Regex.password.hasMatch(value)) {
      return AppString.errPasswordRegexMismatch;
    } else {
      return null;
    }
  }

  static String? checkConfirmPasswordValidation(BuildContext context, String value, String passwordMatch) {
    if (value.isEmpty) {
      return AppString.errConfirmPassword;
    } else if (value.isNotEmpty && value != passwordMatch) {
      return AppString.errMisMatchPassword;
    } else {
      return null;
    }
  }

}

class Regex {
  static final userName = RegExp("[a-zA-Z0-9_.-]");

  static final email = RegExp(r'^([\w-]|(?<!\.)\.)+[a-zA-Z0-9]@[a-zA-Z0-9]([\w\-]+)((\.([a-zA-Z]){2,9})+)$');

  static final password = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[#$^+=!*()@%&]).{8,}$'); //

  static final onlyCharacter = RegExp("[a-zA-Z ]");

  static final alphaNumeric = RegExp("[a-zA-Z0-9]");

  static final onlyDigits = RegExp("[0-9]");

  static final onlyDigitsWithDot = RegExp("[0-9.]");

  static final bicSwift = RegExp(r"^[A-Z]{4}[A-Z]{2}[A-Z0-9]{2}([A-Z0-9]{3})?$");

  static final onlyDigitsWithDecimal = RegExp("[0-9.]");
}
