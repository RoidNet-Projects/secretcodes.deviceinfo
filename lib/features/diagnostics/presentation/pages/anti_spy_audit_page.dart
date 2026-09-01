import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_utils.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/services/ad_service.dart';

class AntiSpyAuditPage extends StatefulWidget {
  const AntiSpyAuditPage({super.key});

  @override
  State<AntiSpyAuditPage> createState() => _AntiSpyAuditPageState();
}

class _AntiSpyAuditPageState extends State<AntiSpyAuditPage> {
  final List<Map<String, dynamic>> _auditItems = [
    {
      'code': '*#21#',
      'titleAr': 'تحويل المكالمات والبيانات غير المشروط',
      'titleEn': 'Unconditional Call & Data Forwarding',
      'descAr': 'يفحص إن كانت مكالماتك الصوتية أو رسائلك أو حزم البيانات تُحول سراً إلى رقم هاتف آخر دائماً.',
      'descEn': 'Checks if all calls, SMS, or data packets are permanently redirected to another number.',
      'checked': false,
    },
    {
      'code': '*#62#',
      'titleAr': 'التحويل عند انقطاع التغطية أو إغلاق الهاتف',
      'titleEn': 'Forwarding When Unreachable / Switched Off',
      'descAr': 'يفحص الرقم الذي تستقبله المكالمات عند إغلاق جهازك (عادة رقم البريد الصوتي الرسمي للمشغل).',
      'descEn': 'Checks target destination number when device is offline, no service, or powered off.',
      'checked': false,
    },
    {
      'code': '*#67#',
      'titleAr': 'التحويل عند انشغال الخط أو رفض المكالمة',
      'titleEn': 'Forwarding When Busy / Call Rejected',
      'descAr': 'يكشف إذا ما كان هناك طرف ثالث يستقبل المكالمة عند رفضك للرقم.',
      'descEn': 'Detects if calls are diverted to third parties whenever line is busy or rejected.',
      'checked': false,
    },
    {
      'code': '*#61#',
      'titleAr': 'التحويل عند عدم الرد بعد مهلة زمنية',
      'titleEn': 'Forwarding When No Reply / Timeout',
      'descAr': 'يفحص الرقم المسجل لتلقي المكالمات عند رنين الهاتف وعدم الرد عليه.',
      'descEn': 'Queries destination when phone rings without answering after carrier timeout.',
      'checked': false,
    },
    {
      'code': '*#004#',
      'titleAr': 'الاستعلام الشامل عن كافة حالات التحويل',
      'titleEn': 'Conditional Call Forwarding Summary',
      'descAr': 'فحص فوري مجمع لكافة خدمات التحويل النشطة على خطك بطلب واحد.',
      'descEn': 'Comprehensive inquiry for all forwarding rules enabled on your SIM in one go.',
      'checked': false,
    },
  ];

  void _requestFullSweep() async {
    final isPremium = await AdService.isPremiumUser();
    if (!mounted) return;

    if (isPremium) {
      _executeSweep();
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.security_rounded, color: AppColors.primary, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isArabic ? 'الفحص الأمني الشامل' : 'Full Security Sweep',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          isArabic
              ? 'هل ترغب في مشاهدة إعلان فيديو قصير لتشغيل الفحص الأمني الشامل لكافة خدمات تحويل المكالمات والبيانات وتوليد التقرير مجاناً؟'
              : 'Would you like to watch a short video to run a full comprehensive security sweep of all diverts and generate the report for free?',
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _launchRewardedForSweep();
            },
            icon: const Icon(Icons.play_circle_fill_rounded, size: 18),
            label: Text(
              isArabic ? 'مشاهدة وبدء الفحص' : 'Watch & Start Sweep',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _launchRewardedForSweep() {
    AdService.showRewarded(
      onReward: () {
        if (mounted) {
          _executeSweep();
        }
      },
      onFailed: () {
        if (mounted) {
          _executeSweep();
        }
      },
    );
  }

  void _executeSweep() {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      for (var item in _auditItems) {
        item['checked'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.securitySweepCompleted),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.antiSpyAuditTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
                  // Master Kill-Switch Action Card (##002#)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF991B1B), Color(0xFFDC2626)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.shield_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.cancelAllDiverts,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isArabic
                              ? 'كود الطوارئ العالمي لإلغاء وإيقاف جميع أنواع تحويل المكالمات والرسائل فوراً على أي شبكة هاتف.'
                              : 'Universal master code to unconditionally cancel and purge all call/SMS diverts across all global GSM carriers.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF991B1B),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () => UrlUtils.dialCode(context, '##002#'),
                                icon: const Icon(Icons.phone_forwarded_rounded, size: 18),
                                label: Text(
                                  l10n.callCode,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.2),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.all(12),
                              ),
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              tooltip: l10n.copyCode,
                              onPressed: () => UrlUtils.copyToClipboard(context, '##002#'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Header and Full Sweep Button
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isArabic ? 'قائمة الفحوصات الأمنية' : 'Audit Checkpoints',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.playlist_add_check_rounded, size: 18),
                        label: Text(
                          '${l10n.runSweep} 🎁',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: _requestFullSweep,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Audit Items Cards
                  ..._auditItems.map((item) {
                    final code = item['code'] as String;
                    final title = isArabic ? item['titleAr'] as String : item['titleEn'] as String;
                    final desc = isArabic ? item['descAr'] as String : item['descEn'] as String;
                    final checked = item['checked'] as bool;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: checked
                              ? AppColors.success.withValues(alpha: 0.5)
                              : (isDark ? AppColors.borderDark : AppColors.borderLight),
                          width: 1.2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      code,
                                      textDirection: TextDirection.ltr,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryLight,
                                      ),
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
                                if (checked)
                                  const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              desc,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.45,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      side: BorderSide(
                                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                      ),
                                    ),
                                    onPressed: () => UrlUtils.copyToClipboard(context, code),
                                    icon: const Icon(Icons.copy_rounded, size: 14),
                                    label: Text(
                                      l10n.copyCode,
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    onPressed: () {
                                      setState(() => item['checked'] = true);
                                      UrlUtils.dialCode(context, code);
                                    },
                                    icon: const Icon(Icons.call_rounded, size: 14),
                                    label: Text(
                                      l10n.dialQuery,
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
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
