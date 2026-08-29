import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/services/ad_service.dart';
import '../../../codes/data/models/secret_code_model.dart';
import '../../../codes/data/repositories/codes_repository.dart';
import '../../../codes/presentation/widgets/code_card.dart';

class DangerZonePage extends StatefulWidget {
  const DangerZonePage({super.key});

  @override
  State<DangerZonePage> createState() => _DangerZonePageState();
}

class _DangerZonePageState extends State<DangerZonePage> {
  List<SecretCodeModel> _dangerCodes = [];
  bool _isLoading = true;
  bool _isUnlocked = false;

  @override
  void initState() {
    super.initState();
    _checkAccessAndLoad();
  }

  Future<void> _checkAccessAndLoad() async {
    final isPremium = await AdService.isPremiumUser();
    if (isPremium) {
      _isUnlocked = true;
    }
    final codes = await CodesRepository.instance.filterCodes(riskFilter: '2');
    if (mounted) {
      setState(() {
        _dangerCodes = codes;
        _isLoading = false;
      });
    }
  }

  void _requestUnlockWithReward() {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.card_giftcard_rounded, color: AppColors.primary, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isArabic ? 'فتح الأكواد الخطرة والحساسة' : 'Unlock Danger Zone Codes',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          isArabic
              ? 'هل ترغب في مشاهدة إعلان فيديو قصير لفتح واستعراض الأكواد الحساسة والخطرة بالكامل مجاناً لهذه الجلسة؟'
              : 'Would you like to watch a short video ad to unlock and view all critical Danger Zone codes for free in this session?',
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _showRewardedAd();
            },
            icon: const Icon(Icons.play_circle_fill_rounded, size: 18),
            label: Text(
              isArabic ? 'مشاهدة الفيديو الآن' : 'Watch Video Now',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showRewardedAd() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    AdService.showRewarded(
      onReward: () {
        if (mounted) {
          setState(() {
            _isUnlocked = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic
                    ? 'تم فتح الأكواد الخطرة بنجاح! يرجى استخدامها بحذر.'
                    : 'Danger Zone codes unlocked successfully! Use with caution.',
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      onFailed: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic
                    ? 'تعذر تحميل إعلان المكافأة حالياً، يرجى المحاولة لاحقاً.'
                    : 'Reward video not available at the moment. Please try again.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.catDestructive),
        backgroundColor: isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2),
        foregroundColor: isDark ? Colors.white : const Color(0xFF991B1B),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            // Warning Alert Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A0A0A) : const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: isDark ? 0.4 : 0.3),
                  width: 1.2,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.dangerWarningTitle,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.error,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.dangerWarningMessage,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: isDark ? Colors.grey[300] : Colors.grey[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content: Lock Screen or Codes List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : !_isUnlocked
                      ? _buildLockedGate(isDark, isArabic)
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          itemCount: _dangerCodes.length,
                          itemBuilder: (context, index) {
                            return CodeCard(code: _dangerCodes[index]);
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

  Widget _buildLockedGate(bool isDark, bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: AppColors.primary,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isArabic ? 'قسم الأكواد الخطرة مقفل' : 'Danger Zone Locked',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isArabic
                    ? 'لحماية جهازك من تنفيذ أوامر مسح البيانات أو التنسيق بالخطأ، شاهد فيديو قصير لفتح الأكواد لهذا اليوم مجاناً.'
                    : 'To protect your device from accidental data erasure or factory resets, watch a short video to unlock all codes for free today.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 2,
                  ),
                  onPressed: _requestUnlockWithReward,
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 20),
                  label: Text(
                    isArabic ? 'شاهد فيديو لفتح الأكواد مجاناً 🎁' : 'Watch Video to Unlock Free 🎁',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
