import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Api/ResponseModels/PriceAlerts/PriceAlertsApiResponses.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:event/event.dart';

class Constant {

  static bool isBackPressed = false;

  static const String keyToken = "token";

  static RemoteMessage? notificationData;

  static String clientToken = '';
  static String fcmToken = '';

  static String deviceUniqueId = '';
  static String deviceIpAddress = '';

  static String get devicePlatform => Platform.isIOS ? 'ios' : 'android';

  static PackageInfoModel? packageInfo;

  static bool isGuestLogin = false;

  //TODO: Logging Flag
  static bool isLogVisible = true;

  //TODO: To Enable/Disable Ads
  static bool isAdBlocked = false;

  static int interstitialClickCount = 0;
  static int totalCreatedNotificationsCount = 0;
  static int maxNotificationLimit = 10;

  static double appBarHeight = AppBar().preferredSize.height;
  static double appBarWidth = AppBar().preferredSize.width;
  static EdgeInsets appPadding = EdgeInsets.symmetric(vertical: 15, horizontal: 15);
  static EdgeInsets appBarActionsPadding = EdgeInsets.only(right: 15);

  //TODO: To Enable/Disable Image Caching
  static bool isCachedImage = true;

  //TODO : Time period for image will be stored in cache (days)
  static Duration cachingPeriod = const Duration(days: 365);

  //TODO: App Data
  static GetAppDataResponse? getAppDataResponse;
  static SubscriptionPlanDataResponse? subscriptionPlanDetails;
  static List<Scanners> scanners = [];
  static List<Patterns> patterns = [];
  static List<TimeFrame> timeFrames = [];
  static List<BannerAdData> adDataList = [];

  //TODO: Guest Session Data
  static GuestSessionResponse? guestData;

  //TODO: Current User Data
  static SignUpData? currentUser;

  static ProductDetails? subscriptionDetails;

  static String jwtSecretKey = 'candlestickscanner2025@adminBackOfficeUser\$wF7zY#eP2LmV!4x8bD9n\$XrS1lq7zK0PjR';

  //TODO: SharedPref Keys
  static const String keyGuestLoginData = "guestLoginData";
  static const String keyCurrentUserData = "currentUserData";
  static const String keyLastOtpSentOn = "keyLastOtpSentOn";
  static const String keyPatternFilterList = "keyPatternFilterList";
  static const String keyFirstTimeAppOpen = "keyFirstTimeAppOpen";

  //TODO: Mobile Codes
  static List<MobileCodeResponse> mobileCodes = [];

  //TODO: Exchange List
  static List<ExchangeListResponse> exchangeList = [];

  //TODO: Symbol List
  static List<SymbolListResponse> symbolList = [];

  //TODO: Pattern Filter List
  static List<PatternFilterData> patternFilterList = [];

  static Event<Value<int>> manageAppBarVisibilityEvent = Event<Value<int>>();
  static Event<Value<int>> subscriptionChangesEvent = Event<Value<int>>();

  static String get getUserId {
    String userId = '';
    if (guestData != null) {
      userId = guestData?.userId ?? '';
    }
    else if (currentUser != null) {
      userId = currentUser?.userId ?? '';
    }
    return userId;
  }

  //TODO: Unlocked Features
  static Map<String, DateTime> unlockedFeatures = {};
  //TODO: Duration for which feature will be unlocked
  static Duration featureUnlockDuration = const Duration(minutes: 0);

  //TODO : Ad Location Keys
  static const String homeAppBar = 'home_app_bar';
  static const String homeList = 'home_list_view';
  static const String homeInterstitialAd = 'scanner_video_ad';
  static const String homeRewardAd = 'scanner_reward_ad';
  static const String fiftyTwoWeek = '52_wk';
  static const String dayBreakOut = 'day_breakout';
  static const String topMovers = 'top_movers';
  static const String gapUpDown = 'gap_up_down_ads';
  static const String patternList = 'pattern_list';
  static const String patternListInterstitialAd = 'pattern_video_ad';
  static const String patternInfoInterstitialAd = 'pattern_info_video_ad';
  static const String patternCallsListInterstitialAd = 'pattern_call_video_ad';
  static const String patternListRewardAd = 'pattern_reward_ad';
  static const String patternCallsList = 'pattern_calls_list';
  static const String patternCallDetailBottom = 'pattern_call_detail_top';
  static const String patternCallDetailOhlc = 'pattern_call_detail_ohlc';
  static const String patternDetails = 'pattern_details';
  static const String patternDetailsBottom = 'pattern_detail_top';
  static const String scannerDetailsTop = 'scanner_detail_top';
  static const String scannerDetailsInterstitialAd = 'scanner_info_video_ad';
  static const String scannerSymbolDetailsInterstitialAd = 'scanner_symbol_video_ad';
  static const String scannerSymbolDetail = 'scanner_details';
  static const String topGlDetailBottom = 'top_gl_detail_bottom';
  static const String notificationList = 'notification_list';

}

enum BannerAdSize {
  small,
  medium,
  large,
  fullBanner,
  expanded,
}