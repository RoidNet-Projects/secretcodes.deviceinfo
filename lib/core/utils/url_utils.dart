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

  static Future<bool> launchSystemSetting(BuildContext context, String intentAction) async {
    try {
      final uri = Uri.parse('intent:#Intent;action=$intentAction;end');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (e) {
      debugPrint('Launch system setting error: $e');
    }
    return false;
  }
}
