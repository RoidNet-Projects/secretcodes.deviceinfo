import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class SystemShortcutsPage extends StatelessWidget {
  const SystemShortcutsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isIos = Platform.isIOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'الإعدادات المخفية وأسرار النظام' : 'Hidden Settings & Power Hacks',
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
                  // Platform Awareness Header
                  Container(
                    padding: const EdgeInsets.all(18),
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
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.25),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isIos ? Icons.apple_rounded : Icons.android_rounded,
                                color: AppColors.primary,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isIos
                                        ? (isArabic ? 'أسرار وقوائم Apple iOS' : 'Apple iOS Power Secrets')
                                        : (isArabic ? 'أوامر وحيل تسريع Android' : 'Android Power Optimization'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    isIos
                                        ? (isArabic ? 'حيل وقوائم مخفية مخصصة لأجهزة الآيفون' : 'Optimized specifically for iPhone & iPad')
                                        : (isArabic ? 'أوامر تسريع الهاتف وتخصيص النظام' : 'Non-root developer tweaks and direct shortcuts'),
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
                        if (!isIos) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.info_outline_rounded, color: Colors.amber, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isArabic
                                        ? '💡 أين تستخدم هذه الأوامر؟\nهذه أوامر متقدمة تنفذها عبر الكمبيوتر بعد توصيل هاتفك بكابل USB في برنامج الأوامر (CMD/Terminal). تمنحك تحكماً كاملاً بتسريع الهاتف وحذف التطبيقات الإجبارية بدون روت وبأمان.'
                                        : '💡 How to use these commands?\nRun these commands on your PC via CMD/Terminal connected to your phone via USB with USB Debugging enabled. It allows safe debloating and UI speedup without root.',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (!isIos) ...[
                    // Android Specific Shortcuts & ADB Commands
                    Text(
                      isArabic ? 'أوامر تسريع الهاتف (عبر الكمبيوتر بدون روت)' : 'Top Non-Root PC Optimization Commands',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildAdbCard(
                      context,
                      titleAr: 'تسريع حركة النوافذ والتطبيقات 2x (0.5x Scale)',
                      titleEn: 'Double UI Speed (0.5x Window Animations)',
                      descAr: 'يجعل استجابة فتح التطبيقات والتنقل تبدو فائقة السرعة.',
                      descEn: 'Cuts animation durations in half for an ultra-fast responsive feel.',
                      command: 'adb shell settings put global window_animation_scale 0.5',
                      isDark: isDark,
                      isArabic: isArabic,
                    ),

                    _buildAdbCard(
                      context,
                      titleAr: 'حذف تطبيقات النظام الإجبارية (Bloatware Remover)',
                      titleEn: 'Uninstall Bloatware & Unwanted Apps',
                      descAr: 'إلغاء تثبيت أي تطبيق غير قابل للحذف في النظام وتوفير مساحة الرام.',
                      descEn: 'Removes pre-installed carrier and OEM bloatware apps without root.',
                      command: 'adb shell pm uninstall -k --user 0 com.package.name',
                      isDark: isDark,
                      isArabic: isArabic,
                    ),

                    _buildAdbCard(
                      context,
                      titleAr: 'إجبار الشاشة على أعلى تردد 120Hz دائماً',
                      titleEn: 'Force Highest 120Hz Refresh Rate',
                      descAr: 'منع النظام من خفض التردد إلى 60Hz للحفاظ على السلاسة القصوى.',
                      descEn: 'Prevents display downclocking below maximum 120Hz smoothness.',
                      command: 'adb shell settings put system min_refresh_rate 120',
                      isDark: isDark,
                      isArabic: isArabic,
                    ),

                    _buildAdbCard(
                      context,
                      titleAr: 'تصدير تقرير البطارية واستهلاك المعالج الكامل',
                      titleEn: 'Full Battery & CPU Telemetry Dump',
                      descAr: 'تحليل دقيق لأي تطبيق يستهلك الطاقة في الخلفية.',
                      descEn: 'Dumps deep hardware power telemetry to locate rogue background drains.',
                      command: 'adb shell dumpsys batterystats',
                      isDark: isDark,
                      isArabic: isArabic,
                    ),
                  ] else ...[
                    // iOS Specific Secrets & Power Tricks
                    Text(
                      isArabic ? 'أسرار وحيل إنتاجية لـ iOS' : 'iOS Power User Shortcuts & Hacks',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildIosCard(
                      context,
                      titleAr: 'تطبيق الاختبار الميداني للشبكة (Field Test)',
                      titleEn: 'Field Test RF App (*3001#12345#*)',
                      descAr: 'طلب *3001#12345#* في لوحة الاتصال يفتح تطبيق مهندسي أبل لمراقبة قوة إشارة 5G بالأرقام الدقيقة (RSRP).',
                      descEn: 'Dialing *3001#12345#* opens the hidden Apple engineering app with precise dBm signal metrics.',
                      icon: Icons.cell_tower_rounded,
                      isDark: isDark,
                    ),

                    _buildIosCard(
                      context,
                      titleAr: 'الحفاظ على سعة البطارية القصوى (80% Limit)',
                      titleEn: 'Battery Maximum Capacity Care (80% Limit)',
                      descAr: 'تفعيل حد الشحن 80% في الإعدادات > البطارية > صحة البطارية والشحن يضاعف عمر البطارية الافتراضي.',
                      descEn: 'Enable the 80% Charging Limit in Settings > Battery to significantly prolong battery lifespan.',
                      icon: Icons.battery_saver_rounded,
                      isDark: isDark,
                    ),

                    _buildIosCard(
                      context,
                      titleAr: 'تقرير خصوصية التطبيقات (App Privacy Report)',
                      titleEn: 'App Privacy Report Audit',
                      descAr: 'افتح الإعدادات > الخصوصية والأمن > تقرير خصوصية التطبيقات لمعرفة كل تطبيق وصل للموقع أو الميكروفون بالدقيقة.',
                      descEn: 'Go to Settings > Privacy & Security > App Privacy Report to inspect apps accessing sensors.',
                      icon: Icons.security_rounded,
                      isDark: isDark,
                    ),

                    _buildIosCard(
                      context,
                      titleAr: 'إلغاء تحميل التطبيقات غير المستخدمة (Offload Apps)',
                      titleEn: 'Offload Unused Apps Automatically',
                      descAr: 'في الإعدادات > App Store > تفريغ التطبيقات غير المستخدمة لتوفير مساحة دون فقدان بياناتك.',
                      descEn: 'Enable in Settings > App Store to automatically free up storage without losing app documents.',
                      icon: Icons.cleaning_services_rounded,
                      isDark: isDark,
                    ),

                    _buildIosCard(
                      context,
                      titleAr: 'الضغط على ظهر الهاتف (Back Tap Shortcuts)',
                      titleEn: 'Back Tap Gestures (Accessibility)',
                      descAr: 'في الإعدادات > تسهيلات الاستخدام > اللمس > الضغط من الخلف لتعيين النقر المزدوج لفتح الكاميرا أو لقطة الشاشة.',
                      descEn: 'Configure Settings > Accessibility > Touch > Back Tap to trigger screenshots or flashlights.',
                      icon: Icons.touch_app_rounded,
                      isDark: isDark,
                    ),
                  ],
                  const SizedBox(height: 20),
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

  Widget _buildAdbCard(
    BuildContext context, {
    required String titleAr,
    required String titleEn,
    required String descAr,
    required String descEn,
    required String command,
    required bool isDark,
    required bool isArabic,
  }) {
    final title = isArabic ? titleAr : titleEn;
    final desc = isArabic ? descAr : descEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    command,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.primary),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Copy ADB Command',
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: command));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Command copied to clipboard!'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIosCard(
    BuildContext context, {
    required String titleAr,
    required String titleEn,
    required String descAr,
    required String descEn,
    required IconData icon,
    required bool isDark,
  }) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = isArabic ? titleAr : titleEn;
    final desc = isArabic ? descAr : descEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
