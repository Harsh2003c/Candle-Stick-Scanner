import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;

import 'package:css_flutter/Api/ResponseModels/AppData/AppDataApiResponses.dart';
import 'package:css_flutter/Presentation/PriceAlerts/PriceAlertsScreen.dart';
import 'package:css_flutter/Presentation/SplashScreen/SplashScreen.dart';
import 'package:css_flutter/Services/FirebaseNotificationsManager.dart';
import 'package:css_flutter/Services/NotificationManager.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:css_flutter/Utils/firebase_options.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(
    // options: DefaultFirebaseOptions.currentPlatform,
  );

  // register background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // init NotificationManager (captures initial message)
  await FirebaseNotificationsManager().init();

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  registerDependencies();
  runApp(const MyApp());
}

final GoogleSignIn googleSignIn = GoogleSignIn();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // NotificationManager.navigateToItemDetail(message);
  // print("when app in bg");
  // showNotification(message);
}

/*Future<void> showNotification(RemoteMessage? remoteMessage) async {
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  final String? title = remoteMessage?.notification?.title;
  final String? messageBody = remoteMessage?.notification?.body;

  var response = await Dio().get(
    remoteMessage?.data['largeIcon'],
    options: Options(responseType: ResponseType.bytes),
  );
  AndroidBitmap<Object> androidBitmap = ByteArrayAndroidBitmap.fromBase64String(base64Encode(response.data));

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    importance: Importance.high,
    showBadge: true,
    enableLights: true,
  );
  var android = AndroidNotificationDetails(
    channel.id,
    channel.name,
    priority: Priority.high,
    importance: Importance.high,
    enableLights: true,
    largeIcon: androidBitmap,
  );
  var iOS = const DarwinNotificationDetails();
  var platform = NotificationDetails(android: android, iOS: iOS);
  printLog(tag: '', msg: 'show my notification');
  await flutterLocalNotificationsPlugin.show(
    remoteMessage.hashCode,
    // math.Random().nextInt(1000), // id
    title, // title
    messageBody, // messageBody
    platform,
    payload: jsonEncode(remoteMessage?.data),
  );
}

@pragma("vm:entry-point")
Future onSelectNotification(NotificationResponse? body) async {
  log("onSelectNotification data = ${body?.payload}");
  if (body != null && body.payload!.isNotEmpty) {
    // NotificationManager.navigateToItemDetail(RemoteMessage(data: jsonDecode(body.payload!)));
  }
}*/

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  final StreamController<String?> selectNotificationStream = StreamController<String?>.broadcast();

  @override
  void initState() {
    super.initState();

    _requestPermissions();
    // FirebaseNotificationsManager().initialize(context);
    // initFirebaseCrashlytics();

    //TODO : NOTIFICATION MANAGEMENT STEP - 1
    // NotificationManager.init(newContext: context);
    // _configureSelectNotificationSubject();

    //TODO : NOTIFICATION MANAGEMENT STEP - 2
    // initBasicSettings();

    //TODO : NOTIFICATION MANAGEMENT STEP - 3
    // getInitialMessage used when app is terminated and open particular screen
    /*FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) async {
      if (message != null) {
        handleMessage(remoteMessage: message);
      }
    });*/

    //TODO : NOTIFICATION MANAGEMENT STEP - 4
    /// HERE ., in new firebase messaging plugin onMessage (onConfigure) converted into "onMessage".
    /*FirebaseMessaging.onMessage.listen((RemoteMessage? message) async {
      log("onMessage remote msg notification= ${message?.notification!.title}");
      log("onMessageNewLog= ${jsonEncode(message?.toMap())}");
      RemoteNotification? notification = message?.notification;
      AndroidNotification? android = message?.notification?.android;

      if (notification != null && android != null) {
        showNotification(message);
      }
    });

    //TODO : NOTIFICATION MANAGEMENT STEP - 5
    /// HERE ., in new firebase messaging plugin onLunch and onResume converted into "onMessageOpenedApp".
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage remoteMessage) {
      // log("onMessageOpenedApp remote msg = ${remoteMessage.data}");
      handleMessage(remoteMessage: remoteMessage);
    });

    //TODO : NOTIFICATION MANAGEMENT STEP - 6
    FirebaseMessaging.instance.requestPermission(
      sound: true,
      badge: true,
      alert: true,
      provisional: true
    );

    //TODO : NOTIFICATION MANAGEMENT STEP - 7
    FirebaseMessaging.instance.setAutoInitEnabled(true);*/

  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppString.appName,
      defaultTransition: Transition.cupertino,
      debugShowCheckedModeBanner: false,
      routes: {
        "/price_alert": (context) => PriceAlertsScreen(scannerData: Scanners())
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColor.primaryColor),
        splashColor: AppColor.white.withValues(alpha: 0.1),
        highlightColor: AppColor.white.withValues(alpha: 0.1),
        scaffoldBackgroundColor: AppColor.appBgColor,
        useMaterial3: true,
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.0),boldText: false),
          child: child!,
        );
      },
      home: SplashScreen(from: 'main'),
    );
  }

  Future<void> _requestPermissions() async {
    if (Platform.isIOS || Platform.isMacOS) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    } else if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      final bool? granted = await androidImplementation?.requestNotificationsPermission();
      if (!granted!) {
        AppController.openPerAlertDialog(isNotification: true);
      }
    }
  }

  // Future<void> initFirebaseCrashlytics() async {
  //   await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  //   FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  // }

