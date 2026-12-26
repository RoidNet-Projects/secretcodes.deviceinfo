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
    // Only text is scanned. store/ also holds the screenshots, and reading a
    // PNG as UTF-8 throws, which made this guard fail on its own assets rather
    // than on a claim.
    const textExtensions = {
      '.txt', '.json', '.yaml', '.yml', '.md', '.html', '.xml', '.strings',
      '.csv', '.dart', '.plist',
    };
    bool isText(File f) {
      final path = f.path.toLowerCase();
      return textExtensions.any(path.endsWith);
    }

    Iterable<File> textFilesIn(String dir) {
      final d = Directory(dir);
      if (!d.existsSync()) return const <File>[];
      return d.listSync(recursive: true).whereType<File>().where(isText);
    }

    final files = <File>[
      ...textFilesIn('lib/l10n'),
      ...textFilesIn('store'),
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
