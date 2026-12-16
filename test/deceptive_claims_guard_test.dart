import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Guard against the Deceptive Behavior rejection coming back: the store
// listing and in-app text must not promise hacks/unlocking/speed-ups or
// repairs the app cannot guarantee.
void main() {
  test('no deceptive claims in listing or UI strings', () {
    const banned = [
      'mobile hacks',
      'power hacks',
      'speed up your phone',
      'unlock hidden',
      'hidden potential',
      '100% safe',
      'ghosting cure',
      'pixel restorer',
      'anti-spy',
    ];
    final files = <File>[
      ...Directory('lib/l10n').listSync(recursive: true).whereType<File>(),
      ...Directory('store').listSync(recursive: true).whereType<File>(),
      File('pubspec.yaml'),
      File('android/app/src/main/AndroidManifest.xml'),
    ];
    for (final f in files) {
      final text = f.readAsStringSync().toLowerCase();
      for (final b in banned) {
        // The disclaimer may mention what the app does NOT do.
        final cleaned = text
            .replaceAll('does not unlock features', '')
            .replaceAll('speed up your phone, or modify', '');
        expect(cleaned.contains(b), isFalse,
            reason: '${f.path} contains banned claim: $b');
      }
    }
  });
}
