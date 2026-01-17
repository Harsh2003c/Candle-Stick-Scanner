import 'package:css_flutter/Api/ApiCalls.dart';
import 'package:css_flutter/Api/ApiList.dart';
import 'package:css_flutter/Api/ResponseModels/DayBreakOut/DayBreakOutResponseModels.dart';
import 'package:css_flutter/Repositories/DayBreakOutAnd52Wk/DayBreakOutRepo.dart';
import 'package:css_flutter/Utils/Either.dart';

class DayBreakOutRepoImpl implements DayBreakOutRepo {
  @override
  Future<Either<String, DayBreakOutResponse>> fetchDayBreakoutList({required String type, required String exchangeCode}) {
    return handleApiResponse<DayBreakOutResponse>(
      apiCall: ApiCalls.callApiData(
          url: ApiList.getDayBreakoutListUrl,
          requestModel: {
            'type': type,
            'exchange_code': exchangeCode
          }
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return DayBreakOutResponse.fromJson(json);
      },
    );
  }

  @override
  Future<Either<String, List<TimeFrameData>>> fetchCandleData({required String exchangeCode, required String symbol}) {
    return handleListApiResponse<TimeFrameData>(
      apiCall: ApiCalls.callApiData(
          url: ApiList.getCandleDataUrl,
          requestModel: {
            'ExchangeCode': exchangeCode,
            'Symbol': symbol,
          }
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return TimeFrameData.fromJson(json);
      },
    );
  }

}