import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_utils.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class SystemShortcutsPage extends StatefulWidget {
  const SystemShortcutsPage({super.key});

  @override
  State<SystemShortcutsPage> createState() => _SystemShortcutsPageState();
}

class _SystemShortcutsPageState extends State<SystemShortcutsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _androidShortcuts = [
    {
      'titleAr': 'خيارات المطورين (Developer Options)',
      'titleEn': 'Developer Options',
      'descAr': 'الوصول لإعدادات تصحيح أخطاء USB، سرعة الرسوم المتحركة، وسجلات الأداء.',
      'descEn': 'Access USB debugging, window animation scaling, and runtime performance logs.',
      'intent': 'android.settings.APPLICATION_DEVELOPMENT_SETTINGS',
      'tag': 'Settings',
      'icon': Icons.developer_mode_rounded,
      'color': const Color(0xFF6366F1),
    },
    {
      'titleAr': 'إعدادات توفير البطارية المتقدمة',
      'titleEn': 'Battery Saver & Optimization',
      'descAr': 'إدارة قيود التطبيقات في الخلفية وتحسين استهلاك الطاقة.',
      'descEn': 'Manage app background activity restrictions and aggressive power saving.',
      'intent': 'android.settings.BATTERY_SAVER_SETTINGS',
      'tag': 'Power',
      'icon': Icons.battery_charging_full_rounded,
      'color': const Color(0xFF10B981),
    },
    {
      'titleAr': 'إحصائيات استخدام التطبيقات والوقت',
      'titleEn': 'App Usage & Time Stats',
      'descAr': 'عرض الوقت الفعلي المستغرق في كل تطبيق وسجلات الإشعارات.',
      'descEn': 'View exact app screentime metrics, launch frequency, and notifications.',
      'intent': 'android.settings.USAGE_ACCESS_SETTINGS',
      'tag': 'System',
      'icon': Icons.data_usage_rounded,
      'color': const Color(0xFF3B82F6),
    },
    {
      'titleAr': 'إعدادات الإشعارات وسجل التنبيهات المفقودة',
      'titleEn': 'Notification History Log',
      'descAr': 'استرجاع الرسائل والإشعارات المحذوفة من التطبيقات.',
      'descEn': 'Recover dismissed and deleted app notification alerts history.',
      'intent': 'android.settings.NOTIFICATION_HISTORY',
      'tag': 'System',
      'icon': Icons.notifications_active_rounded,
      'color': const Color(0xFFF59E0B),
    },
    {
      'titleAr': 'إدارة شهادات الأمان و VPN',
      'titleEn': 'Security Credentials & VPN',
      'descAr': 'فحص شهادات التشفير المثبتة وإعدادات الشبكات الخاصة.',
      'descEn': 'Inspect user/system CA credentials and configure enterprise VPN tunnels.',
      'intent': 'android.settings.SECURITY_SETTINGS',
      'tag': 'Security',
      'icon': Icons.security_rounded,
      'color': const Color(0xFFEF4444),
    },
    {
      'titleAr': 'الوصول المتقدم لملفات النظام والتخزين',
      'titleEn': 'Internal Storage Management',
      'descAr': 'فحص الذاكرة المؤقتة، الملفات الكبيرة، وذاكرة التخزين المهملة.',
      'descEn': 'Deep dive into partition usage, app cache, and system storage dumps.',
      'intent': 'android.settings.INTERNAL_STORAGE_SETTINGS',
      'tag': 'Storage',
      'icon': Icons.storage_rounded,
      'color': const Color(0xFF8B5CF6),
    },
  ];

  final List<Map<String, dynamic>> _adbTricks = [
    {
      'titleAr': 'تسريع الهاتف عبر تقليل وقت الحركات (0.5x)',
      'titleEn': 'Speed up Phone (0.5x Window Animations)',
      'descAr': 'أمر يجعل هاتفك فائق السرعة عبر تقليص مدة الانتقالات بين التطبيقات.',
      'descEn': 'Halves the window and transition animation duration for extreme responsiveness.',
      'command': 'adb shell settings put global window_animation_scale 0.5 && adb shell settings put global transition_animation_scale 0.5 && adb shell settings put global animator_duration_scale 0.5',
      'icon': Icons.speed_rounded,
    },
    {
      'titleAr': 'منح صلاحية فحص استهلاك البطارية بدون روت',
      'titleEn': 'Grant Enhanced Battery Stats Permission',
      'descAr': 'يتيح لتطبيقات قياس البطارية استخراج السجلات الدقيقة لاستهلاك المعالج.',
      'descEn': 'Allows diagnostic apps to dump granular CPU and subsystem power drain metrics.',
      'command': 'adb shell pm grant com.roidnet.secretcodes.deviceinfo android.permission.BATTERY_STATS',
      'icon': Icons.battery_alert_rounded,
    },
    {
      'titleAr': 'تجاوز حظر تسجيل الشاشة في التطبيقات المحمية',
      'titleEn': 'Capture Screen in Protected Apps',
      'descAr': 'أخذ لقطة شاشة مباشرة عبر ADB متجاوزاً قيود FLAG_SECURE.',
      'descEn': 'Direct raw frame screenshot bypass using hardware framebuffer pipe.',
      'command': 'adb exec-out screencap -p > screen.png',
      'icon': Icons.screenshot_rounded,
    },
    {
      'titleAr': 'إلغاء تثبيت تطبيقات النظام المثبتة مسبقاً (Bloatware)',
      'titleEn': 'Debloat & Uninstall System Apps (No Root)',
      'descAr': 'حذف البرامج غير المرغوبة التابعة للشركة المصنعة لحساب المستخدم الحالي.',
      'descEn': 'Remove OEM bloatware packages safely for user 0 without bricking OTA.',
      'command': 'adb shell pm uninstall -k --user 0 <package_name>',
      'icon': Icons.delete_sweep_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _copyCommand(String cmd) {
    final l10n = AppLocalizations.of(context)!;
    UrlUtils.copyToClipboard(context, cmd);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.commandCopied),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAdbGuideDialog(BuildContext context, bool isArabic, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.terminal_rounded, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic ? 'دليل استخدام أوامر ADB للمبتدئين' : 'ADB Commands Beginner Guide',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic
                      ? 'أوامر ADB تتيح لك تخصيص هاتفك ومسح تطبيقات النظام والتحكم بميزات سرية بدون روت (Root). يمكنك تطبيقها بإحدى 3 طرق سهلة:'
                      : 'ADB commands allow you to customize your device, remove bloatware, and unlock hidden features without Root. Use any of the 3 easy methods:',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 16),

                // Method 1: PC
                _buildGuideStep(
                  icon: Icons.computer_rounded,
                  color: const Color(0xFF3B82F6),
                  title: isArabic ? '1. من الكمبيوتر (الرسمية والأشمل)' : '1. Via Computer (Standard & Most Reliable)',
                  desc: isArabic
                      ? '• فعّل "خيارات المطورين" من إعدادات الهاتف، ثم فعّل "تصحيح أخطاء USB" (USB Debugging).\n• صل الهاتف بالكمبيوتر بكابل USB.\n• افتح موجه الأوامر (CMD أو Terminal) على جهازك والصق الأمر واضغط Enter.'
                      : '• Enable Developer Options > Turn on "USB Debugging".\n• Connect phone to PC via USB.\n• Open CMD / Terminal, paste the copied command, and press Enter.',
                  isDark: isDark,
                ),
                const SizedBox(height: 12),

                // Method 2: On Phone (LADB / Shizuku)
                _buildGuideStep(
                  icon: Icons.phone_android_rounded,
                  color: const Color(0xFF10B981),
                  title: isArabic ? '2. مباشرة من هاتفك بدون كمبيوتر (LADB / Shizuku)' : '2. On Phone Without PC (LADB / Shizuku)',
                  desc: isArabic
                      ? '• من خيارات المطورين، فعّل "التصحيح اللاسلكي" (Wireless Debugging).\n• حمّل تطبيق LADB أو Shizuku من المتجر.\n• اقرن التطبيق برمز الـ Wi-Fi، وانسخ أي أمر والصقه داخل التطبيق مباشرة لتطبيقه فوراً دون الحاجة لحاسوب!'
                      : '• Enable "Wireless Debugging" in Developer Options.\n• Install LADB or Shizuku app.\n• Pair with Wi-Fi code, and run commands directly inside the app on your phone!',
                  isDark: isDark,
                ),
                const SizedBox(height: 12),

                // Method 3: WebADB Browser
                _buildGuideStep(
                  icon: Icons.language_rounded,
                  color: const Color(0xFF8B5CF6),
                  title: isArabic ? '3. عبر المتصفح بدون تثبيت برامج (WebADB)' : '3. Via Web Browser (WebADB.com)',
                  desc: isArabic
                      ? '• افتح موقع app.webadb.com على متصفح Chrome في حاسوبك.\n• صل هاتفك واضغط "Connect" في الموقع لتشغيل الأوامر بضغطة زر دون الحاجة لتحميل أدوات ADB.'
                      : '• Open app.webadb.com in Chrome on your PC.\n• Connect your device and run shell commands in one click without downloading SDK tools.',
                  isDark: isDark,
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    isArabic ? 'فهمت ذلك، العودة للأوامر' : 'Got it, Back to Commands',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildGuideStep({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            ),
          ),
        ],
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
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.systemShortcutsTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: isDark ? Colors.grey[400] : Colors.grey[600],
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: [
            Tab(
              icon: const Icon(Icons.settings_suggest_rounded, size: 20),
              text: isArabic ? 'قوائم النظام المخفية' : 'System Menus',
            ),
            Tab(
              icon: const Icon(Icons.terminal_rounded, size: 20),
              text: isArabic ? 'أوامر وحيل ADB' : 'ADB Power Commands',
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Hidden System Settings Shortcuts
                  ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    itemCount: _androidShortcuts.length,
                    itemBuilder: (context, index) {
                      final item = _androidShortcuts[index];
                      final title = isArabic ? item['titleAr'] as String : item['titleEn'] as String;
                      final desc = isArabic ? item['descAr'] as String : item['descEn'] as String;
                      final color = item['color'] as Color;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isDark ? AppColors.borderDark : AppColors.borderLight,
                            width: 1.2,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => UrlUtils.launchSystemSetting(context, item['intent'] as String),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: color.withValues(alpha: 0.25),
                                      width: 1,
                                    ),
                                  ),
                                  child: Icon(item['icon'] as IconData, color: color, size: 24),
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
                                          height: 1.45,
                                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Tab 2: ADB Power Commands
                  ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    children: [
                      // Beginner Tutorial Banner
                      InkWell(
                        onTap: () => _showAdbGuideDialog(context, isArabic, isDark),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? [const Color(0xFF1E1B4B), const Color(0xFF312E81)]
                                  : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isArabic
                                          ? '💡 كيف وأين أستخدم هذه الأوامر؟'
                                      : '💡 How & Where to run these commands?',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      isArabic
                                          ? 'اضغط هنا لقراءة دليل المبتدئين خطوة بخطوة (بالكمبيوتر أو من الهاتف مباشرة بدون روت).'
                                          : 'Tap here for step-by-step guide (via PC, browser, or directly on phone).',
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.35,
                                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.primary),
                            ],
                          ),
                        ),
                      ),

                      // ADB Commands List
                      ..._adbTricks.map((item) {
                        final title = isArabic ? item['titleAr'] as String : item['titleEn'] as String;
                        final desc = isArabic ? item['descAr'] as String : item['descEn'] as String;
                        final cmd = item['command'] as String;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 14),
                          color: isDark ? AppColors.surfaceDark : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isDark ? AppColors.borderDark : AppColors.borderLight,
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
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(item['icon'] as IconData, color: AppColors.primary, size: 20),
                                    ),
                                    const SizedBox(width: 12),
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
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF030712) : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark ? const Color(0xFF1F2937) : const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: SelectableText(
                                          cmd,
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 12,
                                            color: isDark ? const Color(0xFF34D399) : const Color(0xFF047857),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.copy_rounded, size: 18),
                                        tooltip: l10n.copyAdbCommand,
                                        onPressed: () => _copyCommand(cmd),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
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
