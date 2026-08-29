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
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.batteryCalculatorTitle,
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Educational Banner
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline_rounded, color: AppColors.primaryLight, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.batteryCalculatorDesc,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: isDark ? Colors.grey[300] : Colors.grey[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Calculated Result Card (Gauge Visualizer)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFF1E1B4B), const Color(0xFF0F172A)]
                              : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? const Color(0xFF312E81) : const Color(0xFFC7D2FE),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            l10n.calculatedSoH,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 130,
                                  height: 130,
                                  child: CircularProgressIndicator(
                                    value: _soh / 100,
                                    strokeWidth: 10,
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
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: badgeColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n.percentLost((100 - _soh).toStringAsFixed(1)),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? Colors.grey[400] : Colors.grey[600],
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
                              color: badgeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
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
                    const SizedBox(height: 24),

                    // Input Parameters
                    Text(
                      l10n.inputTelemetryValues,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: _mf05Controller,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _recalculate(),
                      decoration: InputDecoration(
                        labelText: l10n.currentCapacity,
                        prefixIcon: const Icon(Icons.battery_5_bar_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: _mf06Controller,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _recalculate(),
                      decoration: InputDecoration(
                        labelText: l10n.designCapacity,
                        prefixIcon: const Icon(Icons.battery_full_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: _mf02Controller,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.cycleCount,
                        prefixIcon: const Icon(Icons.refresh_rounded),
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
}
