import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class DiagnosticsHubPage extends StatelessWidget {
  const DiagnosticsHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final tools = [
      {
        'title': l10n.screenTestTitle,
        'desc': 'Solid RGB colors, dead pixel checker, crosshatch alignment, and dynamic gradients.',
        'icon': Icons.palette_rounded,
        'color': AppColors.accent,
        'route': AppRoutes.screenTest,
      },
      {
        'title': 'Multi-Touch Diagnostic',
        'desc': 'Test multi-finger touch responsiveness, pointer accuracy, and max simultaneous touch count.',
        'icon': Icons.touch_app_rounded,
        'color': const Color(0xFF6366F1),
        'route': AppRoutes.multiTouchTest,
      },
      {
        'title': l10n.batteryCalculatorTitle,
        'desc': l10n.batteryCalculatorDesc,
        'icon': Icons.battery_charging_full_rounded,
        'color': AppColors.success,
        'route': AppRoutes.batteryCalculator,
      },
      {
        'title': l10n.hardwareTestTitle,
        'desc': 'Test vibration pulse patterns, haptic feedback, and audio speaker frequencies.',
        'icon': Icons.tune_rounded,
        'color': AppColors.secondary,
        'route': AppRoutes.hardwareTest,
      },
      {
        'title': l10n.catDestructive,
        'desc': 'Review high-risk factory format, modem dump and reset codes safely.',
        'icon': Icons.warning_amber_rounded,
        'color': AppColors.error,
        'route': AppRoutes.dangerZone,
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

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => context.push(tool['route'] as String),
                      child: Container(
                        padding: const EdgeInsets.all(18),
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
                                  Text(
                                    tool['title'] as String,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tool['desc'] as String,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.4,
                                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 22),
                          ],
                        ),
                      ),
                    ),
                  );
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
