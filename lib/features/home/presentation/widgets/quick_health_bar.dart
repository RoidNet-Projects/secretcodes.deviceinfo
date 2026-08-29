import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import 'package:battery_plus/battery_plus.dart';
import '../../../../core/services/device_detection_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/config/app_routes.dart';

class QuickHealthBar extends StatelessWidget {
  final LiveHealthStats stats;

  const QuickHealthBar({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => context.push(AppRoutes.deviceInfo),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Battery Status
            Expanded(
              child: _buildStatItem(
                icon: stats.batteryState == BatteryState.charging
                    ? Icons.battery_charging_full_rounded
                    : Icons.battery_5_bar_rounded,
                color: AppColors.success,
                value: '${stats.batteryLevel}%',
                label: l10n.battery,
                isDark: isDark,
              ),
            ),
            _buildDivider(isDark),

            // CPU Cores
            Expanded(
              child: _buildStatItem(
                icon: Icons.memory_rounded,
                color: AppColors.primaryLight,
                value: l10n.coresCount(stats.processorCores),
                label: l10n.cpuCores,
                isDark: isDark,
              ),
            ),
            _buildDivider(isDark),

            // Network
            Expanded(
              child: _buildStatItem(
                icon: Icons.wifi_rounded,
                color: AppColors.secondary,
                value: stats.networkType.split(' ').first,
                label: l10n.network,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
    required bool isDark,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      height: 32,
      width: 1,
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
    );
  }
}
