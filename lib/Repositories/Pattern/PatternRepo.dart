import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Utils/Either.dart';

abstract class PatternRepo {
  Future<Either<String, PatternListResponseData>> fetchPatterStockList({required PatternStockListReq reqData});
}