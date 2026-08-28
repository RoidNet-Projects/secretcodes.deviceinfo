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
        'title': l10n.batteryCalculatorTitle,
        'desc': l10n.batteryCalculatorDesc,
        'icon': Icons.battery_charging_full_rounded,
        'color': AppColors.success,
        'route': AppRoutes.batteryCalculator,
      },
      {
        'title': l10n.screenTestTitle,
        'desc': l10n.screenTestDesc,
        'icon': Icons.palette_rounded,
        'color': AppColors.accent,
        'route': AppRoutes.screenTest,
      },
      {
        'title': l10n.hardwareTestTitle,
        'desc': l10n.hardwareTestDesc,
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
        title: Text(l10n.diagnostics),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: tools.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final tool = tools[index];
                final color = tool['color'] as Color;

                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push(tool['route'] as String),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(tool['icon'] as IconData, color: color, size: 30),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tool['title'] as String,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
                        const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                      ],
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
    );
  }
}
