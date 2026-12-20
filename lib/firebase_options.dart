// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// VarDrop (`vardrop-74854`) Firebase istemci yapılandırması.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD2oZTh6gIVpIYuLDnrMxDUhHj_k_b7FJA',
    appId: '1:248845631806:android:72ec012be7238fb653ec6f',
    messagingSenderId: '248845631806',
    projectId: 'vardrop-74854',
    storageBucket: 'vardrop-74854.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD2oZTh6gIVpIYuLDnrMxDUhHj_k_b7FJA',
    appId: '1:248845631806:android:72ec012be7238fb653ec6f',
    messagingSenderId: '248845631806',
    projectId: 'vardrop-74854',
    storageBucket: 'vardrop-74854.firebasestorage.app',
    iosBundleId: 'com.vardrop.vardrop',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD2oZTh6gIVpIYuLDnrMxDUhHj_k_b7FJA',
    appId: '1:248845631806:web:cfe7c077eb98e73053ec6f',
    messagingSenderId: '248845631806',
    projectId: 'vardrop-74854',
    authDomain: 'vardrop-74854.firebaseapp.com',
    storageBucket: 'vardrop-74854.firebasestorage.app',
  );
}
