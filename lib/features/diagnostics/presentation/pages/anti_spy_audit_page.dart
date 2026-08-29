import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class AntiSpyAuditPage extends StatefulWidget {
  const AntiSpyAuditPage({super.key});

  @override
  State<AntiSpyAuditPage> createState() => _AntiSpyAuditPageState();
}

class _AntiSpyAuditPageState extends State<AntiSpyAuditPage> {
  final List<Map<String, dynamic>> _auditItems = [
    {
      'code': '*#21#',
      'title_en': 'Unconditional Call & Data Forwarding',
      'title_ar': 'تحويل المكالمات والبيانات العام (غير المشروط)',
      'desc_en': 'Detects if all incoming voice, SMS, or cellular data are silently redirected without ringing.',
      'desc_ar': 'يكشف ما إذا كانت جميع المكالمات والرسائل أو حزم البيانات تُحوّل مباشرة دون رنين الهاتف.',
      'risk': 'HIGH',
      'status': 'unchecked',
    },
    {
      'code': '*#62#',
      'title_en': 'Forwarding When Unreachable / Powered Off',
      'title_ar': 'التحويل عند انقطاع التغطية أو إغلاق الجهاز',
      'desc_en': 'Verifies the destination number when phone is offline. Normally routes to official carrier voicemail.',
      'desc_ar': 'يفحص الرقم الوجهة عند إغلاق الهاتف. الوضع الطبيعي أن يكون رقم البريد الصوتي الرسمي للمشغل.',
      'risk': 'MEDIUM',
      'status': 'unchecked',
    },
    {
      'code': '*#67#',
      'title_en': 'Forwarding When Busy or Rejected',
      'title_ar': 'التحويل عند انشغال الخط أو رفض المكالمة',
      'desc_en': 'Identifies if rejected calls are secretly forwarded to a third-party surveillance or external number.',
      'desc_ar': 'يفحص ما إذا كانت المكالمات المرفوضة تُحوّل لرقم خارجي غير مصرح به أو لخدمة مخصصة.',
      'risk': 'MEDIUM',
      'status': 'unchecked',
    },
    {
      'code': '*#06#',
      'title_en': 'IMEI & Device Identity Integrity',
      'title_ar': 'مطابقة الهوية الدولية للجهاز (IMEI)',
      'desc_en': 'Verify that your hardware IMEI matches the number printed on the original box to prevent cloned SIMs.',
      'desc_ar': 'التأكد من تطابق الرقم التسلسلي IMEI للهاتف مع العلبة الأصلية لمنع شرائح الاستنساخ.',
      'risk': 'LOW',
      'status': 'unchecked',
    },
  ];

  Future<void> _dialCode(String code) async {
    final uri = Uri.parse('tel:${Uri.encodeComponent(code)}');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        await Clipboard.setData(ClipboardData(text: code));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Code copied to clipboard: $code'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: code));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Code copied: $code'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  void _markAllChecked() {
    setState(() {
      for (var item in _auditItems) {
        item['status'] = 'checked';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Security sweep completed! Use ##002# if any unauthorized divert is found.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isIos = Platform.isIOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'فاحص أمان المكالمات والتجسس' : 'Anti-Spy & Call Security Audit',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                children: [
                  // Hero Security Banner
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                            : [const Color(0xFF0F172A), const Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.shield_rounded,
                                color: AppColors.primary,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isArabic ? 'حماية خط الاتصال والخصوصية' : 'SIM & Carrier Protection',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isIos
                                        ? (isArabic ? 'متوافق تماماً مع نظام Apple iOS' : 'Fully compatible with Apple iOS')
                                        : (isArabic ? 'متوافق مع جميع شبكات وأجهزة أندرويد' : 'Compatible with all Android networks'),
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.75),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isArabic
                              ? 'توجيه المكالمات غير المصرح به هو أحد أكثر الطرق شيوعاً لاعتراض المكالمات ورسائل التحقق (OTP). تتيح لك هذه الأداة فحص سجلات مقسم الاتصال وإلغاء أي توجيه بلمسة واحدة.'
                              : 'Unauthorized call diverts allow third-parties to secretly intercept voice calls and SMS OTP codes. Run the audit steps below to query your carrier HLR records.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // One-tap cancel master button
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 4,
                          ),
                          icon: const Icon(Icons.phonelink_erase_rounded, size: 20),
                          label: Text(
                            isArabic ? 'إلغاء جميع التحويلات فوراً (##002#)' : 'Cancel All Diverts Instantly (##002#)',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          onPressed: () => _dialCode('##002#'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section Title & Run Sweep
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isArabic ? 'خطوات الفحص الأمني الموصى بها' : 'Audit Checklist',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _markAllChecked,
                        icon: const Icon(Icons.done_all_rounded, size: 18),
                        label: Text(
                          isArabic ? 'فحص الكل' : 'Mark Checked',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Checklist items
                  ..._auditItems.map((item) {
                    final code = item['code'] as String;
                    final title = isArabic ? item['title_ar'] as String : item['title_en'] as String;
                    final desc = isArabic ? item['desc_ar'] as String : item['desc_en'] as String;
                    final isChecked = item['status'] == 'checked';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isChecked
                              ? AppColors.success.withValues(alpha: 0.5)
                              : (isDark ? AppColors.borderDark : AppColors.borderLight),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: isDark ? 0.25 : 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  code,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  isChecked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                  color: isChecked ? AppColors.success : Colors.grey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    item['status'] = isChecked ? 'unchecked' : 'checked';
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            desc,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(color: AppColors.primary, width: 1.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  icon: const Icon(Icons.phone_rounded, size: 16),
                                  label: Text(
                                    isArabic ? 'فحص الكود' : 'Dial Query',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  onPressed: () => _dialCode(code),
                                ),
                              ),
                              const SizedBox(width: 10),
                              IconButton.outlined(
                                style: IconButton.styleFrom(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  side: BorderSide(
                                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                  ),
                                ),
                                icon: const Icon(Icons.copy_rounded, size: 18),
                                tooltip: l10n.copyCode,
                                onPressed: () async {
                                  await Clipboard.setData(ClipboardData(text: code));
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.codeCopied(code)),
                                        backgroundColor: AppColors.primary,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // Bottom Banner Ad
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }
}
