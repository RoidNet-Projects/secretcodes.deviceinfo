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

        final cleanBrand = brand.isNotEmpty ? _capitalize(brand) : 'Android';
        final friendlyModel = _resolveMarketingModel(cleanBrand, model, androidInfo.product, androidInfo.device);
        final oemKey = _matchOemKey(brand, manufacturer);

        _cachedInfo = DetectedDeviceInfo(
          brand: cleanBrand,
          model: friendlyModel,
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
        final machine = iosInfo.utsname.machine;
        final friendlyModel = _resolveIosModel(machine.isNotEmpty ? machine : iosInfo.model);
        final systemVersion = iosInfo.systemVersion;

        _cachedInfo = DetectedDeviceInfo(
          brand: 'Apple',
          model: friendlyModel,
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

  String _resolveMarketingModel(String brand, String rawModel, String product, String device) {
    final m = rawModel.trim();
    final lower = m.toLowerCase();

    // Check for Emulator strings
    if (lower.contains('sdk_gphone') || lower.contains('emulator') || lower.contains('generic') || lower.contains('goldfish')) {
      return 'Android Virtual Device (Emulator)';
    }

    // Samsung Galaxy Model Mapping
    if (m.startsWith('SM-') || brand.equalsIgnoreCase('Samsung')) {
      if (m.startsWith('SM-S928')) return 'Galaxy S24 Ultra';
      if (m.startsWith('SM-S926')) return 'Galaxy S24+';
      if (m.startsWith('SM-S921')) return 'Galaxy S24';
      if (m.startsWith('SM-S918')) return 'Galaxy S23 Ultra';
      if (m.startsWith('SM-S916')) return 'Galaxy S23+';
      if (m.startsWith('SM-S911')) return 'Galaxy S23';
      if (m.startsWith('SM-S908')) return 'Galaxy S22 Ultra';
      if (m.startsWith('SM-S906')) return 'Galaxy S22+';
      if (m.startsWith('SM-S901')) return 'Galaxy S22';
      if (m.startsWith('SM-G998')) return 'Galaxy S21 Ultra';
      if (m.startsWith('SM-G996')) return 'Galaxy S21+';
      if (m.startsWith('SM-G991')) return 'Galaxy S21';
      if (m.startsWith('SM-F946')) return 'Galaxy Z Fold 5';
      if (m.startsWith('SM-F936')) return 'Galaxy Z Fold 4';
      if (m.startsWith('SM-F731')) return 'Galaxy Z Flip 5';
      if (m.startsWith('SM-F721')) return 'Galaxy Z Flip 4';
      if (m.startsWith('SM-A556')) return 'Galaxy A55 5G';
      if (m.startsWith('SM-A546')) return 'Galaxy A54 5G';
      if (m.startsWith('SM-A536')) return 'Galaxy A53 5G';
      if (m.startsWith('SM-A346')) return 'Galaxy A34 5G';
      if (m.startsWith('SM-A156')) return 'Galaxy A15 5G';
      if (m.startsWith('SM-A145')) return 'Galaxy A14';
      if (m.startsWith('SM-A055')) return 'Galaxy A05';
      if (m.startsWith('SM-N986')) return 'Galaxy Note 20 Ultra';
      if (m.startsWith('SM-N981')) return 'Galaxy Note 20';
      if (m.startsWith('SM-N975')) return 'Galaxy Note 10+';

      if (m.startsWith('SM-')) {
        return 'Galaxy ($m)';
      }
    }

    // Google Pixel
    if (brand.equalsIgnoreCase('Google')) {
      if (!m.toLowerCase().contains('pixel')) {
        return 'Pixel $m';
      }
      return m;
    }

    // Xiaomi / Redmi / Poco
    if (brand.equalsIgnoreCase('Xiaomi') || brand.equalsIgnoreCase('Redmi') || brand.equalsIgnoreCase('Poco')) {
      if (m.startsWith('23') || m.startsWith('22') || m.startsWith('21') || m.startsWith('M20') || m.startsWith('M21')) {
        if (product.isNotEmpty && !product.startsWith('2')) {
          return '${_capitalize(product)} ($m)';
        }
      }
    }

    // If model already contains brand name (e.g. "OnePlus 12"), avoid duplicating
    if (m.toLowerCase().startsWith(brand.toLowerCase())) {
      return m.substring(brand.length).trim();
    }

    return m.isNotEmpty ? m : 'Smart Device';
  }

  String _resolveIosModel(String machine) {
    const iosMap = {
      'iPhone16,1': 'iPhone 15 Pro',
      'iPhone16,2': 'iPhone 15 Pro Max',
      'iPhone15,4': 'iPhone 15',
      'iPhone15,5': 'iPhone 15 Plus',
      'iPhone15,2': 'iPhone 14 Pro',
      'iPhone15,3': 'iPhone 14 Pro Max',
      'iPhone14,7': 'iPhone 14',
      'iPhone14,8': 'iPhone 14 Plus',
      'iPhone14,2': 'iPhone 13 Pro',
      'iPhone14,3': 'iPhone 13 Pro Max',
      'iPhone14,5': 'iPhone 13',
      'iPhone14,4': 'iPhone 13 mini',
      'iPhone13,2': 'iPhone 12',
      'iPhone13,3': 'iPhone 12 Pro',
      'iPhone13,4': 'iPhone 12 Pro Max',
      'iPhone13,1': 'iPhone 12 mini',
      'iPhone12,1': 'iPhone 11',
      'iPhone12,3': 'iPhone 11 Pro',
      'iPhone12,5': 'iPhone 11 Pro Max',
      'iPhone12,8': 'iPhone SE (2nd Gen)',
      'iPhone14,6': 'iPhone SE (3rd Gen)',
    };
    return iosMap[machine] ?? machine;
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
    if (b.contains('oppo')) return 'OPPO';
    if (b.contains('vivo') || b.contains('iqoo')) return 'VIVO';
    if (b.contains('realme')) return 'REALME';
    if (b.contains('oneplus') || b.contains('bbk')) return 'BBK';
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

extension _StringCaseExt on String {
  bool equalsIgnoreCase(String other) => toLowerCase() == other.toLowerCase();
}

