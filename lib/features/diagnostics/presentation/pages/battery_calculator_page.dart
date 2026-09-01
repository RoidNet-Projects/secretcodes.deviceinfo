import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/device_detection_service.dart';
import '../../../../core/utils/url_utils.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class BatteryCalculatorPage extends StatefulWidget {
  const BatteryCalculatorPage({super.key});

  @override
  State<BatteryCalculatorPage> createState() => _BatteryCalculatorPageState();
}

class _BatteryCalculatorPageState extends State<BatteryCalculatorPage> {
  final TextEditingController _currentCapacityController = TextEditingController();
  final TextEditingController _designCapacityController = TextEditingController();
  final TextEditingController _cycleCountController = TextEditingController();

  LiveHealthStats? _liveStats;
  double? _soh;
  bool _isCalculatedFromCycles = false;

  @override
  void initState() {
    super.initState();
    _loadLiveSpecs();
  }

  Future<void> _loadLiveSpecs() async {
    final stats = await DeviceDetectionService.instance.getLiveHealthStats();
    if (mounted) {
      setState(() {
        _liveStats = stats;
      });
    }
  }

  void _recalculate() {
    final current = double.tryParse(_currentCapacityController.text.trim());
    final design = double.tryParse(_designCapacityController.text.trim());
    final cycles = int.tryParse(_cycleCountController.text.trim());

    if (current != null && design != null && design > 0 && current > 0) {
      final val = ((current / design) * 100).clamp(10.0, 100.0);
      setState(() {
        _soh = val;
        _isCalculatedFromCycles = false;
      });
    } else if (cycles != null && cycles > 0) {
      // Standard Li-ion degradation model: ~0.035% capacity loss per cycle
      final estimated = (100.0 - (cycles * 0.035)).clamp(50.0, 100.0);
      setState(() {
        _soh = estimated;
        _isCalculatedFromCycles = true;
      });
    } else {
      setState(() {
        _soh = null;
        _isCalculatedFromCycles = false;
      });
    }
  }

