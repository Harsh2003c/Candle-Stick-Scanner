import 'package:css_flutter/Api/ResponseModels/TopGainerLoser/TopGainerLoseResponseModels.dart';
import 'package:css_flutter/Repositories/TopGainerLoser/TopGainerLoserRepo.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';

class TopGainerLoserRepoImpl implements TopGainerLoserRepo {
  @override
  Future<Either<String, TopGainerLoserData>> fetchGainerLoserList({required String exchangeCode}) {
    return handleApiResponse<TopGainerLoserData>(
      apiCall: ApiCalls.callApiData(
          url: ApiList.getTopGainerLoserListUrl,
          requestModel: {
            'exchange_code': exchangeCode
          }
      ),
      // isLogResponse: true,
      fromJson: (json) {
        return TopGainerLoserData.fromJson(json);
      },
    );
  }

}