import 'package:intl/intl.dart';

class DateFormats {
  static final DateFormat istFormat = DateFormat("dd-MM-yyyy hh:mm ('IST')");
  static final DateFormat patternDateFormate = DateFormat("dd-MM-yyyy HH:mm");
  static final DateFormat ddMmIst = DateFormat("hh:mm ('IST')");
  static final DateFormat hhMm = DateFormat("hh:mm a");
  static final DateFormat dateAtTime = DateFormat("dd-MM-yyyy 'at' hh:mm a");
}