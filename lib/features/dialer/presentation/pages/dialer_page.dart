import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import 'package:vibration/vibration.dart';
import '../../../codes/data/models/secret_code_model.dart';
import '../../../codes/data/repositories/codes_repository.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_utils.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/services/ad_service.dart';

class DialerPage extends StatefulWidget {
  const DialerPage({super.key});

  @override
  State<DialerPage> createState() => _DialerPageState();
}

class _DialerPageState extends State<DialerPage> {
  String _inputCode = '*#0*#';
  SecretCodeModel? _matchedCode;

  @override
  void initState() {
    super.initState();
    _checkMatch();
  }

  void _onKeyPress(String key) {
    _triggerHaptic();
    setState(() {
      _inputCode += key;
    });
    _checkMatch();
  }

  void _onBackspace() {
    _triggerHaptic();
    if (_inputCode.isNotEmpty) {
      setState(() {
        _inputCode = _inputCode.substring(0, _inputCode.length - 1);
      });
      _checkMatch();
    }
  }

  void _onClear() {
    _triggerHaptic();
    setState(() {
      _inputCode = '';
      _matchedCode = null;
    });
  }

  Future<void> _checkMatch() async {
    final match = await CodesRepository.instance.findCodeByString(_inputCode);
    if (mounted) {
      setState(() {
        _matchedCode = match;
      });
    }
  }

  void _triggerHaptic() {
    Vibration.hasVibrator().then((hasVib) {
      if (hasVib == true) {
        Vibration.vibrate(duration: 20);
      }
    }).catchError((_) {});
  }

  void _executeCode() {
    _triggerHaptic();
    if (_inputCode.isEmpty) return;
    UrlUtils.dialCode(context, _inputCode);
    AdService.incrementActionAndShowInterstitial(context, threshold: 2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dialer),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    // Dialer Screen / Display Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF030712) : const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Dialed text - Strictly LTR
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: SelectableText(
                              _inputCode.isEmpty ? '—' : _inputCode,
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: _matchedCode != null
                                    ? AppColors.success
                                    : const Color(0xFF34D399),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Match recognition subtitle
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _matchedCode != null
                                  ? AppColors.primary.withValues(alpha: 0.2)
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _matchedCode != null
                                  ? '✓ ${_matchedCode!.localizedTitle(lang)}'
                                  : (_inputCode.isEmpty ? l10n.dialer : '...'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _matchedCode != null
                                    ? AppColors.primaryLight
                                    : Colors.grey[400],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Keypad Grid - Strictly LTR Key Arrangement
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Column(
                          children: [
                            _buildKeyRow(['1', '2', '3']),
                            const SizedBox(height: 12),
                            _buildKeyRow(['4', '5', '6']),
                            const SizedBox(height: 12),
                            _buildKeyRow(['7', '8', '9']),
                            const SizedBox(height: 12),
                            _buildKeyRow(['*', '0', '#']),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Control actions: Clear, Call, Backspace
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Clear Button
                          IconButton(
                            iconSize: 28,
                            style: IconButton.styleFrom(
                              backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey[200],
                              padding: const EdgeInsets.all(16),
                            ),
                            icon: const Icon(Icons.refresh_rounded),
                            tooltip: l10n.clear,
                            onPressed: _onClear,
                          ),

                          // Call Action Button
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 4,
                            ),
                            onPressed: _executeCode,
                            icon: const Icon(Icons.call_rounded, size: 24),
                            label: Text(
                              l10n.callCode,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),

                          // Backspace Button
                          IconButton(
                            iconSize: 28,
                            style: IconButton.styleFrom(
                              backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey[200],
                              padding: const EdgeInsets.all(16),
                            ),
                            icon: const Icon(Icons.backspace_outlined),
                            tooltip: l10n.delete,
                            onPressed: _onBackspace,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Banner Ad
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: keys.map((k) => _buildKeyButton(k)).toList(),
    );
  }

  Widget _buildKeyButton(String key) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSpecial = key == '*' || key == '#';

    return SizedBox(
      width: 76,
      height: 76,
      child: Material(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        shape: const CircleBorder(),
        elevation: isDark ? 0 : 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _onKeyPress(key),
          child: Center(
            child: Text(
              key,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: isSpecial
                    ? AppColors.primaryLight
                    : (isDark ? Colors.white : AppColors.textPrimaryLight),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
