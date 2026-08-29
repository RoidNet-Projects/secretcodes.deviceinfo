import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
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

  @override
  void initState() {
    super.initState();
    _loadDangerCodes();
  }

  Future<void> _loadDangerCodes() async {
    final codes = await CodesRepository.instance.filterCodes(riskFilter: '2');
    if (mounted) {
      setState(() {
        _dangerCodes = codes;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.catDestructive),
        backgroundColor: isDark ? const Color(0xFF450A0A) : const Color(0xFFFEE2E2),
        foregroundColor: isDark ? Colors.white : const Color(0xFF991B1B),
      ),
      body: Column(
        children: [
          // Compact Warning Alert Card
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

          // Danger Codes List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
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
    );
  }
}
