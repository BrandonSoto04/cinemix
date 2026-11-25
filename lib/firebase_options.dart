// File generated manually for CineMix (cinemix-6a7a4)
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC4xR0rOnqt6S90J7mJqEEacnLfC3jDRfk',
    appId: '1:539454734352:android:31336abf8b51bd8fa3ca95',
    messagingSenderId: '539454734352',
    projectId: 'cinemix-6a7a4',
    storageBucket: 'cinemix-6a7a4.firebasestorage.app',
  );
}