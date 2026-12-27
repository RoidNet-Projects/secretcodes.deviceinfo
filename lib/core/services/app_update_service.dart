import 'dart:io';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:in_app_update/in_app_update.dart';

import '../config/app_config.dart';
import 'firebase_service.dart';

class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  Future<void> checkForUpdates(BuildContext context, {bool isManualCheck = false}) async {
    try {
      // Firebase starts deferred after the first frame; wait for that same
      // scheduled init instead of touching Firestore before it exists.
      await FirebaseService.ensureInitialized();
      final doc = await FirebaseFirestore.instance
          .collection('config')
          .doc('app_control')
          .get();

      if (!doc.exists || doc.data() == null) {
        if (isManualCheck && context.mounted) {
          _showNoUpdateSnackBar(context);
        }
        return;
      }

      final data = doc.data()!;
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final fullPackageName = packageInfo.packageName;
      final packageKeyUnderscore = fullPackageName.replaceAll('.', '_');
      final packageSuffix = AppConfig.packageSuffix;

      Map<String, dynamic> config = data;
      if (data.containsKey(packageKeyUnderscore) && data[packageKeyUnderscore] is Map) {
        config = Map<String, dynamic>.from(data[packageKeyUnderscore]);
      } else if (data.containsKey(fullPackageName) && data[fullPackageName] is Map) {
        config = Map<String, dynamic>.from(data[fullPackageName]);
      } else if (data.containsKey(packageSuffix) && data[packageSuffix] is Map) {
        config = Map<String, dynamic>.from(data[packageSuffix]);
      }

      final platformKey = Platform.isIOS ? 'ios' : 'android';
      Map<String, dynamic> platformConfig = config;
      if (config.containsKey(platformKey) && config[platformKey] is Map) {
        platformConfig = Map<String, dynamic>.from(config[platformKey]);
      }

      dynamic getField(String key) {
        return platformConfig[key] ?? config[key] ?? data[key];
      }

      final latestVersion = (getField('latest_version') ?? '').toString().trim();
      final minVersion = (getField('min_version') ?? '').toString().trim();

      final rawForce = getField('force_update');
      final isForceExplicitlyFalse = rawForce == false || (rawForce != null && rawForce.toString().toLowerCase() == 'false');
      final isForceUpdate = rawForce == true || rawForce.toString().toLowerCase() == 'true';

      if (latestVersion.isEmpty) {
        if (isManualCheck && context.mounted) {
          _showNoUpdateSnackBar(context);
        }
        return;
      }

      final needsUpdate = _isVersionLower(currentVersion, latestVersion);
      final isMinVersionMandatory = minVersion.isNotEmpty && _isVersionLower(currentVersion, minVersion);
      final isMandatory = !isForceExplicitlyFalse && (isForceUpdate || isMinVersionMandatory);

      if (needsUpdate) {
        final isAr = context.mounted && Localizations.localeOf(context).languageCode == 'ar';

        final title = isAr
            ? (getField('update_title_ar') ?? 'تحديث جديد متوفر 🚀').toString()
            : (getField('update_title_en') ?? 'New Update Available 🚀').toString();

        final msg = isAr
            ? (getField('update_msg_ar') ?? 'يتوفر إصدار جديد ($latestVersion) يتضمن تحسينات وميزات جديدة. يرجى التحديث الآن.').toString()
            : (getField('update_msg_en') ?? 'A new version ($latestVersion) is available with improvements. Please update now.').toString();

        final defaultStoreUrl = Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl;
        final rawStoreUrl = Platform.isIOS
            ? (getField('store_url_ios') ?? getField('store_url') ?? defaultStoreUrl)
            : (getField('store_url_android') ?? getField('store_url') ?? defaultStoreUrl);
        final storeUrl = rawStoreUrl.toString();

        if (Platform.isAndroid && isMandatory) {
          try {
            final updateInfo = await InAppUpdate.checkForUpdate();
            if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
              await InAppUpdate.performImmediateUpdate();
              return;
            }
          } catch (e) {
            debugPrint('InAppUpdate failed, falling back to dialog: $e');
          }
        }

        if (context.mounted) {
          _showUpdateDialog(
            context: context,
            title: title,
            msg: msg,
            storeUrl: storeUrl,
            isMandatory: isMandatory,
          );
        }
      } else if (isManualCheck && context.mounted) {
        _showNoUpdateSnackBar(context);
      }
    } catch (e) {
      debugPrint('AppUpdateService error: $e');
      if (isManualCheck && context.mounted) {
        _showNoUpdateSnackBar(context);
      }
    }
  }

  bool _isVersionLower(String current, String target) {
    if (target.isEmpty) return false;
    try {
      final cleanCurrent = current.contains('+') ? current.split('+').first : current;
      final cleanTarget = target.contains('+') ? target.split('+').first : target;

      final currentParts = cleanCurrent.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      final targetParts = cleanTarget.split('.').map((e) => int.tryParse(e) ?? 0).toList();

      final maxLength = currentParts.length > targetParts.length ? currentParts.length : targetParts.length;

      for (int i = 0; i < maxLength; i++) {
        final c = i < currentParts.length ? currentParts[i] : 0;
        final t = i < targetParts.length ? targetParts[i] : 0;
        if (c < t) return true;
        if (c > t) return false;
      }
    } catch (_) {}
    return false;
  }

  void _showNoUpdateSnackBar(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isAr ? 'أنت تستخدم أحدث إصدار من التطبيق ✓' : 'You are using the latest app version ✓'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showUpdateDialog({
    required BuildContext context,
    required String title,
    required String msg,
    required String storeUrl,
    required bool isMandatory,
  }) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    showDialog(
      context: context,
      barrierDismissible: !isMandatory,
      builder: (ctx) => PopScope(
        canPop: !isMandatory,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.system_update_rounded, color: Color(0xFF6366F1)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            msg,
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            if (!isMandatory)
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  isAr ? 'لاحقاً' : 'Later',
                ),
              ),
            ElevatedButton(
              onPressed: () async {
                final uri = Uri.parse(storeUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: Text(
                isAr ? 'تحديث الآن' : 'Update Now',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
