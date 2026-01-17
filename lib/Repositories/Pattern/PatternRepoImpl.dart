import 'package:css_flutter/Api/ApiCalls.dart';
import 'package:css_flutter/Api/ApiList.dart';
import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Repositories/Pattern/PatternRepo.dart';
import 'package:css_flutter/Utils/Either.dart';

class PatternRepoImpl implements PatternRepo {
  @override
  Future<Either<String, PatternListResponseData>> fetchPatterStockList({required PatternStockListReq reqData}) {
    return handleApiResponse<PatternListResponseData>(
      apiCall: ApiCalls.callApiData(
          url: ApiList.getPatternStockListUrl,
          requestModel: reqData
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return PatternListResponseData.fromJson(json);
      },
    );
  }

}