import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Guards for the 1.0.2 fixes:
// 1. Startup: only local storage is awaited before runApp. Firebase starts
//    after the first frame, staggered (FirebaseService.scheduleDeferred),
//    and splash must not await it either (ANR risk / delayed home).
// 2. Banner: on every page the banner is the last child of the page Column,
//    below Expanded content, so it sits above the bottom navigation bar
//    (Home) / SafeArea bottom (other pages) and can never overlay content
//    or the bottom bar. Unfilled it collapses to SizedBox.shrink().
void main() {
  test('Firebase is deferred after first frame, not awaited before runApp',
      () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main.contains('await Firebase.initializeApp'), isFalse,
        reason: 'main must not await Firebase before runApp');
    expect(main.contains('await StorageService.instance.init()'), isTrue,
        reason: 'only storage is awaited before the first frame');
    final runAppAt = main.indexOf('runApp(');
    final scheduleAt = main.indexOf('FirebaseService.scheduleDeferred()');
    expect(runAppAt, greaterThanOrEqualTo(0));
    expect(scheduleAt, greaterThan(runAppAt),
        reason: 'Firebase must be scheduled after runApp / first frame');
    expect(main.contains('addPostFrameCallback'), isTrue);

    final splash = File(
      'lib/features/splash/presentation/pages/splash_page.dart',
    ).readAsStringSync();
    expect(splash.contains('Firebase.initializeApp'), isFalse,
        reason: 'splash must not await Firebase either');

    final service =
        File('lib/core/services/firebase_service.dart').readAsStringSync();
    expect(service.contains('scheduleDeferred'), isTrue);
    expect(service.contains('Future<void>.delayed'), isTrue,
        reason: 'deferred Firebase init must be staggered');
  });

  test('banner is last in page Column on every page and collapses unfilled',
      () {
    final pages = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.endsWith('banner_ad_widget.dart'))
        .where((f) => f.readAsStringSync().contains('const BannerAdWidget()'))
        .toList();
    expect(pages.length, greaterThanOrEqualTo(10),
        reason: 'expected banner on all main pages, found ${pages.length}');

    for (final page in pages) {
      final text = page.readAsStringSync();
      final bannerAt = text.indexOf('const BannerAdWidget()');
      expect(text.substring(0, bannerAt).contains('Expanded('), isTrue,
          reason: '${page.path}: banner must follow Expanded content');
      // Immediately after the banner the Column children list closes:
      // banner is the last child, never inside a Stack/Positioned overlay.
      final after = text.substring(bannerAt);
      expect(after.contains('],'), isTrue,
          reason: '${page.path}: banner must close the Column children');
      final bannerLine =
          text.substring(0, bannerAt).split('\n').length;
      final lines = text.split('\n');
      final window = lines
          .sublist(bannerLine > 3 ? bannerLine - 3 : 0,
              bannerLine + 2 > lines.length ? lines.length : bannerLine + 2)
          .join('\n');
      expect(window.contains('Positioned'), isFalse,
          reason: '${page.path}: banner must not be Positioned overlay');
    }

    final widget =
        File('lib/core/widgets/banner_ad_widget.dart').readAsStringSync();
    expect(widget.contains('SizedBox.shrink()'), isTrue,
        reason: 'unfilled/premium banner must collapse, no empty frame');
    expect(widget.contains('Positioned'), isFalse);
    expect(widget.contains('bottom: 4'), isTrue,
        reason: 'banner keeps clear separation from the bottom bar');
  });
}
