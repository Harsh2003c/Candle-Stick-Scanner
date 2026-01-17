// notification_manager.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Presentation/Patterns/StockListScreen.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:css_flutter/Presentation/PriceAlerts/PriceAlertsScreen.dart';
import 'package:css_flutter/Presentation/DayBreakOutAnd52Wk/DayBreakOutScreen.dart';
import 'package:css_flutter/Presentation/HomeScreen/HomeScreen.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:restart_app/restart_app.dart';

import '../Api/ResponseModels/Auth/GuestSessionResponse.dart';
import '../Presentation/NoDataFoundScreen/NoDataFoundScreen.dart';
import '../Presentation/NoInternetScreen/NoInternetScreen.dart';
import '../Presentation/UpdateAppScreen/UpdateAppScreen.dart';
import '../SubscriptionManager/SubscriptionManager.dart';
import '../Utils/SharedPref.dart'; // for Scanners etc.

class FirebaseNotificationsManager {
  FirebaseNotificationsManager._private();
  static final FirebaseNotificationsManager _instance = FirebaseNotificationsManager._private();
  factory FirebaseNotificationsManager() => _instance;

  final FirebaseMessaging _fm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  RemoteMessage? _pendingMessage;
  bool _handled = false;
  bool _appReady = false;
  Completer<void>? _completer;

  bool get hasHandledNotification => _handled;

  /// Initialize FCM + Local Notifications
  Future<void> init() async {
    // 1. Request permission
    await _fm.requestPermission(alert: true, badge: true, sound: true);

    // 2. Initialize flutter_local_notifications
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(android: android, iOS: ios);
    await _local.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {
          // when user taps local notification while app is open
          printLog(tag: "details.payload", msg: "${details.payload}");
          if (details.payload != null) {
            _handleMessagePayload(details.payload!);
          }
        });

    // 3. Listen for foreground messages
    FirebaseMessaging.onMessage.listen((msg) async {
      printLog(tag: "msg.data", msg: "${msg.data}");
      _showLocalNotification(msg);
    });

