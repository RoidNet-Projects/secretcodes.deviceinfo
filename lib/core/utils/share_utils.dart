import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';

class ShareUtils {
  static Future<void> shareApp(BuildContext context, GlobalKey? shareKey) async {
    final box = shareKey?.currentContext?.findRenderObject() as RenderBox? ??
        context.findRenderObject() as RenderBox?;
    final l10n = AppLocalizations.of(context)!;
    final subject = l10n.shareSubject;
    final text = l10n.shareText;

    await Share.share(
      text,
      subject: subject,
      sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
    );
  }

  static Future<void> shareCode(BuildContext context, String codeTitle, String codeString, GlobalKey? shareKey) async {
    final box = shareKey?.currentContext?.findRenderObject() as RenderBox? ??
        context.findRenderObject() as RenderBox?;
    final l10n = AppLocalizations.of(context)!;
    final text = '$codeTitle\n$codeString\n\n${l10n.sharedViaApp}';

    await Share.share(
      text,
      subject: codeTitle,
      sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
    );
  }
}
