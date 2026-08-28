import 'package:flutter_test/flutter_test.dart';
import 'package:secret_codes_device_info/core/config/app_config.dart';

void main() {
  test('AppConfig smoke test', () {
    expect(AppConfig.packageSuffix, 'secretcodes.deviceinfo');
    expect(AppConfig.appNameEn, 'Secret Codes & Mobile Hacks');
  });
}
