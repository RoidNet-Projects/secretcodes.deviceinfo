import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/services/ad_service.dart';
import 'multi_touch_test_page.dart';
import 'screen_burn_fixer_page.dart';
import 'battery_calculator_page.dart';

class SensorAudioTestPage extends StatefulWidget {
  const SensorAudioTestPage({super.key});

  @override
  State<SensorAudioTestPage> createState() => _SensorAudioTestPageState();
}

class _SensorAudioTestPageState extends State<SensorAudioTestPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingTone;
  String? _activeVibeType;
  int _volumeUpCount = 0;
  int _volumeDownCount = 0;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Synthesize clean 16-bit PCM WAV audio in-memory without any external network dependency
  Uint8List _generateSineWaveWav({
    required double frequency,
    double durationSeconds = 3.5,
    int sampleRate = 44100,
    bool left = true,
    bool right = true,
  }) {
    final int numSamples = (durationSeconds * sampleRate).toInt();
    const int numChannels = 2; // stereo
    const int bytesPerSample = 2; // 16-bit
    const int blockAlign = numChannels * bytesPerSample;
    final int byteRate = sampleRate * blockAlign;
    final int dataSize = numSamples * blockAlign;
    final int fileSize = 36 + dataSize;

    final ByteData header = ByteData(44);
    // 'RIFF'
    header.setUint8(0, 0x52); header.setUint8(1, 0x49); header.setUint8(2, 0x46); header.setUint8(3, 0x46);
    header.setUint32(4, fileSize, Endian.little);
    // 'WAVE'
    header.setUint8(8, 0x57); header.setUint8(9, 0x41); header.setUint8(10, 0x56); header.setUint8(11, 0x45);
    // 'fmt '
    header.setUint8(12, 0x66); header.setUint8(13, 0x6D); header.setUint8(14, 0x74); header.setUint8(15, 0x20);
    header.setUint32(16, 16, Endian.little); // PCM subchunk size
    header.setUint16(20, 1, Endian.little); // Linear PCM
    header.setUint16(22, numChannels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, byteRate, Endian.little);
    header.setUint16(32, blockAlign, Endian.little);
    header.setUint16(34, 16, Endian.little); // 16-bit
    // 'data'
    header.setUint8(36, 0x64); header.setUint8(37, 0x61); header.setUint8(38, 0x74); header.setUint8(39, 0x61);
    header.setUint32(40, dataSize, Endian.little);

    final Uint8List wavBytes = Uint8List(44 + dataSize);
    wavBytes.setRange(0, 44, header.buffer.asUint8List());

    final ByteData dataView = ByteData.view(wavBytes.buffer, 44, dataSize);
    final double twoPiF = 2.0 * math.pi * frequency;

    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      // Smooth attack and release envelope to prevent audible clicks
      double envelope = 1.0;
      const double attack = 0.06;
      const double release = 0.08;
      if (t < attack) {
        envelope = t / attack;
      } else if (t > durationSeconds - release) {
        envelope = (durationSeconds - t) / release;
      }

      final int sample = (math.sin(twoPiF * t) * 32767.0 * 0.85 * envelope).toInt().clamp(-32768, 32767);
      final int offset = i * blockAlign;
      dataView.setInt16(offset, left ? sample : 0, Endian.little);
      dataView.setInt16(offset + 2, right ? sample : 0, Endian.little);
    }

    return wavBytes;
  }

  Future<void> _playTone({
    required String toneId,
    required double frequency,
    bool left = true,
    bool right = true,
    double duration = 3.5,
  }) async {
    if (_currentlyPlayingTone == toneId) {
      await _audioPlayer.stop();
      if (mounted) setState(() => _currentlyPlayingTone = null);
      return;
    }

    AdService.incrementActionAndShowInterstitial(context, threshold: 2);
    try {
      await _audioPlayer.stop();
      setState(() => _currentlyPlayingTone = toneId);

      final wavBytes = _generateSineWaveWav(
        frequency: frequency,
        durationSeconds: duration,
        left: left,
        right: right,
      );

      await _audioPlayer.play(BytesSource(wavBytes));
      _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted && _currentlyPlayingTone == toneId) {
          setState(() => _currentlyPlayingTone = null);
        }
      });
    } catch (e) {
      debugPrint('Audio synthesis playback error: $e');
      if (mounted) setState(() => _currentlyPlayingTone = null);
    }
  }

  void _testVibrationPattern(String type) async {
    AdService.incrementActionAndShowInterstitial(context, threshold: 2);
    final l10n = AppLocalizations.of(context)!;
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator != true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.vibratorNotSupported)),
        );
      }
      return;
    }

    setState(() => _activeVibeType = type);

    switch (type) {
      case 'click':
        Vibration.vibrate(duration: 40);
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) setState(() => _activeVibeType = null);
        });
        break;
      case 'heavy':
        Vibration.vibrate(duration: 800);
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted) setState(() => _activeVibeType = null);
        });
        break;
      case 'sos':
        // SOS: 3 short, 3 long, 3 short
        Vibration.vibrate(pattern: [0, 150, 100, 150, 100, 150, 250, 400, 150, 400, 150, 400, 250, 150, 100, 150, 100, 150]);
        Future.delayed(const Duration(milliseconds: 3200), () {
          if (mounted) setState(() => _activeVibeType = null);
        });
        break;
      default:
        Vibration.vibrate(duration: 400);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) setState(() => _activeVibeType = null);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.audioVolumeUp) {
            setState(() => _volumeUpCount++);
            return KeyEventResult.handled;
          } else if (event.logicalKey == LogicalKeyboardKey.audioVolumeDown) {
            setState(() => _volumeDownCount++);
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.hardwareTestTitle,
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
                    // ── Audio Section ──
                    _buildSectionHeader(
                      icon: Icons.volume_up_rounded,
                      color: AppColors.success,
                      title: isArabic ? 'مصفوفة فحص الصوت والسماعات الاستريو' : 'Audio & Stereo Speaker Matrix',
                      subtitle: isArabic ? 'نغمات استوديو نقية 100% بدون إنترنت' : 'Crystal-clear 100% offline studio tones',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildAudioRow(
                            toneId: '440hz',
                            title: isArabic ? 'النغمة القياسية (440Hz)' : 'Standard Pitch (440Hz)',
                            desc: isArabic ? 'فحص جودة ونقاء مخرجات الصوت' : 'Check speaker clarity and tone fidelity',
                            icon: Icons.graphic_eq_rounded,
                            color: AppColors.primary,
                            isPlaying: _currentlyPlayingTone == '440hz',
                            onTap: () => _playTone(toneId: '440hz', frequency: 440.0),
                            isDark: isDark,
                            isArabic: isArabic,
                          ),
                          const Divider(height: 20),
                          _buildAudioRow(
                            toneId: 'left',
                            title: isArabic ? 'السماعة اليسرى فقط (Left Ch)' : 'Left Speaker Only (Left Ch)',
                            desc: isArabic ? 'فحص فصل القنوات ومكبر الأذن الأيسر' : 'Isolate and test the left audio channel',
                            icon: Icons.hearing_rounded,
                            color: const Color(0xFF3B82F6),
                            isPlaying: _currentlyPlayingTone == 'left',
                            onTap: () => _playTone(toneId: 'left', frequency: 520.0, left: true, right: false),
                            isDark: isDark,
                            isArabic: isArabic,
                          ),
                          const Divider(height: 20),
                          _buildAudioRow(
                            toneId: 'right',
                            title: isArabic ? 'السماعة اليمنى فقط (Right Ch)' : 'Right Speaker Only (Right Ch)',
                            desc: isArabic ? 'فحص فصل القنوات ومكبر الصوت الأيمن' : 'Isolate and test the right audio channel',
                            icon: Icons.hearing_rounded,
                            color: const Color(0xFF8B5CF6),
                            isPlaying: _currentlyPlayingTone == 'right',
                            onTap: () => _playTone(toneId: 'right', frequency: 520.0, left: false, right: true),
                            isDark: isDark,
                            isArabic: isArabic,
                          ),
                          const Divider(height: 20),
                          _buildAudioRow(
                            toneId: 'subbass',
                            title: isArabic ? 'فحص الجهير العميق (80Hz Bass)' : 'Deep Sub-Bass (80Hz Subwoofer)',
                            desc: isArabic ? 'فحص مضخم الصوت والأصوات المنخفضة' : 'Test low frequency response & vibration',
                            icon: Icons.speaker_group_rounded,
                            color: const Color(0xFFEC4899),
                            isPlaying: _currentlyPlayingTone == 'subbass',
                            onTap: () => _playTone(toneId: 'subbass', frequency: 80.0),
                            isDark: isDark,
                            isArabic: isArabic,
                          ),
                          const Divider(height: 20),
                          _buildAudioRow(
                            toneId: 'treble',
                            title: isArabic ? 'الترددات الحادة (2500Hz Treble)' : 'High Treble Pitch (2500Hz)',
                            desc: isArabic ? 'فحص المخرجات الحادة وسماعة المكالمات' : 'Test high treble & earpiece response',
                            icon: Icons.multitrack_audio_rounded,
                            color: const Color(0xFFF59E0B),
                            isPlaying: _currentlyPlayingTone == 'treble',
                            onTap: () => _playTone(toneId: 'treble', frequency: 2500.0),
                            isDark: isDark,
                            isArabic: isArabic,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Vibration Section ──
                    _buildSectionHeader(
                      icon: Icons.vibration_rounded,
                      color: AppColors.primary,
                      title: isArabic ? 'محرك الاهتزاز واللمس (Taptic Engine)' : 'Vibration & Haptic Engine',
                      subtitle: isArabic ? 'فحص أنماط وقوة المحرك الداخلي' : 'Test haptic pulses & motor strength',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildVibeButton(
                              title: isArabic ? 'نقرة سريعة' : 'Taptic Click',
                              icon: Icons.touch_app_rounded,
                              color: AppColors.primary,
                              isActive: _activeVibeType == 'click',
                              onTap: () => _testVibrationPattern('click'),
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildVibeButton(
                              title: isArabic ? 'اهتزاز قوي' : 'Heavy Pulse',
                              icon: Icons.flash_on_rounded,
                              color: AppColors.warning,
                              isActive: _activeVibeType == 'heavy',
                              onTap: () => _testVibrationPattern('heavy'),
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildVibeButton(
                              title: isArabic ? 'نمط SOS' : 'SOS Rhythm',
                              icon: Icons.waves_rounded,
                              color: AppColors.error,
                              isActive: _activeVibeType == 'sos',
                              onTap: () => _testVibrationPattern('sos'),
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Hardware Buttons Section ──
                    _buildSectionHeader(
                      icon: Icons.smart_button_rounded,
                      color: const Color(0xFF06B6D4),
                      title: isArabic ? 'فحص أزرار الصوت الفعلية' : 'Physical Hardware Keys Detector',
                      subtitle: isArabic ? 'اضغط على أزرار الصوت بالهاتف للتحقق من استجابتها' : 'Press physical Volume buttons on device to verify',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _volumeUpCount > 0 ? AppColors.success : (isDark ? Colors.white12 : Colors.black12),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.volume_up_rounded,
                                    color: _volumeUpCount > 0 ? AppColors.success : Colors.grey,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isArabic ? 'زر رفع الصوت +' : 'Volume Up (+)',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$_volumeUpCount ${isArabic ? "ضغطات" : "presses"}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: _volumeUpCount > 0 ? AppColors.success : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _volumeDownCount > 0 ? AppColors.success : (isDark ? Colors.white12 : Colors.black12),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.volume_down_rounded,
                                    color: _volumeDownCount > 0 ? AppColors.success : Colors.grey,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isArabic ? 'زر خفض الصوت -' : 'Volume Down (-)',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$_volumeDownCount ${isArabic ? "ضغطات" : "presses"}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: _volumeDownCount > 0 ? AppColors.success : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Quick Diagnostic Tools Links ──
                    _buildSectionHeader(
                      icon: Icons.dashboard_customize_rounded,
                      color: const Color(0xFF8B5CF6),
                      title: isArabic ? 'أدوات الفحص المتخصصة الأخرى' : 'Dedicated Diagnostic Suites',
                      subtitle: isArabic ? 'فحص الشاشة واللمس وصحة العتاد المتقدمة' : 'Screen, multi-touch, and battery diagnostics',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),

                    _buildToolShortcut(
                      icon: Icons.touch_app_rounded,
                      color: const Color(0xFF3B82F6),
                      title: isArabic ? 'فحص نقاط اللمس المتعدد (Multi-Touch 10)' : 'Multi-Touch 10-Point Radar',
                      desc: isArabic ? 'فحص سرعة استجابة الشاشة واكتشاف النقاط العمياء' : 'Test screen response and detect dead touch zones',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MultiTouchTestPage())),
                      isDark: isDark,
                      isArabic: isArabic,
                    ),
                    const SizedBox(height: 10),
                    _buildToolShortcut(
                      icon: Icons.healing_rounded,
                      color: const Color(0xFFEC4899),
                      title: isArabic ? 'معالج تطبيع واحتراق الشاشة (AMOLED Fixer)' : 'AMOLED Screen Burn-in & Ghosting Cure',
                      desc: isArabic ? 'تنشيط البيكسلات الخاملة ومعالجة البقع' : 'Reactivate subpixels and clear shadow artifacts',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScreenBurnFixerPage())),
                      isDark: isDark,
                      isArabic: isArabic,
                    ),
                    const SizedBox(height: 10),
                    _buildToolShortcut(
                      icon: Icons.battery_charging_full_rounded,
                      color: const Color(0xFF10B981),
                      title: isArabic ? 'حاسبة صحة العتاد والبطارية (Battery Health)' : 'Battery Health & SOH Calculator',
                      desc: isArabic ? 'فحص نسبة تآكل البطارية ودورات الشحن الفعلية' : 'Calculate wear level, capacity loss, and cycles',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BatteryCalculatorPage())),
                      isDark: isDark,
                      isArabic: isArabic,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              // Bottom Banner Ad
              const BannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAudioRow({
    required String toneId,
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required bool isPlaying,
    required VoidCallback onTap,
    required bool isDark,
    required bool isArabic,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isPlaying ? AppColors.error : color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 16),
              const SizedBox(width: 4),
              Text(
                isPlaying
                    ? (isArabic ? 'إيقاف' : 'Stop')
                    : (isArabic ? 'تشغيل' : 'Play'),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVibeButton({
    required String title,
    required IconData icon,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive
              ? color.withValues(alpha: 0.25)
              : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? color : color.withValues(alpha: 0.4),
            width: isActive ? 2.0 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isActive ? color : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolShortcut({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
    required VoidCallback onTap,
    required bool isDark,
    required bool isArabic,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isArabic ? Icons.arrow_back_ios_new_rounded : Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
