import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ProtocolGuideCard extends StatefulWidget {
  const ProtocolGuideCard({super.key});

  @override
  State<ProtocolGuideCard> createState() => _ProtocolGuideCardState();
}

class _ProtocolGuideCardState extends State<ProtocolGuideCard> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final guides = [
      {
        'title': isArabic ? 'أكواد تفتح فوراً' : 'Instant Codes',
        'badge': isArabic ? 'بدون زر اتصال' : 'Automatic',
        'badgeColor': const Color(0xFF10B981),
        'icon': Icons.bolt_rounded,
        'headline': isArabic
            ? 'تفتح القائمة تلقائياً بمجرد إكمال كتابة الكود'
            : 'Opens automatically right after typing the code',
        'desc': isArabic
            ? 'اكتب الرمز في تطبيق الهاتف (لوحة الاتصال). بمجرد كتابة آخر رمز، ستفتح لك قائمة الاختبار أو الإعدادات فوراً دون الحاجة للضغط على زر الاتصال الأخضر.'
            : 'Type the code in your phone dialer. The diagnostic or info menu will open immediately without pressing the call button.',
        'example': isArabic ? '*#06# (عرض الرقم التسلسلي IMEI)' : '*#06# (Display Device IMEI)',
      },
      {
        'title': isArabic ? 'أكواد خدمات الشبكة' : 'Carrier Codes',
        'badge': isArabic ? 'اضغط زر الاتصال 📞' : 'Press Call 📞',
        'badgeColor': const Color(0xFF3B82F6),
        'icon': Icons.phone_forwarded_rounded,
        'headline': isArabic
            ? 'تتطلب الضغط على زر الاتصال لتنفيذ الطلب'
            : 'Requires pressing the Call button to send request',
        'desc': isArabic
            ? 'هذه الأكواد ترسل طلباً لشركة الاتصالات الخاصة بشريحتك، مثل فحص تحويل المكالمات، إلغاء انتظار المكالمات، أو معرفة الرصيد والخدمات.'
            : 'These codes send a quick request to your mobile carrier, such as checking call forwarding status or managing SIM services.',
        'example': isArabic ? '*#21# (كشف أرقام تحويل المكالمات)' : '*#21# (Check Call Forwarding)',
      },
      {
        'title': isArabic ? 'أكواد الآلة الحاسبة' : 'Calculator Mode',
        'badge': isArabic ? 'تطبيق الحاسبة' : 'In Calculator',
        'badgeColor': const Color(0xFFF59E0B),
        'icon': Icons.calculate_rounded,
        'headline': isArabic
            ? 'تكتب داخل تطبيق الآلة الحاسبة وليس لوحة الاتصال'
            : 'Typed directly inside the Calculator app',
        'desc': isArabic
            ? 'في بعض هواتف ASUS و Xiaomi، يتم الدخول لاختبارات المصنع بفتح تطبيق الحاسبة الافتراضي وكتابة معادلة خاصة.'
            : 'On select ASUS & Xiaomi models, on supported models, a built-in test screen opens from the Calculator app by typing the test string.',
        'example': isArabic ? '.12345+= (فحص عتاد هواتف ASUS)' : '.12345+= (ASUS Hardware Diagnostic)',
      },
      {
        'title': isArabic ? 'إرشادات الأمان' : 'Safety Advice',
        'badge': isArabic ? 'مهم جداً' : 'Crucial',
        'badgeColor': AppColors.error,
        'icon': Icons.shield_rounded,
        'headline': isArabic
            ? 'كيف تميز الأكواد الآمنة من الخطيرة؟'
            : 'How to distinguish safe codes from factory reset codes',
        'desc': isArabic
            ? 'جميع الأكواد الزرقاء والخضراء في التطبيق آمنة تماماً للمعاينة والمعلومات. تجنب فقط الأكواد المصنفة باللون الأحمر لأنها تقوم بمسح أو إعادة ضبط المصنع.'
            : 'Blue and green codes only display information on supported devices. Red codes can erase data, so use them only if you explicitly want a factory reset.',
        'example': isArabic ? 'الأكواد الزرقاء والخضراء = عرض معلومات فقط' : 'Blue & Green Codes = Information Only',
      },
    ];

    final current = guides[_selectedTabIndex];
    final badgeColor = current['badgeColor'] as Color;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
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
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                isArabic ? 'دليل مبسط: كيف تستخدم الأكواد؟' : 'Simple Guide: How to Use Codes',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Horizontal Category Tabs with Directional Padding
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(guides.length, (index) {
                final isSelected = _selectedTabIndex == index;
                final item = guides[index];
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      item['title'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[800]),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    onSelected: (val) {
                      if (val) setState(() => _selectedTabIndex = index);
                    },
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),

          // Content Explanation Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(current['icon'] as IconData, size: 18, color: badgeColor),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            current['headline'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              current['badge'] as String,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  current['desc'] as String,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? Colors.white12 : Colors.black12,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded, size: 16, color: Colors.amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          current['example'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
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
