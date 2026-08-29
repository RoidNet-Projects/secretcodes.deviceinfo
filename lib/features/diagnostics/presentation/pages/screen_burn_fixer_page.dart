import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/services/ad_service.dart';

class ScreenBurnFixerPage extends StatefulWidget {
  const ScreenBurnFixerPage({super.key});

  @override
  State<ScreenBurnFixerPage> createState() => _ScreenBurnFixerPageState();
}

class _ScreenBurnFixerPageState extends State<ScreenBurnFixerPage> {
  bool _isRunning = false;
  int _selectedMinutes = 5;
  int _remainingSeconds = 0;
  Timer? _countdownTimer;
  Timer? _colorCycleTimer;

  int _colorIndex = 0;
  final List<Color> _flashColors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.white,
    Colors.black,
    Colors.yellow,
    Colors.cyan,
    Colors.purple,
  ];

  @override
  void dispose() {
    _stopFixer();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _startFixer() {
    setState(() {
      _isRunning = true;
      _remainingSeconds = _selectedMinutes * 60;
    });

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Fast subpixel color cycle (every 180ms)
    _colorCycleTimer = Timer.periodic(const Duration(milliseconds: 180), (_) {
      if (mounted) {
        setState(() {
          _colorIndex = (_colorIndex + 1) % _flashColors.length;
        });
      }
    });

    // Countdown timer
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        _stopFixer();
      } else {
        if (mounted) {
          setState(() {
            _remainingSeconds--;
          });
        }
      }
    });
  }

  void _stopFixer() {
    _countdownTimer?.cancel();
    _colorCycleTimer?.cancel();
    _countdownTimer = null;
    _colorCycleTimer = null;

    if (mounted) {
      setState(() {
        _isRunning = false;
      });
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  void _handleStartSession() async {
    // 1m and 5m sessions are standard free sessions
    if (_selectedMinutes <= 5) {
      _startFixer();
      return;
    }

    // Check if premium
    final isPremium = await AdService.isPremiumUser();
    if (isPremium) {
      _startFixer();
      return;
    }

    _showDeepRepairRewardPrompt();
  }

  void _showDeepRepairRewardPrompt() {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.auto_fix_high_rounded, color: AppColors.accent, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isArabic ? 'فتح جلسة المعالجة العميقة' : 'Unlock Deep Repair Session',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          isArabic
              ? 'جلسة المعالجة الممتدة ($_selectedMinutes دقيقة) تقوم بتنشيط ملايين البيكسلات لمعالجة التطبيع بدقة. هل ترغب في مشاهدة فيديو قصير لبدء الجلسة مجاناً؟'
              : 'The extended session ($_selectedMinutes min) exercises millions of subpixels to cure ghosting. Would you like to watch a short video to start this session for free?',
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _launchRewardedForDeepSession();
            },
            icon: const Icon(Icons.play_circle_fill_rounded, size: 18),
            label: Text(
              isArabic ? 'مشاهدة وبدء الجلسة' : 'Watch & Start Session',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _launchRewardedForDeepSession() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    AdService.showRewarded(
      onReward: () {
        if (mounted) {
          _startFixer();
        }
      },
      onFailed: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic
                    ? 'تعذر تحميل إعلان المكافأة حالياً، جاري بدء الجلسة مباشرة.'
                    : 'Reward video unavailable, starting session directly.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
          _startFixer();
        }
      },
    );
  }

  String _formatTime(int totalSecs) {
    final mins = totalSecs ~/ 60;
    final secs = totalSecs % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    if (_isRunning) {
      // Fullscreen Immersive Flashing Canvas
      return GestureDetector(
        onTap: _stopFixer,
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                color: _flashColors[_colorIndex],
              ),
              // Floating exit helper
              Positioned(
                bottom: 40,
                left: 20,
                right: 20,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      '${_formatTime(_remainingSeconds)} • ${l10n.tapAnywhereToStop}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.screenBurnFixerTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                children: [
                  // Information banner
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                            : [const Color(0xFF0F172A), const Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.3),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.auto_fix_high_rounded,
                                color: AppColors.accent,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isArabic ? 'تنشيط البيكسلات وإزالة التطبيع' : 'OLED & LCD Subpixel Exerciser',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.screenBurnFixerDesc,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Duration selection
                  Text(
                    l10n.selectSessionDuration,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [1, 5, 15, 30].map((mins) {
                      final isSelected = _selectedMinutes == mins;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              setState(() {
                                _selectedMinutes = mins;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : (isDark ? AppColors.surfaceDark : Colors.white),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                                  width: 1.2,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '$mins',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? Colors.white
                                          : (isDark ? Colors.white : Colors.black87),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.minuteShort,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isSelected
                                          ? Colors.white.withValues(alpha: 0.9)
                                          : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),

                  // Important Instructions Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              l10n.recommendedUsage,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildBullet(
                          l10n.screenFixTip1,
                          isDark,
                        ),
                        const SizedBox(height: 6),
                        _buildBullet(
                          l10n.screenFixTip2,
                          isDark,
                        ),
                        const SizedBox(height: 6),
                        _buildBullet(
                          l10n.screenFixTip3,
                          isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Start button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                    ),
                    icon: Icon(
                      _selectedMinutes > 5 ? Icons.card_giftcard_rounded : Icons.play_arrow_rounded,
                      size: 24,
                    ),
                    label: Text(
                      _selectedMinutes > 5
                          ? (isArabic
                              ? 'بدء المعالجة العميقة ($_selectedMinutes دقيقة) 🎁'
                              : 'Start Deep Repair Session ($_selectedMinutes min) 🎁')
                          : l10n.startPixelRefreshSession,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _handleStartSession,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // Bottom Banner Ad
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildBullet(String text, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('• ', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ),
      ],
    );
  }
}
