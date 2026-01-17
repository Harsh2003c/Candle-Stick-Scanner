import 'package:flutter/services.dart';

class DecimalTextInputFormatter extends TextInputFormatter {
  final int? decimalRange;

  DecimalTextInputFormatter({this.decimalRange})
      : assert(decimalRange == null || decimalRange >= 0);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // ✅ Case 1: Unlimited decimals if decimalRange is null
    if (decimalRange == null) {
      final regex = RegExp(r'^\d*\.?\d*$');
      if (regex.hasMatch(newValue.text)) {
        return newValue;
      }
      return oldValue;
    }

    // ✅ Case 2: Only integers allowed if decimalRange == 0
    if (decimalRange == 0) {
      final regex = RegExp(r'^\d*$');
      if (!regex.hasMatch(newValue.text)) {
        return oldValue;
      }
      return newValue;
    }

    // ✅ Case 3: Restrict to given decimal places
    final regex = RegExp(r'^\d*\.?\d{0,' + decimalRange.toString() + r'}$');
    if (regex.hasMatch(newValue.text)) {
      return newValue;
    }
    return oldValue;
  }
}