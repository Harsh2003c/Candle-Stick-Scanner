import 'package:css_flutter/Api/ResponseModels/DayBreakOut/DayBreakOutResponseModels.dart';
import 'package:css_flutter/Utils/Either.dart';

abstract class DayBreakOutRepo {
  Future<Either<String, DayBreakOutResponse>> fetchDayBreakoutList({required String type, required String exchangeCode});
  Future<Either<String, List<TimeFrameData>>> fetchCandleData({required String exchangeCode, required String symbol});
}