    // 4. Listen when app in background & opened via notification tap
    FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      printLog(tag: "msg.data", msg: "${msg.data}");
      if (_appReady) {
        _handleMessage(msg);
      } else {
        _pendingMessage = msg;
      }
    });

    // 5. Capture initial message (terminated → opened via notification)
    final initial = await _fm.getInitialMessage();
    if (initial != null) {
      _pendingMessage = initial;
    }
  }

  /// show local notification for foreground FCM
  Future<void> _showLocalNotification(RemoteMessage msg) async {
    final notification = msg.notification;
    if (notification == null) return;

    // 🔹 Use proper channel settings for Android
    const androidDetails = AndroidNotificationDetails(
      'default_channel_id',
      'App Notifications',
      channelDescription: 'General notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@drawable/ic_notification',
    );

    // 🔹 iOS: explicitly tell it to display alerts while app is in foreground
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = const NotificationDetails(android: androidDetails, iOS: iosDetails);

    // 🔹 Show notification manually using local notifications plugin
    await _local.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: msg.data.isNotEmpty ? jsonEncode(msg.data) : '{}',
    );
  }

  /// Called by SplashScreen when app init is complete
  Future<bool> setAppReadyAndAwaitHandling({Duration timeout = const Duration(seconds: 1)}) async {
    _appReady = true;
    _completer ??= Completer<void>();
    _tryHandlePending();

    try {
      await _completer!.future.timeout(timeout);
    } catch (_) {}
    return _handled;
  }

  void _tryHandlePending() {
    if (!_appReady) return;
    if (_pendingMessage != null && !_handled) {
      _handleMessage(_pendingMessage!);
      _handled = true;
      _pendingMessage = null;
    }
    _complete();
  }

  void _complete() {
    if (_completer != null && !_completer!.isCompleted) {
      _completer!.complete();
    }
  }

  Future<void> _handleMessage(RemoteMessage msg) async {
    final type = (msg.data['type'] ?? '').toString().toLowerCase();
    await getAppDataAndHandleNavigation();
    _navigateFromType(type,true, msg.data);
  }

  Future<void> _handleMessagePayload(String payload) async {
    final type = payload.toLowerCase();
    await getAppDataAndHandleNavigation();
    _navigateFromType(type,false, jsonDecode(payload));
  }

  void _navigateFromType(String type, bool isAppClose, Map<String, dynamic>? payload) {
    printLog(tag: "pattern", msg: "$payload - ${type.contains('pattern')}");
    if (isAppClose) {
      if (type.contains('price alert')) {
        Scanners? scannerData = Constant.scanners.firstWhereOrNull((element) => (element.scannerName ?? '').toLowerCase().contains('price alert'));
        Get.offAll(() => PriceAlertsScreen(scannerData: scannerData ?? Scanners(), fromNotification: true));
      } else if (type.contains('52-wk')) {
        Scanners? scannerData = Constant.scanners.firstWhereOrNull((element) => (element.scannerName ?? '').toLowerCase().contains('52'));
        Get.offAll(() => DayBreakOutScreen(scannerData: scannerData ?? Scanners(), fromNotification: true));
      } else if (type.contains('pattern')) {
        if ((payload?['patternId'] ?? '').isNotEmpty) {
          int? pId = int.parse(payload?['patternId']);
          Patterns? patternData = Constant.patterns.firstWhereOrNull((element) => element.pId == pId);
          Scanners? scannerData = Constant.scanners.firstWhereOrNull((element) => (element.scannerName ?? '').toLowerCase().contains('candlestick patterns'));
          if (patternData != null) {
            Get.offAll(() => StockListScreen(patternData: patternData, fromNotification: true, scannerData: scannerData));
          }
        }
      } else {
        Get.offAll(() => const HomeScreen());
      }
    } else {
      if (type.contains('price alert')) {
        Scanners? scannerData = Constant.scanners.firstWhereOrNull((element) => (element.scannerName ?? '').toLowerCase().contains('price alert'));
        Get.to(() => PriceAlertsScreen(scannerData: scannerData ?? Scanners(), fromNotification: true));
      } else if (type.contains('52-wk')) {
        Scanners? scannerData = Constant.scanners.firstWhereOrNull((element) => (element.scannerName ?? '').toLowerCase().contains('52'));
        Get.to(() => DayBreakOutScreen(scannerData: scannerData ?? Scanners(), fromNotification: true));
      } else if (type.contains('pattern')) {
        if ((payload?['patternId'] ?? '').isNotEmpty) {
          int? pId = int.parse(payload?['patternId']);
          Patterns? patternData = Constant.patterns.firstWhereOrNull((element) => element.pId == pId);
          Scanners? scannerData = Constant.scanners.firstWhereOrNull((element) => (element.scannerName ?? '').toLowerCase().contains('candlestick patterns'));
          if (patternData != null) {
            Get.to(() => StockListScreen(patternData: patternData, fromNotification: true, scannerData: scannerData));
          }
        }
      } else {
        Get.to(() => const HomeScreen());
      }
    }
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
      AppController.getMobileCodes().then((value) {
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

      // Check if user is already logged in
      bool isLoggedIn = await AppController.checkIsLoggedIn();
      if (isLoggedIn) {
        if (await verifyJwtToken(Constant.currentUser?.jwtToken ?? '')) {
          // Redirect to home screen
          Constant.clientToken = Constant.currentUser?.jwtToken ?? '';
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
        }
      } else {
        // Check if guest login is already done
        bool isGuestLogin = await AppController.checkGuestLogin();
        if (isGuestLogin) {
          if (await verifyJwtToken(Constant.guestData?.jwtToken ?? '')) {
            // Redirect to home screen
            Constant.clientToken = Constant.guestData?.jwtToken ?? '';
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


  Future<void> setUpAppData() async {
    try {
      Constant.scanners = Constant.getAppDataResponse?.scanners ?? [];
      (Constant.scanners).sort((a, b) => (a.orderByNo ?? 0).compareTo(b.orderByNo ?? 0));
      Constant.patterns = Constant.getAppDataResponse?.patterns ?? [];
      Constant.timeFrames = Constant.getAppDataResponse?.timeFrames ?? [];
      (Constant.timeFrames).sort((a, b) => (a.orderByNo ?? 0).compareTo(b.orderByNo ?? 0));
      Constant.adDataList = Constant.getAppDataResponse?.adSettings ?? [];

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