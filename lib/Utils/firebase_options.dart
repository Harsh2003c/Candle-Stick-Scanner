import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {

    // ignore: missing_enum_constant_in_switch
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.fuchsia:
      // TODO: Handle this case.
      case TargetPlatform.linux:
      // TODO: Handle this case.
      case TargetPlatform.macOS:
      // TODO: Handle this case.
      case TargetPlatform.windows:
      // TODO: Handle this case.
    }

    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDSSgN-yWkIjBmUP2Qo2CqdBpwZGmmrv70',
    appId: '1:96311806892:android:c8152419226d4f701a4809',
    projectId: 'css-test-cf3da',
    messagingSenderId: "",
    storageBucket: "",
  );

  static  FirebaseOptions ios = FirebaseOptions(
    apiKey: '',
    appId: '',
    projectId: '',
    messagingSenderId: "",
    storageBucket: "",
  );
}