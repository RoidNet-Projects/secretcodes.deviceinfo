import 'dart:io';
import 'package:flutter/services.dart';

class PlatformService {
  static const _channel = MethodChannel('com.roidnet/platform_detect');

  static bool? _hasGms;
  static bool? _hasHms;

  static Future<bool> hasGms() async {
    if (_hasGms != null) return _hasGms!;
    if (!Platform.isAndroid) {
      _hasGms = false;
      return false;
    }
    try {
      _hasGms = await _channel.invokeMethod('hasGms') ?? false;
    } on PlatformException {
      _hasGms = false;
    } catch (_) {
      _hasGms = false;
    }
    return _hasGms ?? false;
  }

  static Future<bool> hasHms() async {
    if (_hasHms != null) return _hasHms!;
    if (!Platform.isAndroid) {
      _hasHms = false;
      return false;
    }
    try {
      _hasHms = await _channel.invokeMethod('hasHms') ?? false;
    } on PlatformException {
      _hasHms = false;
    } catch (_) {
      _hasHms = false;
    }
    return _hasHms ?? false;
  }

  static Future<bool> shouldUseHms() async {
    final gms = await hasGms();
    final hms = await hasHms();
    return !gms && hms;
  }
}
