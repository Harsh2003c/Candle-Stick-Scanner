import 'package:css_flutter/Utils/Constant.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class CustomCacheManager extends CacheManager {
  static const key = "customCacheKey";

  static final CustomCacheManager _instance = CustomCacheManager._();

  factory CustomCacheManager() {
    return _instance;
  }

  CustomCacheManager._()
      : super(
    Config(
      key,
      stalePeriod: Constant.cachingPeriod, // Cache expires after given duration
      maxNrOfCacheObjects: 2000, // Limit the number of cache objects
    ),
  );
}