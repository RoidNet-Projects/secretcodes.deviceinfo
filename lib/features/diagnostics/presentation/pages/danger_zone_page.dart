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
          // Warning Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF450A0A), const Color(0xFF1E1B4B)]
                    : [const Color(0xFFFEE2E2), const Color(0xFFFEF2F2)],
              ),
              border: const Border(
                bottom: BorderSide(color: Color(0xFFDC2626), width: 2),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_rounded, color: AppColors.error, size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dangerWarningTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'These commands trigger low-level storage wiping or firmware overwrites without user confirmation prompts. Never dial these codes unless you fully intend to wipe the device.',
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
