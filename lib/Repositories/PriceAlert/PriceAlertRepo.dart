import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/PriceAlerts/PriceAlertsApiResponses.dart';
import 'package:css_flutter/Utils/Either.dart';

abstract class PriceAlertRepo {
  Future<Either<String, List<AlertListResponse>>> fetchPriceAlertList({required String userId});
  Future<Either<String, List<SymbolListResponse>>> fetchSymbolList({required String exchangeId});
  Future<Either<String, AlertListResponse>> createPriceAlert({required CreatePriceAlertReq reqData});
  Future<Either<String, ApiResponse>> deletePriceAlert({required String id});
}