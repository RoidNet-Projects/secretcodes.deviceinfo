import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Deferred Firebase startup.
///
/// Firebase is NOT initialized before `runApp`: awaiting it in `main()`
/// delayed the first frame and was an ANR risk on slow devices. `main()`
/// schedules it after the first frame with a short stagger, so the splash
/// and home screens render first. Anything that actually needs Firebase
/// (Firestore update check, feedback) awaits [ensureInitialized], which
/// returns the same scheduled future instead of starting a second init.
class FirebaseService {
  FirebaseService._();

  static Future<void>? _initFuture;

  /// Schedule initialization after the first frame, staggered by [delay]
  /// so it does not compete with splash/home rendering and ad startup.
  static void scheduleDeferred({
    Duration delay = const Duration(seconds: 2),
  }) {
    _initFuture ??= Future<void>.delayed(delay, _init);
  }

  /// Await Firebase readiness. If deferred init was already scheduled this
  /// waits for that same future (keeping the stagger); otherwise it starts
  /// initialization now. Safe to call repeatedly.
  static Future<void> ensureInitialized() {
    return _initFuture ??= _init();
  }

  static Future<void> _init() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
    } catch (e) {
      debugPrint('Firebase/Crashlytics init error: $e');
    }
  }
}
