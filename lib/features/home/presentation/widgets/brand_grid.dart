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

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final brands = [
      {
        'key': 'UNIVERSAL',
        'name': isArabic ? 'عام (كل الأجهزة)' : l10n.brandUniversal,
        'sub': isArabic ? 'أكواد أندرويد العامة' : 'Universal Android',
        'svg': 'assets/icons/brands/universal.svg',
        'color': const Color(0xFF10B981),
      },
      {
        'key': 'SAMSUNG',
        'name': isArabic ? 'سامسونج' : 'Samsung',
        'sub': isArabic ? 'Galaxy & Note' : 'Galaxy Series',
        'svg': 'assets/icons/brands/samsung.svg',
        'color': const Color(0xFF1428A0),
      },
      {
        'key': 'XIAOMI',
        'name': isArabic ? 'شاومي / ريدمي' : 'Xiaomi / Redmi',
        'sub': isArabic ? 'MIUI & HyperOS' : 'HyperOS & POCO',
        'svg': 'assets/icons/brands/xiaomi.svg',
        'color': const Color(0xFFFF6900),
      },
      {
        'key': 'HUAWEI',
        'name': isArabic ? 'هواوي / هونر' : 'Huawei / Honor',
        'sub': isArabic ? 'EMUI & HarmonyOS' : 'HarmonyOS & EMUI',
        'svg': 'assets/icons/brands/huawei.svg',
        'color': const Color(0xFFCF0A2C),
      },
      {
        'key': 'OPPO',
        'name': isArabic ? 'أوبو' : 'Oppo',
        'sub': isArabic ? 'ColorOS & Reno' : 'ColorOS Series',
        'svg': 'assets/icons/brands/oppo.svg',
        'color': const Color(0xFF047857),
      },
      {
        'key': 'VIVO',
        'name': isArabic ? 'فيفو' : 'Vivo',
        'sub': isArabic ? 'Funtouch & OriginOS' : 'Funtouch OS',
        'svg': 'assets/icons/brands/vivo.svg',
        'color': const Color(0xFF0082CA),
      },
      {
        'key': 'REALME',
        'name': isArabic ? 'ريلمي' : 'Realme',
        'sub': isArabic ? 'Realme UI & GT' : 'Realme UI Series',
        'svg': 'assets/icons/brands/realme.svg',
        'color': const Color(0xFFFFC000),
      },
      {
        'key': 'BBK',
        'name': isArabic ? 'ون بلس / BBK' : 'OnePlus / BBK',
        'sub': isArabic ? 'OxygenOS' : 'OxygenOS Series',
        'svg': 'assets/icons/brands/bbk.svg',
        'color': const Color(0xFF008577),
      },
      {
        'key': 'APPLE',
        'name': isArabic ? 'آبل آيفون' : 'Apple iPhone',
        'sub': isArabic ? 'iOS & Field Test' : 'iOS Field Test',
        'svg': 'assets/icons/brands/apple.svg',
        'color': const Color(0xFF555555),
      },
      {
        'key': 'SONY',
        'name': isArabic ? 'سوني إكسبيريا' : 'Sony Xperia',
        'sub': isArabic ? 'Service Menu' : 'Service Menu',
        'svg': 'assets/icons/brands/sony.svg',
        'color': const Color(0xFF000000),
      },
      {
        'key': 'ASUS',
        'name': isArabic ? 'آسوس' : 'ASUS ROG / Zenfone',
        'sub': isArabic ? 'عبر الآلة الحاسبة' : 'SMMI Calculator',
        'svg': 'assets/icons/brands/asus.svg',
        'color': const Color(0xFF00539B),
      },
      {
        'key': 'GOOGLE',
        'name': isArabic ? 'جوجل بكسل' : 'Google Pixel',
        'sub': isArabic ? 'Stock Android' : 'Stock Android',
        'svg': 'assets/icons/brands/google.svg',
        'color': const Color(0xFF4285F4),
      },
      {
        'key': 'MOTOROLA',
        'name': isArabic ? 'موتورولا' : 'Motorola',
        'sub': isArabic ? 'Moto & Edge' : 'Moto & Edge',
        'svg': 'assets/icons/brands/motorola.svg',
        'color': const Color(0xFF001489),
      },
      {
        'key': 'NOKIA',
        'name': isArabic ? 'نوكيا' : 'Nokia',
        'sub': isArabic ? 'HMD Global' : 'HMD Global',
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
        childAspectRatio: 1.5,
      ),
      itemCount: brands.length,
      itemBuilder: (context, index) {
        final b = brands[index];
        final svgPath = b['svg'] as String;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              context.push('${AppRoutes.codes}?oem=${b['key']}');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(18),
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
                    width: 48,
                    height: 48,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          b['name'] as String,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          b['sub'] as String,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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

