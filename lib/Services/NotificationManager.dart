import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Api/ResponseModels/Auth/GuestSessionResponse.dart';
import 'package:css_flutter/Presentation/DayBreakOutAnd52Wk/DayBreakOutScreen.dart';
import 'package:css_flutter/Presentation/PriceAlerts/PriceAlertsScreen.dart';
import 'package:css_flutter/Presentation/SplashScreen/SplashScreen.dart';
import 'package:css_flutter/Utils/AppController.dart';
import 'package:css_flutter/Utils/SharedPref.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Utils/Constant.dart';

class NotificationManager {
  static BuildContext? context;
  static final Map<String, Item> _items = <String, Item>{};
  static const TAG = "Notification Manger";

  static init({required BuildContext newContext}) {
    context = newContext;
  }

  static void navigateToItemDetail(RemoteMessage remoteMessage) {
    log("message: ${remoteMessage.toMap()}", name:NotificationManager.TAG);
    printLog(tag: "remoteMessage.data", msg: "${remoteMessage.data}");;
    printLog(tag: "remoteMessage.data", msg: "${remoteMessage.data['type']}");;

    Get.offAll(() => SplashScreen(remoteMessage: remoteMessage, from: 'notification'));

    /*if (remoteMessage.data.isNotEmpty) {
      String type = remoteMessage.data['type'];
      navigateToScreen(titleType: type.toString());
    }*/

  }

  static Item itemForMessage(RemoteMessage? remoteMessage) {
    printLog(tag: "REMOTE MESSAGE DATA", msg: "${remoteMessage?.toMap()}");
    final String? title = remoteMessage?.data['title'];
    log("title : $title", name: "_itemForMessage");
    final Item item = _items.putIfAbsent(title ?? "", () => Item(title: title));
    return item;
  }

  static Future<void> navigateToScreen({String? titleType}) async {

   /* await AppController.getFCMToken();
    await AppController.loadUnlockedFeatures();

    String deviceUniqueId = await AppController.getDeviceUniqueId() ?? '';
    String localIp = await AppController.getLocalIp();
    PackageInfoModel packageInfoModel = await AppController.getPackageInfo();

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
          ipAddress: localIp,
          deviceOs: Platform.isIOS ? 'ios' : 'android',
          appVersion: packageInfoModel.version ?? '1.0.0',
        );

        Constant.guestData = await AppController.guestLoginApi(reqData: guestLoginReq);
        Constant.clientToken = Constant.guestData?.jwtToken ?? '';
        Constant.isGuestLogin = true;
        await SharedPref.savePreferenceValue(Constant.keyGuestLoginData, Constant.guestData ?? GuestSessionResponse());

      }
    }

    if ((titleType ?? '').toLowerCase().contains('price alert')) {
      Get.to(PriceAlertsScreen(scannerData: Scanners()));
    }
    else if ((titleType ?? '').toLowerCase().contains('52-wk breakout')) {
      Get.to(() => DayBreakOutScreen(scannerData: Scanners()));
    }*/
  }

  static Future<bool> verifyJwtToken(String token) async {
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

class Item {
  String? title;

  Item({this.title});
}