import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';

class UrlUtils {
  static Future<void> launchWebUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static Future<bool> dialCode(BuildContext context, String code) async {
    // If it's a calculator code like .12345+=, copy and show instructions
    if (code.startsWith('.')) {
      await copyToClipboard(context, code);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.protoCalcDesc),
            backgroundColor: const Color(0xFF6366F1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return true;
    }

    try {
      final encoded = Uri.encodeComponent(code);
      final uri = Uri.parse('tel:$encoded');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (e) {
      debugPrint('Dial error: $e');
    }

    // Fallback if dialer intent fails: copy code to clipboard
    if (context.mounted) {
      await copyToClipboard(context, code);
    }
    return false;
  }

  static Future<void> copyToClipboard(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.codeCopied(text)),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  static const MethodChannel _platformChannel = MethodChannel('com.roidnet/platform_detect');

  static Future<bool> launchSystemSetting(BuildContext context, String intentAction) async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    try {
      final bool? success = await _platformChannel.invokeMethod<bool>(
        'launchSystemSetting',
        {'action': intentAction},
      );
      if (success == true) {
        return true;
      }
    } catch (e) {
      debugPrint('Launch system setting error: $e');
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'هذه القائمة غير مدعومة من الشركة المصنعة لجهازك أو تتطلب إصدار أندرويد مختلف.'
                : 'This setting menu is not supported by your device manufacturer or Android version.',
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
    return false;
  }
}
