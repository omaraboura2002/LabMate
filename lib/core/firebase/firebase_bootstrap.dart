import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

import 'firebase_options_placeholder.dart';

class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<void> initializeIfConfigured() async {
    final options = _currentOptions;
    if (options == null || options.apiKey.isEmpty || options.appId.isEmpty) {
      return;
    }

    if (Firebase.apps.isNotEmpty) {
      return;
    }

    await Firebase.initializeApp(options: options);
  }

  static FirebaseOptions? get _currentOptions {
    if (kIsWeb) {
      return FirebaseOptionsPlaceholder.web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return FirebaseOptionsPlaceholder.android;
      case TargetPlatform.iOS:
        return FirebaseOptionsPlaceholder.ios;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return null;
    }
  }
}
