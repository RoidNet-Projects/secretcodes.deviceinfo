import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class BatteryCalculatorPage extends StatefulWidget {
  const BatteryCalculatorPage({super.key});

  @override
  State<BatteryCalculatorPage> createState() => _BatteryCalculatorPageState();
}

class _BatteryCalculatorPageState extends State<BatteryCalculatorPage> {
  final TextEditingController _mf05Controller = TextEditingController(text: '4200');
  final TextEditingController _mf06Controller = TextEditingController(text: '5000');
  final TextEditingController _mf02Controller = TextEditingController(text: '380');

  double _soh = 84.0;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  void _recalculate() {
    final current = double.tryParse(_mf05Controller.text.trim()) ?? 0;
    final design = double.tryParse(_mf06Controller.text.trim()) ?? 1;

    if (design > 0) {
      final val = ((current / design) * 100).clamp(0.0, 100.0);
      setState(() {
        _soh = val;
      });
    }
  }

  @override
  void dispose() {
    _mf05Controller.dispose();
    _mf06Controller.dispose();
    _mf02Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color badgeColor;
    String badgeText;
    if (_soh >= 80) {
      badgeColor = AppColors.success;
      badgeText = l10n.sohExcellent;
    } else if (_soh >= 70) {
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
                    // Educational Banner
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? const Color(0xFF3B82F6).withValues(alpha: 0.3) : const Color(0xFF93C5FD),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.batteryCalculatorTitle,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : const Color(0xFF1E3A8A),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.batteryCalculatorDesc,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.45,
                                    color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Calculated Result Card (Gauge Visualizer)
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
                            l10n.calculatedSoH,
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
                                  value: _soh / 100,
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
                                    '${_soh.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      color: badgeColor,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.percentLost((100 - _soh).toStringAsFixed(1)),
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

                    // Input Parameters Section Header
                    Text(
                      l10n.inputTelemetryValues,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Current Capacity Input
                    _buildInputField(
                      controller: _mf05Controller,
                      label: l10n.currentCapacity,
                      hint: '4200',
                      unit: 'mAh',
                      icon: Icons.battery_5_bar_rounded,
                      isDark: isDark,
                      onChanged: (_) => _recalculate(),
                    ),
                    const SizedBox(height: 14),

                    // Design Capacity Input
                    _buildInputField(
                      controller: _mf06Controller,
                      label: l10n.designCapacity,
                      hint: '5000',
                      unit: 'mAh',
                      icon: Icons.battery_full_rounded,
                      isDark: isDark,
                      onChanged: (_) => _recalculate(),
                    ),
                    const SizedBox(height: 14),

                    // Cycle Count Input
                    _buildInputField(
                      controller: _mf02Controller,
                      label: l10n.cycleCount,
                      hint: '380',
                      unit: isArabic ? 'دورة' : 'Cycles',
                      icon: Icons.sync_rounded,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 16),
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
