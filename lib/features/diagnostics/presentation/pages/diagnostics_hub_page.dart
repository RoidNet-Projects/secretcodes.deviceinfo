import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/widgets/native_ad_widget.dart';

class DiagnosticsHubPage extends StatelessWidget {
  const DiagnosticsHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final tools = [
      {
        'title': l10n.antiSpyAuditTitle,
        'desc': l10n.antiSpyAuditDesc,
        'icon': Icons.shield_rounded,
        'color': AppColors.primary,
        'route': AppRoutes.antiSpy,
        'badge': isArabic ? 'جديد' : 'NEW',
      },
      {
        'title': l10n.screenBurnFixerTitle,
        'desc': l10n.screenBurnFixerDesc,
        'icon': Icons.auto_fix_high_rounded,
        'color': AppColors.accent,
        'route': AppRoutes.screenFixer,
        'badge': 'OLED / LCD',
      },
      {
        'title': l10n.networkPingTitle,
        'desc': l10n.networkPingDesc,
        'icon': Icons.speed_rounded,
        'color': Colors.teal,
        'route': AppRoutes.networkPing,
        'badge': 'DNS / Ping',
      },
      {
        'title': l10n.systemShortcutsTitle,
        'desc': l10n.systemShortcutsDesc,
        'icon': Icons.tune_rounded,
        'color': const Color(0xFF8B5CF6),
        'route': AppRoutes.systemShortcuts,
        'badge': isArabic ? 'أسرار النظام' : 'POWER TWEAKS',
      },
      {
        'title': l10n.screenTestTitle,
        'desc': l10n.screenTestDesc,
        'icon': Icons.palette_rounded,
        'color': AppColors.accent,
        'route': AppRoutes.screenTest,
        'badge': null,
      },
      {
        'title': l10n.multiTouchDiagTitle,
        'desc': l10n.multiTouchDiagDesc,
        'icon': Icons.touch_app_rounded,
        'color': const Color(0xFF6366F1),
        'route': AppRoutes.multiTouchTest,
        'badge': null,
      },
      {
        'title': l10n.batteryCalculatorTitle,
        'desc': l10n.batteryCalculatorDesc,
        'icon': Icons.battery_charging_full_rounded,
        'color': AppColors.success,
        'route': AppRoutes.batteryCalculator,
        'badge': null,
      },
      {
        'title': l10n.hardwareTestTitle,
        'desc': l10n.hardwareTestDesc,
        'icon': Icons.speaker_phone_rounded,
        'color': AppColors.secondary,
        'route': AppRoutes.hardwareTest,
        'badge': null,
      },
      {
        'title': l10n.catDestructive,
        'desc': l10n.dangerZoneDesc,
        'icon': Icons.warning_amber_rounded,
        'color': AppColors.error,
        'route': AppRoutes.dangerZone,
        'badge': isArabic ? 'تحذير' : 'CRITICAL',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.diagnostics,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                itemCount: tools.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final tool = tools[index];
                  final color = tool['color'] as Color;
                  final badge = tool['badge'] as String?;

                    final toolCard = Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          AdService.incrementActionAndShowInterstitial(
                            context,
                            threshold: 2,
                            onClosed: () {
                              if (context.mounted) {
                                context.push(tool['route'] as String);
                              }
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.surfaceDark : Colors.white,
                            borderRadius: BorderRadius.circular(18),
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
                                child: Icon(tool['icon'] as IconData, color: color, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            tool['title'] as String,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: isDark ? Colors.white : Colors.black87,
                                            ),
                                          ),
                                        ),
                                        if (badge != null) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: color.withValues(alpha: isDark ? 0.25 : 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: color.withValues(alpha: 0.4)),
                                            ),
                                            child: Text(
                                              badge,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: color,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      tool['desc'] as String,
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
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );

                    if (index == 3) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          toolCard,
                          const SizedBox(height: 12),
                          const NativeAdWidget.medium(),
                        ],
                      );
                    }
                    return toolCard;
                },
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
