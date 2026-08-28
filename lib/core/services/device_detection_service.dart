import 'dart:io';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DetectedDeviceInfo {
  final String brand;
  final String model;
  final String osVersion;
  final String sdkInt;
  final String manufacturer;
  final String board;
  final String hardware;
  final String supportedAbis;
  final String matchedOemKey; // SAMSUNG, XIAOMI, HUAWEI, BBK, SONY, APPLE, ASUS, GOOGLE, UNIVERSAL
  final bool isPhysical;

  DetectedDeviceInfo({
    required this.brand,
    required this.model,
    required this.osVersion,
    required this.sdkInt,
    required this.manufacturer,
    required this.board,
    required this.hardware,
    required this.supportedAbis,
    required this.matchedOemKey,
    required this.isPhysical,
  });
}

class LiveHealthStats {
  final int batteryLevel;
  final BatteryState batteryState;
  final String networkType;
  final int processorCores;

  LiveHealthStats({
    required this.batteryLevel,
    required this.batteryState,
    required this.networkType,
    required this.processorCores,
  });
}

class DeviceDetectionService {
  DeviceDetectionService._();
  static final DeviceDetectionService instance = DeviceDetectionService._();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final Battery _battery = Battery();
  final Connectivity _connectivity = Connectivity();

  DetectedDeviceInfo? _cachedInfo;

  Future<DetectedDeviceInfo> getDeviceInfo() async {
    if (_cachedInfo != null) return _cachedInfo!;

    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        final brand = androidInfo.brand.trim();
        final manufacturer = androidInfo.manufacturer.trim();
        final model = androidInfo.model.trim();
        final sdk = androidInfo.version.sdkInt.toString();
        final release = androidInfo.version.release;
        final board = androidInfo.board;
        final hardware = androidInfo.hardware;
        final abis = androidInfo.supportedAbis.join(', ');

        final oemKey = _matchOemKey(brand, manufacturer);

        _cachedInfo = DetectedDeviceInfo(
          brand: brand.isNotEmpty ? _capitalize(brand) : 'Android',
          model: model.isNotEmpty ? model : 'Generic Android Device',
          osVersion: 'Android $release',
          sdkInt: 'API $sdk',
          manufacturer: _capitalize(manufacturer),
          board: board,
          hardware: hardware,
          supportedAbis: abis,
          matchedOemKey: oemKey,
          isPhysical: androidInfo.isPhysicalDevice,
        );
        return _cachedInfo!;
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        final model = iosInfo.model;
        final systemVersion = iosInfo.systemVersion;

        _cachedInfo = DetectedDeviceInfo(
          brand: 'Apple',
          model: iosInfo.utsname.machine.isNotEmpty ? iosInfo.utsname.machine : model,
          osVersion: 'iOS $systemVersion',
          sdkInt: 'iOS',
          manufacturer: 'Apple Inc.',
          board: iosInfo.utsname.sysname,
          hardware: iosInfo.utsname.nodename,
          supportedAbis: 'arm64',
          matchedOemKey: 'APPLE',
          isPhysical: iosInfo.isPhysicalDevice,
        );
        return _cachedInfo!;
      }
    } catch (e) {
      debugPrint('DeviceDetectionService error: $e');
    }

    _cachedInfo = DetectedDeviceInfo(
      brand: 'Universal',
      model: 'Smart Device',
      osVersion: 'Android / iOS',
      sdkInt: 'N/A',
      manufacturer: 'OEM',
      board: 'Universal Board',
      hardware: 'Generic',
      supportedAbis: 'arm64-v8a',
      matchedOemKey: 'UNIVERSAL',
      isPhysical: true,
    );
    return _cachedInfo!;
  }

  Future<LiveHealthStats> getLiveHealthStats() async {
    int batLevel = 85;
    BatteryState batState = BatteryState.charging;
    String netType = 'Wi-Fi / 5G';
    int cores = Platform.numberOfProcessors;

    try {
      batLevel = await _battery.batteryLevel;
      batState = await _battery.batteryState;
    } catch (e) {
      debugPrint('Battery info fetch error: $e');
    }

    try {
      final connResults = await _connectivity.checkConnectivity();
      if (connResults.contains(ConnectivityResult.wifi)) {
        netType = 'Wi-Fi Active';
      } else if (connResults.contains(ConnectivityResult.mobile)) {
        netType = 'Cellular 4G/5G';
      } else if (connResults.contains(ConnectivityResult.none)) {
        netType = 'Offline';
      }
    } catch (e) {
      debugPrint('Connectivity fetch error: $e');
    }

    return LiveHealthStats(
      batteryLevel: batLevel,
      batteryState: batState,
      networkType: netType,
      processorCores: cores,
    );
  }

  String _matchOemKey(String brand, String manufacturer) {
    final b = brand.toLowerCase();
    final m = manufacturer.toLowerCase();

    if (b.contains('samsung') || m.contains('samsung')) return 'SAMSUNG';
    if (b.contains('xiaomi') || m.contains('xiaomi') || b.contains('redmi') || b.contains('poco')) return 'XIAOMI';
    if (b.contains('huawei') || m.contains('huawei') || b.contains('honor')) return 'HUAWEI';
    if (b.contains('oppo') || b.contains('realme') || b.contains('oneplus') || b.contains('vivo') || b.contains('iqoo')) return 'BBK';
    if (b.contains('sony')) return 'SONY';
    if (b.contains('asus')) return 'ASUS';
    if (b.contains('google') || m.contains('google')) return 'GOOGLE';
    if (b.contains('motorola') || m.contains('motorola')) return 'MOTOROLA';
    if (b.contains('nokia')) return 'NOKIA';
    if (b.contains('apple')) return 'APPLE';

    return 'UNIVERSAL';
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
