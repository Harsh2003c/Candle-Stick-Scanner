import 'package:css_flutter/Api/ResponseModels/TopGainerLoser/TopGainerLoseResponseModels.dart';
import 'package:css_flutter/Utils/Either.dart';

abstract class TopGainerLoserRepo {
  Future<Either<String, TopGainerLoserData>> fetchGainerLoserList({required String exchangeCode});
}