// Generated from android/app/google-services.json for Android. Add other
// platforms with `flutterfire configure` when you enable them in Firebase.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions are not configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD2Rt9vgmr2-Nt71OhRMLuWwf9wbss6t-8',
    appId: '1:848541733329:android:d8ab23b127ba71b4e450f0',
    messagingSenderId: '848541733329',
    projectId: 'dairy-entry-app',
    storageBucket: 'dairy-entry-app.firebasestorage.app',
  );
}
