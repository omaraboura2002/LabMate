import 'package:firebase_core/firebase_core.dart';

class FirebaseOptionsPlaceholder {
  const FirebaseOptionsPlaceholder._();

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyCUZAnkC4P2a7rC87cV1MkPsLyMH0QvCSw',
    appId: '1:979339144751:android:c062774666da918ac6a0da',
    messagingSenderId: '979339144751',
    projectId: 'labmate-6516e',
    storageBucket: 'labmate-6516e.firebasestorage.app',
  );

  static const ios = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    storageBucket: '',
    iosBundleId: '',
  );

  static const web = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    authDomain: '',
    storageBucket: '',
  );

  static bool get isConfigured {
    return android.apiKey.isNotEmpty ||
        ios.apiKey.isNotEmpty ||
        web.apiKey.isNotEmpty;
  }
}
