import 'package:css_flutter/Api/ApiCalls.dart';
import 'package:css_flutter/Api/ApiList.dart';
import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/PriceAlerts/PriceAlertsApiResponses.dart';
import 'package:css_flutter/Repositories/PriceAlert/PriceAlertRepo.dart';
import 'package:css_flutter/Utils/Either.dart';

class PriceAlertRepoImpl implements PriceAlertRepo {

  @override
  Future<Either<String, List<AlertListResponse>>> fetchPriceAlertList({required String userId}) {
    return handleListApiResponse<AlertListResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.getPriceAlertListUrl,
        requestModel: {
          'user_id': userId,
        }
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return AlertListResponse.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, List<SymbolListResponse>>> fetchSymbolList({required String exchangeId}) {
    return handleListApiResponse<SymbolListResponse>(
      apiCall: ApiCalls.callApiData(
          url: ApiList.getSymbolListUrl,
          requestModel: {
            'exchange_code': exchangeId,
          }
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return SymbolListResponse.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, AlertListResponse>> createPriceAlert({required CreatePriceAlertReq reqData}) {
    return handleApiResponse<AlertListResponse>(
      apiCall: ApiCalls.callApiData(
          url: ApiList.createPriceAlertUrl,
          requestModel: reqData
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return AlertListResponse.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, ApiResponse>> deletePriceAlert({required String id}) {
    return handleApiResponse<ApiResponse>(
      apiCall: ApiCalls.callApiData(
        url: ApiList.deletePriceAlertUrl,
        requestModel: {
          'id': id,
        },
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return ApiResponse.fromJson(json, (p0) => null);
      },
    );
  }
  
}