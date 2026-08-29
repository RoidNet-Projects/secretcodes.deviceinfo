import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
        'svg': 'assets/icons/brands/universal.svg',
        'color': const Color(0xFF10B981),
      },
      {
        'key': 'SAMSUNG',
        'name': l10n.brandSamsung,
        'svg': 'assets/icons/brands/samsung.svg',
        'color': const Color(0xFF1428A0),
      },
      {
        'key': 'XIAOMI',
        'name': l10n.brandXiaomi,
        'svg': 'assets/icons/brands/xiaomi.svg',
        'color': const Color(0xFFFF6900),
      },
      {
        'key': 'HUAWEI',
        'name': l10n.brandHuawei,
        'svg': 'assets/icons/brands/huawei.svg',
        'color': const Color(0xFFCF0A2C),
      },
      {
        'key': 'OPPO',
        'name': 'Oppo',
        'svg': 'assets/icons/brands/oppo.svg',
        'color': const Color(0xFF047857),
      },
      {
        'key': 'VIVO',
        'name': 'Vivo',
        'svg': 'assets/icons/brands/vivo.svg',
        'color': const Color(0xFF0082CA),
      },
      {
        'key': 'REALME',
        'name': 'Realme',
        'svg': 'assets/icons/brands/realme.svg',
        'color': const Color(0xFFFFC000),
      },
      {
        'key': 'BBK',
        'name': l10n.brandBbk,
        'svg': 'assets/icons/brands/bbk.svg',
        'color': const Color(0xFF008577),
      },
      {
        'key': 'APPLE',
        'name': l10n.brandApple,
        'svg': 'assets/icons/brands/apple.svg',
        'color': const Color(0xFF555555),
      },
      {
        'key': 'SONY',
        'name': l10n.brandSony,
        'svg': 'assets/icons/brands/sony.svg',
        'color': const Color(0xFF000000),
      },
      {
        'key': 'ASUS',
        'name': l10n.brandAsus,
        'svg': 'assets/icons/brands/asus.svg',
        'color': const Color(0xFF00539B),
      },
      {
        'key': 'GOOGLE',
        'name': l10n.brandGoogle,
        'svg': 'assets/icons/brands/google.svg',
        'color': const Color(0xFF4285F4),
      },
      {
        'key': 'MOTOROLA',
        'name': l10n.brandMotorola,
        'svg': 'assets/icons/brands/motorola.svg',
        'color': const Color(0xFF001489),
      },
      {
        'key': 'NOKIA',
        'name': l10n.brandNokia,
        'svg': 'assets/icons/brands/nokia.svg',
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
        childAspectRatio: 2.05,
      ),
      itemCount: brands.length,
      itemBuilder: (context, index) {
        final b = brands[index];
        final svgPath = b['svg'] as String;

        return Material(
          color: Colors.transparent,
          child: InkWell(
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
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        svgPath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      b['name'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

