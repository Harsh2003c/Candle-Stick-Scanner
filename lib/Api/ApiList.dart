class ApiList {

  //TODO: Staging Base URL
  // static const String domain = "https://developer.api.candlestickscanner.com/";
  static const String domain = "https://csswebapi.multiicon.in/";

  static const String baseUrl = "${domain}api/";

  //TODO: Get App Data
  static const String getAppDataUrl = "${baseUrl}AppInit/getAppData";
  static const String getSubscriptionPlanDetailsUrl = "${baseUrl}AppInit/getSubscriptionPlan";
  static const String getIp = "${baseUrl}auth/getIp";

  //TODO: Guest Login URL
  static const String guestLoginUrl = "${baseUrl}auth/guestSession";


  //TODO: Regenerate Token URL
  static const String regenerateTokenUrl = "${baseUrl}auth/regenerateToken";
  //TODO: Get Mobile Codes URL
  static const String getMobileCodesUrl = "${baseUrl}auth/getCountryCodes";
  //TODO: Sign Up URL
  static const String signUpUrl = "${baseUrl}auth/signup";
  //TODO: Sign In URL
  static const String signInUrl = "${baseUrl}auth/signin";
  //TODO: Social Sign Up URL
  static const String socialSignUpUrl = "${baseUrl}auth/socialSignup";
  //TODO: Send OTP URL
  static const String sendOtpUrl = "${baseUrl}auth/generateOtp";
  //TODO: Verify OTP URL
  static const String verifyOtpUrl = "${baseUrl}auth/verifyOtp";
  //TODO: Delete Account URL
  static const String deleteAccountUrl = "${baseUrl}auth/deleteUser";
  //TODO: Edit Profile URL
  static const String editProfileUrl = "${baseUrl}auth/editProfile";
  //TODO: Create Subscription Plan URL
  static const String createSubscriptionPlanUrl = "${baseUrl}auth/createPurchasePlan";

  //TODO: Exchange List URL
  static const String getExchangeListUrl = "${baseUrl}symbol/getExchangeCombo";
  //TODO: Get Symbol List URL
  static const String getSymbolListUrl = "${baseUrl}symbol/getSymbolCombo";

  //TODO: Get Price Alert List URL
  static const String getPriceAlertListUrl = "${baseUrl}PriceAlerts/getAlerts";
  //TODO: Create Price Alert URL
  static const String createPriceAlertUrl = "${baseUrl}PriceAlerts/createAlert";
  //TODO: Delete Price Alert URL
  static const String deletePriceAlertUrl = "${baseUrl}PriceAlerts/deleteAlert";

  //TODO: Get Notification URL
  static const String getNotificationListUrl = "${baseUrl}Notification/getNotification";
  //TODO: Get Triggered Notification URL
  static const String getTriggeredNotificationListUrl = "${baseUrl}Notification/getTriggerNotification";
  //TODO: Create Notification Alert URL
  static const String createNotificationAlert = "${baseUrl}Notification/createAlert";
  //TODO: Toggle Notification URL
  static const String toggleNotificationUrl = "${baseUrl}Notification/updateAlertStatus";
  //TODO: Delete Notification URL
  static const String deleteNotificationUrl = "${baseUrl}Notification/deleteAlert";

  //TODO: Get Day Breakout List URL
  static const String getDayBreakoutListUrl = "${baseUrl}symbol/getBreakoutList";
  //TODO: Get Candle Data URL
  static const String getCandleDataUrl = "${baseUrl}symbol/GetCandlesData";
  //TODO: Get Top Gainer-Loser List URL
  static const String getTopGainerLoserListUrl = "${baseUrl}symbol/getGainerLoserList";
  //TODO: Get Gap Up-Down List URL
  static const String getGapUpDownListUrl = "${baseUrl}symbol/getGapUpDown";

  //TODO: Get Pattern Stock List URL
  static const String getPatternStockListUrl = "${baseUrl}symbol/patternCalls";
}