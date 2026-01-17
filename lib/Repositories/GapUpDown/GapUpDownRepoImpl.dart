import 'package:css_flutter/Api/ApiCalls.dart';
import 'package:css_flutter/Api/ApiList.dart';
import 'package:css_flutter/Api/ResponseModels/GapUpDown/GapUpDownResponseModels.dart';
import 'package:css_flutter/Repositories/GapUpDown/GapUpDownRepo.dart';
import 'package:css_flutter/Utils/Either.dart';

class GapUpDownRepoImpl implements GapUpDownRepo {
  @override
  Future<Either<String, GapUpDownData>> fetchGapUpDownList({required String exchangeCode}) {
    return handleApiResponse<GapUpDownData>(
      apiCall: ApiCalls.callApiData(
          url: ApiList.getGapUpDownListUrl,
          requestModel: {
            'exchange_code': exchangeCode
          }
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return GapUpDownData.fromJson(json);
      },
    );
  }

}