import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' hide log;

import 'package:android_id/android_id.dart';
import 'package:app_settings/app_settings.dart' as appSettings;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:css_flutter/Api/ResponseModels/ApiResponse.dart';
import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Api/ResponseModels/Pattern/PatternResponseModels.dart';
import 'package:css_flutter/Api/ResponseModels/Subscription/SubscriptionModels.dart';
import 'package:css_flutter/Presentation/Authentication/CompleteProfileBottomSheet.dart';
import 'package:css_flutter/Presentation/Authentication/SignInBottomSheet.dart';
import 'package:css_flutter/Presentation/Authentication/SignUpBottomSheet.dart';
import 'package:css_flutter/Presentation/Authentication/VerifyOtpBottomSheet.dart';
import 'package:css_flutter/Presentation/CommonBottomSheets/RewardAdConfirmationBottomSheet.dart';
import 'package:css_flutter/Presentation/NoInternetScreen/NoInternetScreen.dart';
import 'package:css_flutter/Presentation/Profile/DeleteAccountBottomSheet.dart';
import 'package:css_flutter/Presentation/Profile/EditProfileBottomSheet.dart';
import 'package:css_flutter/Presentation/Profile/ProfileDetailsBottomSheet.dart';
import 'package:css_flutter/Presentation/Profile/SelectCountryCodeBottomSheet.dart';
import 'package:css_flutter/Presentation/Profile/SignOutBottomSheet.dart';
import 'package:css_flutter/Utils/CustomCacheManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:css_flutter/main.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:uuid/uuid.dart';

void printLog({String tag = "", String msg = "", bool fromCatch = false}) {
  if (Constant.isLogVisible || fromCatch) {
    if (Platform.isIOS) {
      debugPrint("$tag => $msg");
      // log("$tag => $msg");
    } else {
      log("$tag => $msg");
    }
  }
}

class AppController {

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  // static final GoogleSignIn _googleSignIn = GoogleSignIn();

  static Future<File?> fetchCachedImg({required String imgUrl}) async {
    try {
      final CustomCacheManager cacheManager = CustomCacheManager();

      final file = await cacheManager.getFileFromCache(imgUrl);

      // printLog(tag: 'fetchCachedImg - FileLog', msg: '${file?.file.path}');

      if (file == null) {
        final downloadedFile = await cacheManager.downloadFile(imgUrl);
        return downloadedFile.file;
      }

      final now = DateTime.now();
      final expired = now.difference(file.validTill) > Constant.cachingPeriod;

      // printLog(tag: 'fetchCachedImg - ExpirationLog', msg: '$expired');

      if (expired) {
        await cacheManager.removeFile(imgUrl);
        final downloadedFile = await cacheManager.downloadFile(imgUrl);
        return downloadedFile.file;
      } else {
        return file.file;
      }
    } catch (ex, st) {
      // printLog(tag: 'fetchCachedImg - ExceptionLog', msg: '$ex, $st');
    }
    return null;
  }

  static String doubleFormat({required String value, bool asIntFormat = true}) {
    double temp;
    String discount;
    temp = double.tryParse(value) ?? 0;
    discount = temp.toStringAsFixed(2);
    if (asIntFormat) {
      if (discount.split(".")[1] == "00") {
        return discount.split(".")[0];
      } else {
        return discount;
      }
    } else {
      return discount;
    }
  }

  static String changeNumberFormat({required num value, bool isDoubleFormat = true}) {
    if (value.isInt) {
      if (isDoubleFormat) {
        return NumberFormat("#,##0.00", "en_US").format(value);
      } else {
        return NumberFormat("#,##0", "en_US").format(value);
      }
    } else {
      return NumberFormat("#,##0.00", "en_US").format(value);
    }
  }

