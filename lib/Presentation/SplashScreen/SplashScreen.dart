import 'dart:convert';
import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Presentation/Authentication/SigninScreen.dart';
import 'package:css_flutter/Presentation/DayBreakOutAnd52Wk/DayBreakOutScreen.dart';
import 'package:css_flutter/Presentation/HomeScreen/HomeScreen.dart';
import 'package:css_flutter/Presentation/NoDataFoundScreen/NoDataFoundScreen.dart';
import 'package:css_flutter/Presentation/NoInternetScreen/NoInternetScreen.dart';
import 'package:css_flutter/Presentation/PriceAlerts/PriceAlertsScreen.dart';
import 'package:css_flutter/Presentation/UpdateAppScreen/UpdateAppScreen.dart';
import 'package:css_flutter/Services/FirebaseNotificationsManager.dart';
import 'package:css_flutter/SubscriptionManager/SubscriptionManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:restart_app/restart_app.dart';

class SplashScreen extends StatefulWidget {

  const SplashScreen({
    super.key,
    this.remoteMessage,
    this.from,
  });

  final RemoteMessage? remoteMessage;
  final String? from;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    // Fluttertoast.showToast(msg: 'from - ${widget.from ?? ''}');
    AppController.listenInternetConnectivityChanges();
    super.initState();
    getAppDataAndHandleNavigation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Center(child: SharedWidgets.commonCircularIndicator()),
                const SizedBox(height: 30),
              ],
            ),
            Center(
              child: Image.asset(
                AppImages.splashImg,
                height: 120,
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> getAppDataAndHandleNavigation() async {
    try {
      // Check internet connectivity
      await Future.delayed(Duration(seconds: 1));
      if (!(await AppController.checkInternetConnectivity() ?? false)) {
        Get.offAll(() => NoInternetScreen());
        return;
      }
      await AppController.getFCMToken();
      await AppController.getMobileCodes().then((value) {
        Constant.mobileCodes = value;
      });
      await AppController.loadUnlockedFeatures();

      String deviceUniqueId = await AppController.getDeviceUniqueId() ?? '';
      // String localIp = await AppController.getLocalIp();
      PackageInfoModel packageInfoModel = await AppController.getPackageInfo();

      // Get app data API
      Constant.getAppDataResponse = await AppController.getAppData();
      Constant.deviceIpAddress = Constant.getAppDataResponse?.ipAddress ?? '';
      await AppController.getSubscriptionPlanDetails();
      // SubscriptionManager().init(subscriptionProductId: 'premium_subscription');
      SubscriptionManager().init(subscriptionProductId: Constant.subscriptionPlanDetails?.productId ?? '');
      await setUpAppData();
      if (await isUpdateAvailable()) {
        Get.offAll(() => UpdateAppScreen());
        return;
      }

      final manager = FirebaseNotificationsManager();
      final bool handledByNotification = await manager.setAppReadyAndAwaitHandling(
        timeout: const Duration(seconds: 1),
      );
      // printLog(tag: 'handledByNotification', msg: '$handledByNotification');
      // printLog(tag: 'manager.hasHandledNotification', msg: '${manager.hasHandledNotification}');
      if (handledByNotification || manager.hasHandledNotification) {
        // Already navigated by notification manager → stop here
        return;
      }

      // Check if user is already logged in
      bool isLoggedIn = await AppController.checkIsLoggedIn();
      // navigate();
      if (isLoggedIn) {
        if (await verifyJwtToken(Constant.currentUser?.jwtToken ?? '')) {
          // Redirect to home screen
          Constant.clientToken = Constant.currentUser?.jwtToken ?? '';
          navigate();
          // Get.offAll(() => const HomeScreen());
        } else {
          // Regenerate new JWT token API
          RegenerateTokenReq regenerateTokenReq = RegenerateTokenReq(
            token: Constant.currentUser?.jwtToken,
            deviceOs: Constant.devicePlatform,
            ipAddress: Constant.deviceIpAddress,
            deviceId: Constant.deviceUniqueId,
          );
          RegenerateTokenResponse regenerateTokenResponse = await AppController.regenerateToken(regenerateTokenReq);
          Constant.clientToken = regenerateTokenResponse.jwtToken ?? '';
          Constant.currentUser?.jwtToken = Constant.clientToken;
          await SharedPref.savePreferenceValue(Constant.keyCurrentUserData, Constant.currentUser!.toJson());
          navigate();
          // Get.offAll(() => const HomeScreen());
        }
      } else {
        // Check if guest login is already done
        bool isGuestLogin = await AppController.checkGuestLogin();
        if (isGuestLogin) {
          if (await verifyJwtToken(Constant.guestData?.jwtToken ?? '')) {
            // Redirect to home screen
            Constant.clientToken = Constant.guestData?.jwtToken ?? '';
            navigate();
            // Get.offAll(() => const HomeScreen());
          } else {
            // Regenerate new JWT token API
            RegenerateTokenReq regenerateTokenReq = RegenerateTokenReq(
              token: Constant.guestData?.jwtToken,
              deviceOs: Constant.devicePlatform,
              ipAddress: Constant.deviceIpAddress,
              deviceId: Constant.deviceUniqueId,
            );
            RegenerateTokenResponse regenerateTokenResponse = await AppController.regenerateToken(regenerateTokenReq);
            Constant.clientToken = regenerateTokenResponse.jwtToken ?? '';
            Constant.guestData?.jwtToken = Constant.clientToken;
            await SharedPref.savePreferenceValue(Constant.keyGuestLoginData, Constant.guestData!.toJson());
            navigate();
            // Get.offAll(() => const HomeScreen());
          }
        } else {
          // Guest login API - First time open App
          final guestLoginReq = GuestLoginReq(
            fcmToken: Constant.fcmToken,
            deviceId: deviceUniqueId,
            ipAddress: Constant.deviceIpAddress,
            deviceOs: Platform.isIOS ? 'ios' : 'android',
            appVersion: packageInfoModel.version ?? '1.0.0',
          );

          Constant.guestData = await AppController.guestLoginApi(reqData: guestLoginReq);
          Constant.clientToken = Constant.guestData?.jwtToken ?? '';
          Constant.isGuestLogin = true;
          await SharedPref.savePreferenceValue(Constant.keyGuestLoginData, Constant.guestData ?? GuestSessionResponse());

          // Redirect to home screen after Guest Login
          navigate();
          // Get.offAll(() => const HomeScreen());
        }
      }
      AppController.getExchangeList();
    } catch (e, st) {
      printLog(tag: 'getAppData Error', msg: '${e.toString()} - $st');
      SharedWidgets.showSnackBar(messageText: '${e.toString()} - $st');
      Get.offAll(() => NoDataFoundScreen(
        onTryAgain: () {
          Restart.restartApp();
        },
      ));
    }
  }

  void navigate() async {
    bool isFirstTimeOpenApp = await AppController.isFirstTimeOpenApp();
    if (isFirstTimeOpenApp && Constant.currentUser == null) {
      await SharedPref.savePreferenceValue(Constant.keyFirstTimeAppOpen, 1);
      Get.offAll(() => SignInScreen(
        isFirstTimeAppOpen: true,
        onSignedUpSuccess: () {
          Get.offAll(HomeScreen());
        },
      ));
      return;
    }
    if (widget.remoteMessage != null) {
      // Fluttertoast.showToast(msg: widget.remoteMessage?.data['type']);
      String titleType = widget.remoteMessage?.data['type'];
      if ((titleType ?? '').toLowerCase().contains('price alert')) {
        Get.to(PriceAlertsScreen(scannerData: Scanners()));
      }
      else if ((titleType ?? '').toLowerCase().contains('52-wk breakout')) {
        Get.to(() => DayBreakOutScreen(scannerData: Scanners()));
      }
    } else {
      Get.offAll(() => const HomeScreen());
    }
  }
  
  Future<void> setUpAppData() async {
    try {
      Constant.scanners = Constant.getAppDataResponse?.scanners ?? [];
      (Constant.scanners).sort((a, b) => (a.orderByNo ?? 0).compareTo(b.orderByNo ?? 0));
      Constant.patterns = Constant.getAppDataResponse?.patterns ?? [];
      Constant.timeFrames = Constant.getAppDataResponse?.timeFrames ?? [];
      (Constant.timeFrames).sort((a, b) => (a.orderByNo ?? 0).compareTo(b.orderByNo ?? 0));
      Constant.adDataList = Constant.getAppDataResponse?.adSettings ?? [];

      Constant.maxNotificationLimit = (Constant.getAppDataResponse?.maxAlertLimit ?? 0).toInt();

      BannerAdData? bannerAdData = Constant.adDataList.firstWhereOrNull((ad) => (ad.adType ?? '').toLowerCase().contains('banner'));
      BannerAdData? interstitialAdData = Constant.adDataList.firstWhereOrNull((ad) => (ad.adType ?? '').toLowerCase().contains('interstitial'));
      BannerAdData? rewardAdData = Constant.adDataList.firstWhereOrNull((ad) => (ad.adType ?? '').toLowerCase().contains('reward'));

      AdService.setAdUnitIds(
        // androidAdUnitId: 'ca-app-pub-3940256099942544/6300978111',
        androidBannerAdUnitId: bannerAdData?.adUnitId ?? '',
        iosBannerAdUnitId: bannerAdData?.iosAdUnitId ?? '',
        androidInterstitialAdUnitId: interstitialAdData?.adUnitId ?? '',
        iosInterstitialAdUnitId: interstitialAdData?.iosAdUnitId ?? '',
        androidRewardAdUnitId: rewardAdData?.adUnitId ?? '',
        iosRewardAdUnitId: rewardAdData?.iosAdUnitId ?? '',
      );
      await getIt.get<AdService>().initGoogleMobileAds();
    } catch (e, st) {
      printLog(tag: 'setUpAppData catch', msg: '$e $st');
    }
  }

  Future<bool> isUpdateAvailable() async {
    PackageInfoModel packageInfoModel = await AppController.getPackageInfo();
    final currentVersion = int.parse(packageInfoModel.buildNumber ?? '0');
    final latestVersion = (Constant.getAppDataResponse?.appSettings?.androidAppVersion ?? 0).toInt();

    if (latestVersion > currentVersion) {
      return true;
    }
    return false;
  }

  Future<bool> verifyJwtToken(String token) async {
    try {
      final jwt = JWT.verify(token, SecretKey(Constant.jwtSecretKey), checkNotBefore: false);
      var dt = DateTime.fromMillisecondsSinceEpoch(jwt.payload['exp'] * 1000);
      if (dt.compareTo(DateTime.now()) == -1) {
        return false;
      }
      return true;
    } catch (e) {
      printLog(tag: "JWT Verification Error", msg: e.toString());
      return false;
    }
  }

}
