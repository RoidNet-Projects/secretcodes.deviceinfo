import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../data/models/secret_code_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_utils.dart';
import '../../../../core/utils/share_utils.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/ad_service.dart';

class CodeCard extends StatefulWidget {
  final SecretCodeModel code;
  final VoidCallback? onFavoriteChanged;

  const CodeCard({
    super.key,
    required this.code,
    this.onFavoriteChanged,
  });

  @override
  State<CodeCard> createState() => _CodeCardState();
}

class _CodeCardState extends State<CodeCard> {
  bool _isFavorite = false;
  final GlobalKey _shareKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadFavStatus();
  }

  Future<void> _loadFavStatus() async {
    final isFav = await StorageService.instance.isFavorite(widget.code.id);
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    await StorageService.instance.toggleFavorite(widget.code.id);
    final nextStatus = !_isFavorite;
    if (mounted) {
      setState(() {
        _isFavorite = nextStatus;
      });
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(nextStatus ? l10n.favoriteAdded : l10n.favoriteRemoved),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    if (widget.onFavoriteChanged != null) {
      widget.onFavoriteChanged!();
    }
  }

  void _handleAction(bool isCall) {
    if (widget.code.risk > 0) {
      _showRiskWarningDialog(isCall);
    } else {
      AdService.incrementActionAndShowInterstitial(context, threshold: 2);
      if (isCall) {
        UrlUtils.dialCode(context, widget.code.code);
      } else {
        UrlUtils.copyToClipboard(context, widget.code.code);
      }
    }
  }

  void _showRiskWarningDialog(bool isCall) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.dangerWarningTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  widget.code.code,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.dangerWarningMessage,
              style: const TextStyle(fontSize: 13, height: 1.45),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              AdService.incrementActionAndShowInterstitial(context, threshold: 2);
              if (isCall) {
                UrlUtils.dialCode(context, widget.code.code);
              } else {
                UrlUtils.copyToClipboard(context, widget.code.code);
              }
            },
            child: Text(l10n.proceedAnyway),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isArabic = lang == 'ar';

    Color riskColor;
    String riskText;
    if (widget.code.risk == 0) {
      riskColor = AppColors.success;
      riskText = l10n.riskSafe;
    } else if (widget.code.risk == 1) {
      riskColor = AppColors.warning;
      riskText = l10n.riskMedium;
    } else {
      riskColor = AppColors.error;
      riskText = l10n.riskCritical;
    }

    String oemDisplayName;
    if (isArabic) {
      switch (widget.code.oem.toUpperCase()) {
        case 'UNIVERSAL':
          oemDisplayName = 'عام لكل الهواتف';
          break;
        case 'SAMSUNG':
          oemDisplayName = 'سامسونج';
          break;
        case 'XIAOMI':
          oemDisplayName = 'شاومي';
          break;
        case 'HUAWEI':
          oemDisplayName = 'هواوي';
          break;
        case 'APPLE':
          oemDisplayName = 'آبل iOS';
          break;
        case 'OPPO':
          oemDisplayName = 'أوبو';
          break;
        case 'VIVO':
          oemDisplayName = 'فيفو';
          break;
        case 'REALME':
          oemDisplayName = 'ريلمي';
          break;
        case 'BBK':
          oemDisplayName = 'ون بلس';
          break;
        case 'SONY':
          oemDisplayName = 'سوني';
          break;
        case 'ASUS':
          oemDisplayName = 'آسوس';
          break;
        case 'GOOGLE':
          oemDisplayName = 'جوجل بكسل';
          break;
        case 'MOTOROLA':
          oemDisplayName = 'موتورولا';
          break;
        case 'NOKIA':
          oemDisplayName = 'نوكيا';
          break;
        default:
          oemDisplayName = widget.code.oem;
      }
    } else {
      switch (widget.code.oem.toUpperCase()) {
        case 'UNIVERSAL':
          oemDisplayName = 'Universal';
          break;
        case 'SAMSUNG':
          oemDisplayName = 'Samsung';
          break;
        case 'XIAOMI':
          oemDisplayName = 'Xiaomi';
          break;
        case 'HUAWEI':
          oemDisplayName = 'Huawei';
          break;
        case 'APPLE':
          oemDisplayName = 'Apple iOS';
          break;
        case 'OPPO':
          oemDisplayName = 'Oppo';
          break;
        case 'VIVO':
          oemDisplayName = 'Vivo';
          break;
        case 'REALME':
          oemDisplayName = 'Realme';
          break;
        case 'BBK':
          oemDisplayName = 'OnePlus';
          break;
        case 'SONY':
          oemDisplayName = 'Sony';
          break;
        case 'ASUS':
          oemDisplayName = 'ASUS';
          break;
        case 'GOOGLE':
          oemDisplayName = 'Google Pixel';
          break;
        case 'MOTOROLA':
          oemDisplayName = 'Motorola';
          break;
        case 'NOKIA':
          oemDisplayName = 'Nokia';
          break;
        default:
          oemDisplayName = widget.code.oem;
      }
    }

    String protoDisplayName = widget.code.proto;
    if (isArabic) {
      if (widget.code.proto.toUpperCase() == 'CALCULATOR') {
        protoDisplayName = 'الآلة الحاسبة';
      } else if (widget.code.proto.toUpperCase() == 'BROADCAST') {
        protoDisplayName = 'بث النظام';
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      color: isDark ? AppColors.surfaceDark : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: widget.code.risk == 2
              ? AppColors.error.withValues(alpha: 0.4)
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: widget.code.risk == 2 ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: OEM Badge, Protocol, Risk Badge, and Bookmark Favorite
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Flexible Badges Row wrapped cleanly
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // OEM Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          oemDisplayName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ),
                      // Proto Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          protoDisplayName,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.grey[300] : Colors.grey[700],
                          ),
                        ),
                      ),
                      // Risk Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: riskColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: riskColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          riskText,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: riskColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // Favorite Button
                IconButton(
                  icon: Icon(
                    _isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: _isFavorite ? AppColors.warning : (isDark ? Colors.grey[400] : Colors.grey[600]),
                    size: 22,
                  ),
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(4),
                  onPressed: _toggleFavorite,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Code Display Container (Strictly LTR Selectable Monospace)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: SelectableText(
                        widget.code.code,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: widget.code.risk == 2
                              ? AppColors.error
                              : (isDark ? AppColors.success : const Color(0xFF047857)),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: _shareKey,
                    icon: const Icon(Icons.share_outlined, size: 18),
                    tooltip: isArabic ? 'مشاركة الكود' : 'Share Code',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      ShareUtils.shareCode(
                        context,
                        widget.code.localizedTitle(lang),
                        widget.code.code,
                        _shareKey,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Title
            Text(
              widget.code.localizedTitle(lang),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 4),

            // Description
            Text(
              widget.code.localizedDesc(lang),
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 14),

            // Action Buttons (Call / Dial & Copy)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      side: BorderSide(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                    ),
                    onPressed: () => _handleAction(false),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(
                      l10n.copyCode,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.code.risk == 2 ? AppColors.error : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _handleAction(true),
                    icon: Icon(
                      widget.code.code.startsWith('.') ? Icons.calculate_rounded : Icons.call_rounded,
                      size: 16,
                    ),
                    label: Text(
                      l10n.callCode,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
