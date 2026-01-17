import 'package:css_flutter/Api/ResponseModels/GapUpDown/GapUpDownResponseModels.dart';
import 'package:css_flutter/Utils/Either.dart';

abstract class GapUpDownRepo {
  Future<Either<String, GapUpDownData>> fetchGapUpDownList({required String exchangeCode});
}