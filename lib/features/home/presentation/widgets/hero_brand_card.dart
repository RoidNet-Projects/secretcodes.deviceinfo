import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/services/device_detection_service.dart';
import '../../../../core/config/app_routes.dart';

class HeroBrandCard extends StatelessWidget {
  final DetectedDeviceInfo info;

  const HeroBrandCard({
    super.key,
    required this.info,
  });

  String _getBrandSvg(String key) {
    switch (key.toUpperCase()) {
      case 'SAMSUNG':
        return 'assets/icons/brands/samsung.svg';
      case 'XIAOMI':
        return 'assets/icons/brands/xiaomi.svg';
      case 'HUAWEI':
        return 'assets/icons/brands/huawei.svg';
      case 'OPPO':
        return 'assets/icons/brands/oppo.svg';
      case 'VIVO':
        return 'assets/icons/brands/vivo.svg';
      case 'REALME':
        return 'assets/icons/brands/realme.svg';
      case 'BBK':
        return 'assets/icons/brands/bbk.svg';
      case 'APPLE':
        return 'assets/icons/brands/apple.svg';
      case 'SONY':
        return 'assets/icons/brands/sony.svg';
      case 'ASUS':
        return 'assets/icons/brands/asus.svg';
      case 'GOOGLE':
        return 'assets/icons/brands/google.svg';
      case 'MOTOROLA':
        return 'assets/icons/brands/motorola.svg';
      case 'NOKIA':
        return 'assets/icons/brands/nokia.svg';
      default:
        return 'assets/icons/brands/universal.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final svgPath = _getBrandSvg(info.matchedOemKey);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4338CA), Color(0xFF4F46E5), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F46E5).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_user_rounded, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      l10n.detectedDevice,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: SvgPicture.asset(
                  svgPath,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Device Brand & Model
          Text(
            info.model.toLowerCase().startsWith(info.brand.toLowerCase())
                ? info.model
                : '${info.brand} ${info.model}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),

          // OS and Platform
          Text(
            '${info.osVersion} • ${info.board} • ${info.sdkInt}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),

          // Action Buttons Row
          Row(
            children: [
              // 1. Explore Codes
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF4338CA),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    context.push('${AppRoutes.codes}?oem=${info.matchedOemKey}');
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.exploreBrandCodes(info.brand),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // 2. View Specs Button
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Colors.white38),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    context.push(AppRoutes.deviceInfo);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.phone_android_rounded, size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.deviceInfo,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