/*  void _configureSelectNotificationSubject() {
    selectNotificationStream.stream.listen(
          (String? payload) async {
        // handleMessage(remoteMessage: payload);
      },
    );
  }

  Future<void> initBasicSettings() async {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    // await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    // FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

    var android = const AndroidInitializationSettings('ic_notification');
    var iOS = const DarwinInitializationSettings();
    var initSettings = InitializationSettings(android: android, iOS: iOS);

    await flutterLocalNotificationsPlugin.initialize(initSettings,
        onDidReceiveNotificationResponse: onSelectNotification,
        onDidReceiveBackgroundNotificationResponse: onSelectNotification);

    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> handleMessage({RemoteMessage? remoteMessage}) async {
    log("handleMessage data = $remoteMessage");
    NotificationManager.navigateToItemDetail(remoteMessage!);
  }*/

/*  Future<Uint8List> loadAssetImage(String assetPath) async {
    ByteData byteData = await rootBundle.load(assetPath);
    return byteData.buffer.asUint8List();
  }

  Future<void> showNotification(RemoteMessage? remoteMessage) async {
    final String? title = remoteMessage?.notification?.title;
    final String? messageBody = remoteMessage?.notification?.body;

    // final String largeIconPath = await downloadAndSaveFile(remoteMessage?.notification?.android?.imageUrl ?? '', 'largeIcon');
    // final BigPictureStyleInformation bigPictureStyleInformation = BigPictureStyleInformation(
    //   FilePathAndroidBitmap(largeIconPath),
    //   contentTitle: remoteMessage?.notification?.title ?? '',
    //   summaryText: remoteMessage?.notification?.body ?? '',
    // );

    var res = await loadAssetImage('assets/icons/ic_notification.svg');
    AndroidBitmap<Object> androidBitmap = ByteArrayAndroidBitmap.fromBase64String(base64Encode(res));

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      importance: Importance.high,
      showBadge: true,
      enableLights: true,
    );
    var android = AndroidNotificationDetails(
      channel.id,
      channel.name,
      priority: Priority.high,
      importance: Importance.high,
      enableLights: true,
      largeIcon: androidBitmap,
      // styleInformation: bigPictureStyleInformation,

    );
    var iOS = const DarwinNotificationDetails();
    var platform = NotificationDetails(android: android, iOS: iOS);
    await flutterLocalNotificationsPlugin.show(
      math.Random().nextInt(1000), // id
      title, // title
      messageBody, // messageBody
      platform,
      payload: jsonEncode(remoteMessage?.data),
    );
  }

  Future<String> downloadAndSaveFile(String url, String fileName) async {
    if (url.isEmpty) return '';
    final directory = await getApplicationDocumentsDirectory();
    var response = await Dio().get(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final filePath = '${directory.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(response.data);
    return filePath;
  }*/

}
