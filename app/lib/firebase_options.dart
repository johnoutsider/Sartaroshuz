// iOS isn't registered in the `sartaroshapp` Firebase project yet. Replace
// the `ios` options below (or regenerate this whole file via
// `flutterfire configure`) once an iOS app is added in the console.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Sarthros only targets Android and iOS.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBSVrgUzOwjHLwbwfokmsm6W9GfG-EnqVY',
    appId: '1:448699691482:android:a9d3ea8cafa6e7b41110e3',
    messagingSenderId: '448699691482',
    projectId: 'sartaroshapp',
    storageBucket: 'sartaroshapp.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME',
    iosBundleId: 'REPLACE_ME',
  );
}
