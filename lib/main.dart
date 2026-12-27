import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'app.dart';
import 'core/services/firebase_service.dart';
import 'core/services/storage_service.dart';

void main() async {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Only local storage is awaited before the first frame: settings and
    // favorites need it immediately and it is fast and on-device.
    await StorageService.instance.init();

    // Firebase is deliberately NOT awaited here. Awaiting it before runApp
    // delayed the first frame (ANR risk on slow devices); it now starts
    // after the first frame, staggered, via FirebaseService.
    runApp(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FirebaseService.scheduleDeferred();
    });
  }, (error, stack) {
    // Crashlytics only exists once deferred Firebase init has run.
    if (Firebase.apps.isNotEmpty) {
      try {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return;
      } catch (_) {
        // Fall through to debugPrint below.
      }
    }
    debugPrint('Uncaught error (Crashlytics not ready): $error');
  });
}