  @override
  void dispose() {
    _currentCapacityController.dispose();
    _designCapacityController.dispose();
    _cycleCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final sohVal = _soh ?? (_liveStats?.batteryLevel.toDouble() ?? 100.0);
    final hasCustomInput = _soh != null;

    Color badgeColor;
    String badgeText;
    if (sohVal >= 80) {
      badgeColor = AppColors.success;
      badgeText = l10n.sohExcellent;
    } else if (sohVal >= 70) {
      badgeColor = AppColors.warning;
      badgeText = l10n.sohGood;
    } else {
      badgeColor = AppColors.error;
      badgeText = l10n.sohDegraded;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.batteryCalculatorTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── 1. Result Gauge Card ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFF1E1B4B), const Color(0xFF0F172A)]
                              : [const Color(0xFFF0FDF4), const Color(0xFFDCFCE7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? const Color(0xFF312E81) : const Color(0xFF86EFAC),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            hasCustomInput
                                ? (_isCalculatedFromCycles
                                    ? (isArabic ? 'تقدير الصحة حسب دورات الشحن' : 'Estimated Health from Cycles')
                                    : l10n.calculatedSoH)
                                : (isArabic ? 'مستوى الشحن الحي للجهاز' : 'Live Device Battery Level'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF14532D),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 136,
                                height: 136,
                                child: CircularProgressIndicator(
                                  value: (sohVal / 100).clamp(0.0, 1.0),
                                  strokeWidth: 11,
                                  backgroundColor: isDark ? Colors.white10 : Colors.black12,
                                  color: badgeColor,
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${sohVal.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      color: badgeColor,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    hasCustomInput
                                        ? l10n.percentLost((100 - sohVal).toStringAsFixed(1))
                                        : (isArabic ? 'حالة الشحن المباشرة' : 'Live Charge'),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: isDark ? 0.25 : 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // ── 2. Input Telemetry Section ──
                    Text(
                      l10n.inputTelemetryValues,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isArabic
                          ? 'أدخل السعة الحالية والتصميمية أو عدد دورات الشحن لحساب صحة الخلية الدقيقة:'
                          : 'Enter actual and design capacities or charge cycles to calculate battery health:',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Current Capacity Input
                    _buildInputField(
                      controller: _currentCapacityController,
                      label: l10n.currentCapacity,
                      hint: isArabic ? 'مثال: 4200 (MF_05)' : 'e.g. 4200 (MF_05)',
                      unit: 'mAh',
                      icon: Icons.battery_5_bar_rounded,
                      isDark: isDark,
                      onChanged: (_) => _recalculate(),
                    ),
                    const SizedBox(height: 14),

                    // Design Capacity Input
                    _buildInputField(
                      controller: _designCapacityController,
                      label: l10n.designCapacity,
                      hint: isArabic ? 'مثال: 5000 (MF_06)' : 'e.g. 5000 (MF_06)',
                      unit: 'mAh',
                      icon: Icons.battery_full_rounded,
                      isDark: isDark,
                      onChanged: (_) => _recalculate(),
                    ),
                    const SizedBox(height: 14),

                    // Cycle Count Input
                    _buildInputField(
                      controller: _cycleCountController,
                      label: l10n.cycleCount,
                      hint: isArabic ? 'مثال: 180 (MF_02)' : 'e.g. 180 (MF_02)',
                      unit: isArabic ? 'دورة' : 'Cycles',
                      icon: Icons.sync_rounded,
                      isDark: isDark,
                      onChanged: (_) => _recalculate(),
                    ),
                    const SizedBox(height: 22),

                    // ── 3. Step-by-Step OEM Guide Card ──
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isArabic ? 'كيفية معرفة بيانات بطارية هاتفك:' : 'How to Read Your Battery Data:',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Tip A: Xiaomi / Redmi / Poco
                          _buildBrandTip(
                            brand: isArabic ? 'شاومي / ريدمي / بوكو' : 'Xiaomi / Redmi / POCO',
                            code: '*#*#6485#*#*',
                            desc: isArabic
                                ? 'اطلب الكود ثم ابحث عن السطور: MF_05 (السعة الحالية)، MF_06 (السعة المصنعية)، MF_02 (عدد دورات الشحن).'
                                : 'Dial code and look for: MF_05 (current mAh), MF_06 (design mAh), MF_02 (charge cycles).',
                            isDark: isDark,
                            context: context,
                          ),
                          const Divider(height: 24),

                          // Tip B: Samsung
                          _buildBrandTip(
                            brand: isArabic ? 'سامسونج جلاكسي' : 'Samsung Galaxy',
                            code: '*#0228#',
                            desc: isArabic
                                ? 'اطلب الكود لعرض شاشة BatteryStatus وقراءة الفولتية ونسبة الشحن المباشرة.'
                                : 'Dial code to open BatteryStatus diagnostic page and read live voltage and level.',
                            isDark: isDark,
                            context: context,
                          ),
                          const Divider(height: 24),

                          // Tip C: Apple & Other Phones
                          Text(
                            isArabic ? 'أجهزة آبل وآيفون (Apple iOS):' : 'Apple iPhone (iOS):',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isArabic
                                ? 'الإعدادات > البطارية > صحة البطارية والشحن لقراءة النسبة المئوية وعدد الدورات مباشرة.'
                                : 'Go to Settings > Battery > Battery Health & Charging to view Maximum Capacity and Cycle Count.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.45,
                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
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

  Widget _buildBrandTip({
    required String brand,
    required String code,
    required String desc,
    required bool isDark,
    required BuildContext context,
  }) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                brand,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  code,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          desc,
          style: TextStyle(
            fontSize: 12,
            height: 1.45,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            side: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
          ),
          onPressed: () => UrlUtils.dialCode(context, code),
          icon: const Icon(Icons.phone_forwarded_rounded, size: 14),
          label: Text(
            l10n.callCode,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String unit,
    required IconData icon,
    required bool isDark,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            ),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          onChanged: onChanged,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.normal,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
            prefixIcon: Icon(icon, color: AppColors.primary, size: 22),
            suffixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Text(
                unit,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
            filled: true,
            fillColor: isDark ? AppColors.surfaceDark : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
            ),
          ),
        ),
      ],
    );
  }
}
