// File generated for FitTrack Firebase project fittrack-fd80e.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
      case TargetPlatform.macOS:
        return ios;
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDqguO0QNjMcbdc5HZOUqStjRb9I9aTKgs',
    appId: '1:786630236333:web:61c65020b9491e47af0e24',
    messagingSenderId: '786630236333',
    projectId: 'fittrack-fd80e',
    authDomain: 'fittrack-fd80e.firebaseapp.com',
    storageBucket: 'fittrack-fd80e.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAEcHlqt-hmkf7pGUTeZAVmadszVSNy1dQ',
    appId: '1:786630236333:android:b9610412977ac5cbaf0e24',
    messagingSenderId: '786630236333',
    projectId: 'fittrack-fd80e',
    storageBucket: 'fittrack-fd80e.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDG_RgjuhAbUQdR-gfiuai0-3V-v6-enYc',
    appId: '1:786630236333:ios:6580ee9cbf857858af0e24',
    messagingSenderId: '786630236333',
    projectId: 'fittrack-fd80e',
    storageBucket: 'fittrack-fd80e.firebasestorage.app',
    iosBundleId: 'com.fittrack.fitTrack',
  );
}
