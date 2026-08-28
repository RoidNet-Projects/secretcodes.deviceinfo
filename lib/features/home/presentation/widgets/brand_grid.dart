import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/config/app_routes.dart';

class BrandGrid extends StatelessWidget {
  const BrandGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final brands = [
      {
        'key': 'UNIVERSAL',
        'name': l10n.brandUniversal,
        'icon': Icons.android_rounded,
        'color': const Color(0xFF10B981),
      },
      {
        'key': 'SAMSUNG',
        'name': l10n.brandSamsung,
        'icon': Icons.phone_android_rounded,
        'color': const Color(0xFF1428A0),
      },
      {
        'key': 'XIAOMI',
        'name': l10n.brandXiaomi,
        'icon': Icons.bolt_rounded,
        'color': const Color(0xFFFF6900),
      },
      {
        'key': 'HUAWEI',
        'name': l10n.brandHuawei,
        'icon': Icons.flare_rounded,
        'color': const Color(0xFFCF0A2C),
      },
      {
        'key': 'BBK',
        'name': l10n.brandBbk,
        'icon': Icons.devices_other_rounded,
        'color': const Color(0xFF008577),
      },
      {
        'key': 'APPLE',
        'name': l10n.brandApple,
        'icon': Icons.apple_rounded,
        'color': isDark ? Colors.white : Colors.black87,
      },
      {
        'key': 'SONY',
        'name': l10n.brandSony,
        'icon': Icons.camera_alt_rounded,
        'color': const Color(0xFF3B82F6),
      },
      {
        'key': 'ASUS',
        'name': l10n.brandAsus,
        'icon': Icons.calculate_rounded,
        'color': const Color(0xFF8B5CF6),
      },
      {
        'key': 'GOOGLE',
        'name': l10n.brandGoogle,
        'icon': Icons.cloud_done_rounded,
        'color': const Color(0xFF4285F4),
      },
      {
        'key': 'MOTOROLA',
        'name': l10n.brandMotorola,
        'icon': Icons.phonelink_ring_rounded,
        'color': const Color(0xFF001489),
      },
      {
        'key': 'NOKIA',
        'name': l10n.brandNokia,
        'icon': Icons.mobile_friendly_rounded,
        'color': const Color(0xFF124191),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.1,
      ),
      itemCount: brands.length,
      itemBuilder: (context, index) {
        final b = brands[index];
        final color = b['color'] as Color;

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            context.push('${AppRoutes.codes}?oem=${b['key']}');
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(b['icon'] as IconData, color: color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    b['name'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