  //TODO: Check Internet Connection Available
  static Future<bool?> checkInternetConnectivity({bool showMsg = false}) async {
    var connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.mobile)) {
      return true;
    } else if (connectivityResult.contains(ConnectivityResult.wifi)) {
      return true;
    } else if (Platform.isIOS &&
        connectivityResult.contains(ConnectivityResult.ethernet)) {
      return true;
    } else {
      return false;
    }
  }

  //TODO: Listen Internet Connection Changes Throughout App Lifecycle
  static void listenInternetConnectivityChanges() {
    Connectivity().onConnectivityChanged.listen((event) {
      if (!event.contains(ConnectivityResult.mobile) && !event.contains(ConnectivityResult.wifi)) {
        if (Platform.isAndroid) {
          Get.offAll(const NoInternetScreen());
        } else {
          if (!event.contains(ConnectivityResult.ethernet)) {
            Get.offAll(const NoInternetScreen());
          }
        }
      }
    });
  }

  static void showLoginBottomSheet({
    required BuildContext context,
    final Function()? onOtpVerified,
    final Function()? onSignedUpSuccess,
    bool isFromSubscriptionPurchase = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return SignInBottomSheet(
          onOtpVerified: onOtpVerified,
          onSignedUpSuccess: onSignedUpSuccess,
          isFromSubscriptionPurchase: isFromSubscriptionPurchase
        );
      },
    );
  }

  static void showProfileDetailsBottomSheet({
    required BuildContext context,
    final Function()? onSignOut,
    final Function()? onDeleteAcc,
    final Function()? onProfileEdited,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      // isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return ProfileDetailsBottomSheet(
          onSignOut: onSignOut,
          onDeleteAcc: onDeleteAcc,
          onProfileEdited: onProfileEdited,
        );
      },
    );
  }

  static void showEditProfileBottomSheet({
    required BuildContext context,
    bool isDismissable = true,
    final Function()? onProfileEdited,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: isDismissable,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return EditProfileBottomSheet(
          isDismissable: isDismissable,
          onProfileEdited: onProfileEdited,
        );
      },
    );
  }

  static void showSignOutBottomSheet({
    required BuildContext context,
    final Function()? onSignOut,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      // isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return SignOutBottomSheet(onSignOut: onSignOut);
      },
    );
  }

  static void showDeleteAccBottomSheet({
    required BuildContext context,
    final Function()? onDeleteAcc,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      // isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return DeleteAccountBottomSheet(onDeleteAcc: onDeleteAcc);
      },
    );
  }

  static void showSelectCountryCodeBottomSheet({
    required BuildContext context,
    final Function({required MobileCodeResponse selectedCode})? onSelectCode,
    final MobileCodeResponse? selectedCountry,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return SelectCountryCodeBottomSheet(
          onSelectCode: onSelectCode,
          selectedCountry: selectedCountry,
        );
      },
    );
  }

  static void showVerifyOtpBottomSheet({
    required BuildContext context,
    required String codeSentTo,
    bool isEmailVerification = false,
    bool isFromSignUp = false,
    bool isFromSubscriptionPurchase = false,
    final Function()? onOtpVerified,
    final Function()? onSignedUpSuccess,
    final int resendInMinutes = 1,
    final SignUpData? signUpData,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return VerifyOtpBottomSheet(
          codeSentTo: codeSentTo,
          isEmailVerification: isEmailVerification,
          isFromSignUp: isFromSignUp,
          onOtpVerified: onOtpVerified,
          onSignedUpSuccess: onSignedUpSuccess,
          resendInMinutes: resendInMinutes,
          isFromSubscriptionPurchase: isFromSubscriptionPurchase,
          signUpData: signUpData,
        );
      },
    );
  }

  static void showSignUpBottomSheet({
    required BuildContext context,
    final Function()? onOtpVerified,
    bool isFromSubscriptionPurchase = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return SignUpBottomSheet(
          onOtpVerified: onOtpVerified,
          isFromSubscriptionPurchase: isFromSubscriptionPurchase,
        );
      },
    );
  }

  static void showCompleteProfileBottomSheet({
    required BuildContext context,
    final Function()? onProfileUpdated,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return CompleteProfileBottomSheet(onProfileUpdated: onProfileUpdated);
      },
    );
  }

  static void showRewardAdConfirmationBottomSheet({
    required BuildContext context,
    required String name,
    String? title,
    required  Function() onRewardEarned,
    final bool isCandle = false,
    final bool isFromNotification = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      backgroundColor: AppColor.appBgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      builder: (context) {
        return RewardAdConfirmationBottomSheet(
          name: name,
          isCandle: isCandle,
          onRewardEarned: onRewardEarned,
          isFromNotification: isFromNotification,
          title: title,
        );
      },
    );
  }

  static Future<void> getFCMToken() async {
    if (Platform.isIOS) {
      final deviceInfo = DeviceInfoPlugin();
      final iosInfo = await deviceInfo.iosInfo;

      // Check if it's a simulator
      bool isSimulator = !iosInfo.isPhysicalDevice;

      if (isSimulator) {
        Constant.fcmToken = 'ios_simulator';
        return;
      }
    }
    var token = await FirebaseMessaging.instance.getToken();
    if (token != null && token != '') {
      // printLog(tag: 'getFCMToken', msg: token);
      // await Clipboard.setData(ClipboardData(text: token));
      Constant.fcmToken = token;
    }
  }

  /*static Future<String?> getDeviceUniqueId() async {
    final AndroidId androidId = AndroidId();
    String? uniqueId = await androidId.getId();
    Constant.deviceUniqueId = uniqueId ?? '';
    // printLog(tag: 'Device Unique ID', msg: uniqueId ?? 'No ID found');
    return uniqueId;
  }*/

  /*static Future<String?> getDeviceUniqueId() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    final storage = FlutterSecureStorage();
    const key = "device_unique_id";

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      Constant.deviceUniqueId = androidInfo.id;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      String? deviceId = await storage.read(key: key);
      if (deviceId == null) {
        deviceId = const Uuid().v4();
        await storage.write(key: key, value: deviceId);
      }
      Constant.deviceUniqueId = deviceId;
      printLog(tag: "deviceId", msg: deviceId);
      return deviceId;
    }

    return null;
  }*/

  static Future<String?> getDeviceUniqueId() async {
    final storage = FlutterSecureStorage();
    const key = "device_unique_id";

    // 1. Read saved ID
    String? deviceId = await storage.read(key: key);

    // 2. Generate if not exists
    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await storage.write(key: key, value: deviceId);
    }

    // 3. Save globally and return
    Constant.deviceUniqueId = deviceId;
    // await Clipboard.setData(ClipboardData(text: deviceId));
    return deviceId;
  }


  static Future<({String idToken, String? email})> signInWithGoogle() async {
    try {
      GoogleSignInAccount? googleSignInAccount = await googleSignIn.signIn();
      GoogleSignInAuthentication? googleSignInAuthentication = await googleSignInAccount!.authentication;

      final String email = googleSignInAccount.email;
      // printLog(tag: 'googleSignInAccount', msg: email);

      final String idToken = googleSignInAuthentication.idToken ?? "";

      return (idToken: idToken, email: email);
    } catch (e) {
      printLog(tag: "google login error", msg: e.toString());
      return (idToken: '', email: null);
    }
  }

  static Future<({String idToken, String? email})> signInWithApple() async {
    try {
      final AuthorizationCredentialAppleID credentials = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // printLog(tag: "AuthorizationCredentialAppleID", msg: jsonEncode(credentials));

      printLog(tag: "credentials.identityToken", msg: credentials.identityToken ?? '');
      printLog(tag: "credentials.email", msg: credentials.email ?? '');

      if ((credentials.identityToken ?? '').isNotEmpty) {
        final String email = credentials.email ?? '';
        final String idToken = credentials.identityToken ?? "";
        return (idToken: idToken, email: email);
      } else {
        return (idToken: '', email: '');
      }
    } catch (e) {
      printLog(tag: "apple login error", msg: e.toString());
      return (idToken: '', email: '');
    }
  }

  static Future<GetAppDataResponse> getAppData() async {
    try {
      final response = await ApiCalls.getAsync(url: ApiList.getAppDataUrl);
      // printLog(tag: 'getAppData', msg: jsonEncode(response));
      if (response != null && response is !String) {
        ApiResponse appDataResponse = ApiResponse<GetAppDataResponse>.fromJson(
          response, (dataJson) => GetAppDataResponse.fromJson(dataJson),
        );
        if (appDataResponse.status && appDataResponse.data != null) {
          return appDataResponse.data;
        } else {
          throw 'Failed to fetch app data.';
        }
      } else {
        throw 'Something went wrong while fetching app data.';
      }
    } catch (e, st) {
      printLog(tag: "getAppData", msg: st.toString(), fromCatch: true);
      throw 'Something went wrong while fetching app data.';
    }
  }

  static Future<List<SubscriptionPlanDataResponse>> getSubscriptionPlanDetails() async {
    try {
      final response = await ApiCalls.callApiData(
        url: ApiList.getSubscriptionPlanDetailsUrl,
        requestModel: {
          'platform': Platform.isIOS ? 'ios' : 'android',
        }
      );
      // printLog(tag: 'getSubscriptionPlanDetails', msg: jsonEncode(response));
      if (response != null && response is !String) {
        final exchangeListResponse = ApiListResponse<SubscriptionPlanDataResponse>.fromJson(response, (json) => SubscriptionPlanDataResponse.fromJson(json));
        if (exchangeListResponse.status && exchangeListResponse.data != null) {
          Constant.subscriptionPlanDetails = exchangeListResponse.data!.isNotEmpty ? exchangeListResponse.data!.first : null;
          return exchangeListResponse.data ?? [];
        } else {
          throw 'Failed to fetch subscription plan details.';
        }
      } else {
        throw 'Something went wrong while fetching subscription plan details.';
      }
    } catch (e, st) {
      printLog(tag: "getSubscriptionPlanDetails", msg: e.toString(), fromCatch: true);
      return [];
    }
  }

  static Future<RegenerateTokenResponse> regenerateToken(RegenerateTokenReq reqData) async {
    try {
      final response = await ApiCalls.callApiData(url: ApiList.regenerateTokenUrl, requestModel: reqData);
      printLog(tag: 'regenerateToken', msg: jsonEncode(response));
      if (response != null && response is !String) {
        ApiResponse appDataResponse = ApiResponse<RegenerateTokenResponse>.fromJson(
          response, (dataJson) => RegenerateTokenResponse.fromJson(dataJson),
        );
        if (appDataResponse.status && appDataResponse.data != null) {
          return appDataResponse.data;
        } else {
          throw 'Failed to generate token.';
        }
      } else {
        throw 'Something went wrong while fetching app data.';
      }
    } catch (e, st) {
      printLog(tag: "regenerateToken", msg: e.toString(), fromCatch: true);
      throw 'Something went wrong while generating token.';
    }
  }

  static Future<GuestSessionResponse> guestLoginApi({required GuestLoginReq reqData}) async {
    try {
      final response = await ApiCalls.callApiData(
        url: ApiList.guestLoginUrl,
        requestModel: reqData,
      );
      printLog(tag: 'guestLoginApi', msg: jsonEncode(response));
      // await Clipboard.setData(ClipboardData(text: jsonEncode(reqData)));
      // SharedWidgets.showSnackBar(messageText: jsonEncode(response));
      if (response != null && response is !String) {
        ApiResponse<GuestSessionResponse> guestSessionResponse = ApiResponse<GuestSessionResponse>.fromJson(
          response, (dataJson) => GuestSessionResponse.fromJson(dataJson),
        );
        if (guestSessionResponse.status && guestSessionResponse.data != null) {
          return guestSessionResponse.data!;
        } else {
          throw 'Failed to create guest session.';
        }
      } else {
        throw 'Something went wrong while creating guest session.';
      }
    } catch (e, st) {
      printLog(tag: "guestLoginApi", msg: e.toString(), fromCatch: true);
      throw 'Something went wrong while creating guest session.';
    }
  }

  static Future<List<MobileCodeResponse>> getMobileCodes() async {
    try {
      final response = await ApiCalls.getAsync(url: ApiList.getMobileCodesUrl);
      // printLog(tag: 'getMobileCodes', msg: jsonEncode(response));
      if (response != null && response is !String) {
        final appDataResponse = ApiListResponse<MobileCodeResponse>.fromJson(response, (json) => MobileCodeResponse.fromJson(json));
        if (appDataResponse.status && appDataResponse.data != null) {
          return appDataResponse.data ?? [];
        } else {
          throw 'Failed to fetch mobile codes.';
        }
      } else {
        throw 'Something went wrong while fetching mobile codes.';
      }
    } catch (e, st) {
      printLog(tag: "getMobileCodes", msg: e.toString(), fromCatch: true);
      throw 'Something went wrong while fetching mobile codes.';
    }
  }

  static Future<List<ExchangeListResponse>> getExchangeList() async {
    if (Constant.exchangeList.isNotEmpty) {
      return Constant.exchangeList;
    }
    try {
      final response = await ApiCalls.getAsync(url: ApiList.getExchangeListUrl);
      // printLog(tag: 'getExchangeList', msg: jsonEncode(response));
      if (response != null && response is !String) {
        final exchangeListResponse = ApiListResponse<ExchangeListResponse>.fromJson(response, (json) => ExchangeListResponse.fromJson(json));
        if (exchangeListResponse.status && exchangeListResponse.data != null) {
          Constant.exchangeList = exchangeListResponse.data ?? [];
          return exchangeListResponse.data ?? [];
        } else {
          throw 'Failed to fetch exchange list.';
        }
      } else {
        throw 'Something went wrong while fetching exchange list.';
      }
    } catch (e, st) {
      printLog(tag: "getExchangeList", msg: e.toString(), fromCatch: true);
      return [];
    }
  }

  static String getExchangeName({required String exchange}) {
    String exchangeName = exchange.trim().toLowerCase().toString();
    ExchangeListResponse? exchangeListResponse = Constant.exchangeList.firstWhereOrNull((element) {
      return (element.exchange ?? '').trim().toLowerCase() == exchangeName;
    });
    if (exchangeListResponse != null) {
      return exchangeListResponse.displayName ?? '';
    }
    return '';
  }

  static Future<List<SymbolListResponse>> getSymbolList({String exchangeId = '1'}) async {
    try {
      final response = await ApiCalls.callApiData(
        url: ApiList.getSymbolListUrl,
          requestModel: {
            'exchange_code': exchangeId,
          }
      );
      // printLog(tag: 'getSymbolList', msg: jsonEncode(response));
      if (response != null && response is !String) {
        final symbolListResponse = ApiListResponse<SymbolListResponse>.fromJson(response, (json) => SymbolListResponse.fromJson(json));
        if (symbolListResponse.status && symbolListResponse.data != null) {
          Constant.symbolList = symbolListResponse.data ?? [];
          return symbolListResponse.data ?? [];
        } else {
          throw 'Failed to fetch symbol list.';
        }
      } else {
        throw 'Something went wrong while fetching symbol list.';
      }
    } catch (e, st) {
      printLog(tag: "getSymbolList", msg: e.toString(), fromCatch: true);
      return [];
    }
  }

  static Future<RegenerateTokenResponse> createSubscriptionPlanApi({required PurchaseSubscriptionReq reqData}) async {
    try {
      final response = await ApiCalls.callApiData(url: ApiList.createSubscriptionPlanUrl, requestModel: reqData);
      printLog(tag: 'createSubscriptionPlanApi', msg: jsonEncode(response));
      if (response != null && response is !String) {
        ApiResponse apiResponse = ApiResponse.fromJson(response, (dataJson) => null);
        if (apiResponse.status && apiResponse.data != null) {
          return apiResponse.data;
        } else {
          throw 'Failed to create subscription plan.';
        }
      } else {
        throw 'Something went wrong while creating subscription plan.';
      }
    } catch (e, st) {
      printLog(tag: "createSubscriptionPlanApi", msg: e.toString(), fromCatch: true);
      throw 'Something went wrong while creating subscription plan.';
    }
  }

  static Future<PackageInfoModel> getPackageInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    PackageInfoModel info = PackageInfoModel(
      appName: packageInfo.appName,
      buildNumber: packageInfo.buildNumber,
      packageName: packageInfo.packageName,
      version: packageInfo.version,
    );
    Constant.packageInfo = info;
    return info;
  }

  /*static Future<String> getLocalIp() async {

    final response = await ApiCalls.getAsync(url: ApiList.getIp);

    printLog(tag: "response", msg: jsonEncode(response));
    if (response != null && response.runtimeType != String) {
      Constant.deviceIpAddress = response['ip'] ?? '';
      return response['ip'] ?? '';
    }
    // SharedWidgets.showSnackBar(messageText: response['ip']);

    for (var interface in await NetworkInterface.list()) {
      for (var adder in interface.addresses) {
        if (adder.type == InternetAddressType.IPv4 && !adder.isLoopback) {
          // print("Local IP: ${adder.address}");
          Constant.deviceIpAddress = adder.address;
          return adder.address;
        } else {
          return '';
        }
      }
    }
    return '';
  }*/

  static Future<bool> checkIsLoggedIn() async {
    try {
      String currentUserData = await SharedPref.readPreferenceValue(Constant.keyCurrentUserData, PrefEnum.string) ?? '';
      if (currentUserData.isNotEmpty) {
        Map<String, dynamic> map = jsonDecode(currentUserData);
        if (map.isNotEmpty) {
          SignUpData userData = SignUpData.fromJson(map);
          Constant.currentUser = userData;
          Constant.isGuestLogin = false;
          return true;
        } else {
          return false;
        }
      } else {
        printLog(tag: 'checkIsLoggedIn', msg: 'No user data found in preferences.');
        return false;
      }
    } catch (e) {
      printLog(tag: 'checkIsLoggedIn', msg: e.toString());
      return false;
    }
  }

  static Future<bool> checkGuestLogin() async {
    try {
      String guestDataString = await SharedPref.readPreferenceValue(Constant.keyGuestLoginData, PrefEnum.string) ?? '';
      if (guestDataString.isNotEmpty) {
        Map<String, dynamic> map = jsonDecode(guestDataString);
        if (map.isNotEmpty) {
          GuestSessionResponse guestSessionResponse = GuestSessionResponse.fromJson(map);
          Constant.guestData = guestSessionResponse;
          Constant.isGuestLogin = true;
          return true;
        } else {
          return false;
        }
      } else {
        printLog(tag: 'checkGuestLogin', msg: 'No guest data found in preferences.');
        Constant.guestData = null;
        Constant.isGuestLogin = false;
        return false;
      }
    } catch (e) {
      printLog(tag: 'checkGuestLogin', msg: e.toString());
      Constant.guestData = null;
      Constant.isGuestLogin = false;
      return false;
    }
  }

  static Future<bool> isFirstTimeOpenApp() async {
    try {
      int isFirstTimeOpenApp = await SharedPref.readPreferenceValue(Constant.keyFirstTimeAppOpen, PrefEnum.int) ?? '';
      if (isFirstTimeOpenApp == 0) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      printLog(tag: 'checkGuestLogin', msg: e.toString());
      Constant.guestData = null;
      Constant.isGuestLogin = false;
      return false;
    }
  }

  static Map<String, List<T>> groupByDate<T>({
    required List<T> items,
    required String Function(T) getDateField,
    String Function(String)? formatDate,
  }) {
    Map<String, List<T>> groupedMap = {};

    for (var item in items) {
      final rawDate = getDateField(item);
      final groupKey = formatDate != null ? formatDate(rawDate) : rawDate;

      if (!groupedMap.containsKey(groupKey)) {
        groupedMap[groupKey] = [];
      }
      groupedMap[groupKey]!.add(item);
    }
    return groupedMap;
  }

  static Future<void> savePatternList({required List<PatternFilterData> patternFilterList}) async {
    final List<String> jsonList = patternFilterList.map((model) => jsonEncode(model.toJson())).toList();
    await SharedPref.savePreferenceValue(Constant.keyPatternFilterList, jsonList);
  }

  static Future<List<PatternFilterData>> getPatternFilterList() async {
    final List<String>? jsonList = await SharedPref.readPreferenceValue(Constant.keyPatternFilterList, PrefEnum.list);
    if ((jsonList ?? []).isNotEmpty) {
      Constant.patternFilterList.clear();
      Constant.patternFilterList = jsonList!.map((jsonStr) => PatternFilterData.fromJson(jsonDecode(jsonStr))).toList();
      return Constant.patternFilterList;
    }
    else {
      return [];
    }
  }

  static void openPerAlertDialog({bool isNotification = false}) {
    SharedWidgets.permissionAskDialog(
      context: Get.context!,
      title: AppString.permissionRestricted,
      msg: isNotification
          ? AppString.notificationPermissionDeclineMsg
          : AppString.storagePermissionDeclineMsg,
      positiveBtn: "OK",
      btnTextColor: AppColor.primaryColor,
      isDismissFromBack: false,
      isDismissible: false,
      onPositiveClick: () {
        Get.back();
        if (isNotification) {
          appSettings.AppSettings.openAppSettings(type: appSettings.AppSettingsType.notification);
        } else {
          appSettings.AppSettings.openAppSettings();
        }
      },
    );
  }

  static void incrementAndShowInterstitialIfNeeded({
    required VoidCallback onProceed,
    bool isActive = true,
  }) {
    if (!isActive) {
      onProceed(); // Proceed without ad
      return;
    }
    Constant.interstitialClickCount++;
    if (Constant.interstitialClickCount >= 4) {
      getIt<AdService>().showInterstitialAd(
        onAdDismissed: () {
          Constant.interstitialClickCount = 0; // Reset count
          onProceed(); // Continue after ad
        },
      );
    } else {
      onProceed(); // Immediate proceed (no ad)
    }
  }

  static void resetInterstitialClickCount() {
    Constant.interstitialClickCount = 0;
  }

  static bool checkAdIsActive({required String adLocation}) {
    return Constant.adDataList.any((element) {

      final elementPlatform = (element.platform ?? '').toLowerCase().trim();
      final currentPlatform = Platform.isAndroid ? 'android' : Platform.isIOS ? 'ios' : '';
      final platformMatch = elementPlatform == 'both' || elementPlatform == currentPlatform;

      return ((element.adLocation ?? '').toLowerCase().trim() == adLocation) && (element.isActive ?? false) && platformMatch;
    });
  }

  static BannerAdSize getBannerAdSize({required String adLocation}) {
    final adData = Constant.adDataList.firstWhereOrNull((element) =>
      (element.adLocation ?? '').toLowerCase().trim() == adLocation.toLowerCase().trim() && (element.isActive ?? false),
    );

    var type = adData?.adType?.trim();
    // printLog(tag: "type", msg: "${jsonEncode(adData)}");

    switch (type) {
      case 'smallBanner':
        return BannerAdSize.small;
      case 'mediumBanner':
        return BannerAdSize.medium;
      case 'fullBanner':
        return BannerAdSize.fullBanner;
      case 'largeBanner':
        return BannerAdSize.large;
      case 'expanded':
        return BannerAdSize.expanded;
      default:
        return BannerAdSize.small;
    }
  }

  //type of stock scanner 1. 52 week high/low 2.day high/low 3. top gainers/losers 4. gap up/down
  // we need how to identify for single stock. i have below data for stock
