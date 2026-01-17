import 'package:intl/intl.dart';

extension SafeStringGetter<T> on T? {
  /// Returns a non-null, non-empty string from nested properties, or fallback if null/empty.
  String stringOr(String? Function(T obj) propertySelector, {String fallback = ''}) {
    if (this == null) return fallback;
    final value = propertySelector(this as T);
    return value?.isNotEmpty == true ? value! : fallback;
  }

  /// Returns true if the nested property is not null and not empty.
  bool hasString(String? Function(T obj) propertySelector) {
    if (this == null) return false;
    final value = propertySelector(this as T);
    return value?.isNotEmpty == true;
  }
}

extension StringDateFormatExtension on String {
  String formatDate(DateFormat outputFormat) {
    try {
      return outputFormat.format(DateTime.parse(this).toLocal());
    } catch (e) {
      return this;
    }
  }
}

extension NumExtensions on num {
  bool get isInt => (this % 1) == 0;
}

extension ReverseList<T> on List<T> {
  List<T> get reversedList => reversed.toList();
}