// current_price, today_open, today_high, today_low, previous_close, previous_high, previous_low, previous_open, week_52_high,week_52_low
// please write logic for above scanners
  static String identifyStockScanner({
    required double currentPrice,
    required double todayOpen,
    required double todayHigh,
    required double todayLow,
    required double previousClose,
    required double previousHigh,
    required double previousLow,
    required double previousOpen,
    required double week52High,
    required double week52Low,
  }) {
    if (currentPrice >= week52High) {
      return '52 Week High';
    } else if (currentPrice <= week52Low) {
      return '52 Week Low';
    } else if (currentPrice >= todayHigh) {
      return 'Day High';
    } else if (currentPrice <= todayLow) {
      return 'Day Low';
    } else if (currentPrice > previousClose && currentPrice > previousOpen) {
      return 'Top Gainer';
    } else if (currentPrice < previousClose && currentPrice < previousOpen) {
      return 'Top Loser';
    } else if (todayOpen > previousClose) {
      return 'Gap Up';
    } else if (todayOpen < previousClose) {
      return 'Gap Down';
    }
    return 'No Scanner Match';
  }

  static Future<bool> isBackPress() async {
    if (Constant.isBackPressed) {
      if (Platform.isAndroid) {
        SystemNavigator.pop();
      }
    } else {
      Fluttertoast.showToast(msg: "Click back again to exit");
      Constant.isBackPressed = true;
      //TODO: For 2 Time Back Exit
      Future.delayed(
        const Duration(seconds: 2), () {
        Constant.isBackPressed = false;
      },
      );
    }
    return Future.value(false);
  }

  static List<String> getScannerImage({required Scanners scannerData}) {
    String scannerLowerCase = (scannerData.scannerName ?? '').trim().toLowerCase();

    // if ((scannerData.thumbnails ?? []).isNotEmpty) {
    //   return scannerData.thumbnails ?? [];
    // }
    // printLog(tag: "scannerLowerCase", msg: scannerLowerCase);
    if (scannerLowerCase.contains('candle')) {
      return [AppImages.hangingMe, AppImages.dogi];
    } else if (scannerLowerCase.contains('breakout')) {
      return [AppImages.wkHigh, AppImages.wkLow];
    } else if (scannerLowerCase.contains('wk breakout')) {
      return [AppImages.wkHigh, AppImages.wkLow];
    } else if (scannerLowerCase.contains('day breakout')) {
      return [AppImages.dayHigh, AppImages.dayLow];
    } else if (scannerLowerCase.contains('price alert')) {
      return [AppImages.priceAlert];
    } else if (scannerLowerCase.contains('top gainer')) {
      return [AppImages.topGainer, AppImages.topLoser];
    } else if (scannerLowerCase.contains('gap up')) {
      return [AppImages.gapUp, AppImages.gapDown];
    }
    else {
      return [];
    }
  }

  static String getPatternAssetPath({required Patterns patternData}) {

    // printLog(tag: "patternData.patternName", msg: patternData.patternIcon ?? '');

    String fileName = '${(patternData.patternName ?? '')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '') // remove special chars
        .replaceAll(' ', '_')}.svg';

    bool isBullish = (patternData.patternType ?? '').toLowerCase().contains('bullish');

    final imagePath = 'assets/images/candle_patterns/${isBullish ? 'bullish' : 'bearish'}/$fileName';

    // printLog(tag: "imagePath", msg: imagePath);

    return imagePath;
  }

  static Future<void> share({required String text, List<XFile>? files}) async {
    SharePlus.instance.share(
      ShareParams(
        text: text,
        files: files,
        sharePositionOrigin: const Rect.fromLTWH(0, 0, 1, 1),
      )
    );
  }

  static void shareApp() {
    final lines = [
      "🚀 Discover the Power of Smart Trading with Candlestick Scanner! 📈\n",
      "Tired of manually spotting candlestick patterns?",
      "Let Candlestick Scanner do the hard work for you!",
      "Our AI-driven app scans, identifies, and alerts you in real time about all major candlestick patterns across multiple scripts and time frames — so you never miss a trading opportunity.\n",
      "✨ Key Features:",
      "✅ Automatic detection of bullish & bearish patterns",
      "✅ Multi-timeframe analysis (Intraday to Long-term)",
      "✅ Real-time alerts & notifications",
      "✅ Clean, easy-to-use interface",
      "✅ Ideal for both beginners & pro traders\n",
      "📲 Download Now and Trade Smarter:",
      "🔹 Android : $androidStoreLink",
      "🔹 IOS : $iosStoreLink\n",
    ];

    final value = buildShareText(lines);
    SharePlus.instance.share(
      ShareParams(
        text: value,
        sharePositionOrigin: const Rect.fromLTWH(0, 0, 1, 1),
      )
    );
  }

  static Future<void> unlockFeature(String featureKey) async {
    final expiryTime = DateTime.now().add(Constant.featureUnlockDuration);
    Constant.unlockedFeatures[featureKey.replaceAll(' ', '_').toLowerCase()] = expiryTime;
    final jsonMap = Constant.unlockedFeatures.map((key, value) => MapEntry(key, value.millisecondsSinceEpoch));
    await SharedPref.savePreferenceValue("unlocked_features", jsonEncode(jsonMap));
  }

  static Future<void> lockFeature(String featureKey) async {
    final normalizedKey = featureKey.replaceAll(' ', '_').toLowerCase();
    Constant.unlockedFeatures.remove(normalizedKey);
    final jsonMap = Constant.unlockedFeatures.map((key, value) => MapEntry(key, value.millisecondsSinceEpoch));
    await SharedPref.savePreferenceValue("unlocked_features", jsonEncode(jsonMap));
  }

  static Future<void> loadUnlockedFeatures() async {
    final jsonString = await SharedPref.readPreferenceValue("unlocked_features", PrefEnum.string);

    if ((jsonString ?? '').toString().isNotEmpty) {
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;

      final Map<String, DateTime> validFeatures = {};

      decoded.forEach((key, value) {
        final dateTime = DateTime.fromMillisecondsSinceEpoch(value);
        if (dateTime.isAfter(DateTime.now())) {
          // Only keep non-expired ones
          validFeatures[key] = dateTime;
        }
      });
      Constant.unlockedFeatures = validFeatures;
      printLog(tag: "unlockedFeatures", msg: Constant.unlockedFeatures.toString());
    }
  }


  static DateTime? getFeatureExpiryTime(String featureKey) {
    final expiryTime = Constant.unlockedFeatures[featureKey.replaceAll(' ', '_').toLowerCase()];
    if (expiryTime == null) return null;

    final difference = expiryTime.difference(DateTime.now());
    if (difference.isNegative) {
      Constant.unlockedFeatures.remove(featureKey);
      return null;
    }
    return expiryTime;
  }

  static bool isFeatureUnlocked(String featureKey) {
    final expiryTime = Constant.unlockedFeatures[featureKey.replaceAll(' ', '_').toLowerCase()];
    if (expiryTime == null) return false;

    // expired?
    if (expiryTime.isBefore(DateTime.now())) {
      Constant.unlockedFeatures.remove(featureKey);
      return false;
    }
    return true;
  }

  static String get getStoreLink => Platform.isAndroid
      ? Constant.getAppDataResponse?.appSettings?.androidLiveUrl ?? ''
      : Constant.getAppDataResponse?.appSettings?.iosLiveUrl ?? '';

  static String get androidStoreLink => Constant.getAppDataResponse?.appSettings?.androidLiveUrl ?? '';
  static String get iosStoreLink => Constant.getAppDataResponse?.appSettings?.iosLiveUrl ?? '';

  static String buildShareText(List<String> lines) {
    final buffer = StringBuffer();
    for (final line in lines) {
      buffer.writeln(line);
    }
    return buffer.toString();
  }

  static int calculateAdInterval({
    required double screenHeight,
    required double listItemHeight,
  }) {
    double visibleItemCount = screenHeight / listItemHeight;

    // Ensures ad appears only once per screen height
    int interval = visibleItemCount.floor() + 1;

    // Safety: never less than 5
    return interval < 5 ? 5 : interval;
  }

  static String getRandomUserName() {
    /// Generate a random username with random 9 digits
    /// Example : User123456789
    final random = Random();
    final randomNumber = random.nextInt(900000000) + 100000000;
    return 'Hello, User$randomNumber';
  }

}