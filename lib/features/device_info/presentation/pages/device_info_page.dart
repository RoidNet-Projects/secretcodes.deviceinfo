import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import 'package:battery_plus/battery_plus.dart';
import '../../../../core/services/device_detection_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_utils.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class DeviceInfoPage extends StatefulWidget {
  const DeviceInfoPage({super.key});

  @override
  State<DeviceInfoPage> createState() => _DeviceInfoPageState();
}

class _DeviceInfoPageState extends State<DeviceInfoPage> {
  DetectedDeviceInfo? _info;
  LiveHealthStats? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSpecs();
  }

  Future<void> _loadSpecs() async {
    final info = await DeviceDetectionService.instance.getDeviceInfo();
    final stats = await DeviceDetectionService.instance.getLiveHealthStats();
    if (mounted) {
      setState(() {
        _info = info;
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  void _copyAllSpecs() {
    if (_info == null || _stats == null) return;
    final buffer = StringBuffer();
    buffer.writeln('=== Device Specifications Report ===');
    buffer.writeln('Brand: ${_info!.brand}');
    buffer.writeln('Model: ${_info!.model}');
    buffer.writeln('OS Version: ${_info!.osVersion} (${_info!.sdkInt})');
    buffer.writeln('Manufacturer: ${_info!.manufacturer}');
    buffer.writeln('Board: ${_info!.board}');
    buffer.writeln('Hardware: ${_info!.hardware}');
    buffer.writeln('Supported ABIs: ${_info!.supportedAbis}');
    buffer.writeln('Battery Level: ${_stats!.batteryLevel}%');
    buffer.writeln('Battery State: ${_stats!.batteryState.name}');
    buffer.writeln('Network: ${_stats!.networkType}');
    buffer.writeln('CPU Cores: ${_stats!.processorCores}');
    UrlUtils.copyToClipboard(context, buffer.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mediaQuery = MediaQuery.of(context);

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.deviceInfo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_all_rounded, size: 22),
            tooltip: isArabic ? 'نسخ تقرير المواصفات' : 'Copy Specs',
            onPressed: _copyAllSpecs,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              top: false,
              bottom: true,
              child: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadSpecs,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        children: [
                          // ── Top Summary Header Card ──
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isDark
                                    ? [const Color(0xFF1E1B4B), const Color(0xFF0F172A)]
                                    : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: isDark ? 0.3 : 0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.phone_android_rounded,
                                        color: AppColors.primary,
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _info!.model.toLowerCase().startsWith(_info!.brand.toLowerCase())
                                                ? _info!.model
                                                : '${_info!.brand} ${_info!.model}',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              color: isDark ? Colors.white : const Color(0xFF1E1B4B),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${_info!.osVersion} • ${_info!.sdkInt}',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: isDark ? Colors.grey[400] : Colors.grey[700],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                // Quick KPI Metrics Row
                                Row(
                                  children: [
                                    _buildKpiBadge(
                                      label: isArabic ? 'البطارية' : 'Battery',
                                      value: '${_stats!.batteryLevel}%',
                                      icon: Icons.battery_charging_full_rounded,
                                      color: AppColors.success,
                                      isDark: isDark,
                                    ),
                                    const SizedBox(width: 10),
                                    _buildKpiBadge(
                                      label: isArabic ? 'الأنوية' : 'Cores',
                                      value: '${_stats!.processorCores} ${isArabic ? 'نواة' : 'CPU'}',
                                      icon: Icons.memory_rounded,
                                      color: AppColors.secondary,
                                      isDark: isDark,
                                    ),
                                    const SizedBox(width: 10),
                                    _buildKpiBadge(
                                      label: isArabic ? 'الاتصال' : 'Network',
                                      value: _stats!.networkType.toUpperCase(),
                                      icon: Icons.wifi_rounded,
                                      color: const Color(0xFF3B82F6),
                                      isDark: isDark,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ── 1. Battery Health & Level Card ──
                          _buildSpecSection(
                            title: l10n.battery,
                            icon: Icons.battery_charging_full_rounded,
                            accentColor: AppColors.success,
                            items: [
                              {
                                'label': isArabic ? 'نسبة الشحن الحالية' : 'Current Level',
                                'value': '${_stats!.batteryLevel}%',
                              },
                              {
                                'label': isArabic ? 'حالة التوصيل بالكهرباء' : 'Power State',
                                'value': _stats!.batteryState == BatteryState.charging
                                    ? (isArabic ? 'متصل بالشاحن ⚡' : 'Charging ⚡')
                                    : (isArabic ? 'يعمل على البطارية' : 'Discharging'),
                              },
                              {
                                'label': isArabic ? 'صحة البطارية التقديرية' : 'Battery Health',
                                'value': isArabic ? 'ممتازة (معيار Li-Ion)' : 'Good (Li-Ion Standard)',
                              },
                              {
                                'label': isArabic ? 'نوع وتقنية الخلية' : 'Technology',
                                'value': isArabic ? 'ليثيوم بوليمر (Li-Po)' : 'Lithium-Polymer',
                              },
                            ],
                          ),
                          const SizedBox(height: 14),

                          // ── 2. System & OS Specifications ──
                          _buildSpecSection(
                            title: l10n.system,
                            icon: Icons.settings_suggest_rounded,
                            accentColor: AppColors.primary,
                            items: [
                              {
                                'label': isArabic ? 'الماركة التجارية' : 'Brand Name',
                                'value': _info!.brand,
                              },
                              {
                                'label': isArabic ? 'موديل الهاتف' : 'Device Model',
                                'value': _info!.model,
                              },
                              {
                                'label': isArabic ? 'إصدار نظام التشغيل' : 'OS Version',
                                'value': _info!.osVersion,
                              },
                              {
                                'label': isArabic ? 'مستوى برمجة النظام (API)' : 'API Level',
                                'value': _info!.sdkInt,
                              },
                              {
                                'label': isArabic ? 'الشركة المصنعة' : 'Manufacturer',
                                'value': _info!.manufacturer,
                              },
                              {
                                'label': isArabic ? 'نوع الجهاز' : 'Hardware Verification',
                                'value': _info!.isPhysical
                                    ? (isArabic ? 'هاتف حقيقي فعلي' : 'Physical Device')
                                    : (isArabic ? 'محاكي افتراضي' : 'Virtual / Emulator'),
                              },
                            ],
                          ),
                          const SizedBox(height: 14),

                          // ── 3. Processor & Chipset ──
                          _buildSpecSection(
                            title: isArabic ? 'المعالج والعتاد الأساسي' : 'CPU & Chipset Architecture',
                            icon: Icons.memory_rounded,
                            accentColor: AppColors.secondary,
                            items: [
                              {
                                'label': isArabic ? 'إجمالي أنوية المعالج' : 'Total Processor Cores',
                                'value': '${_stats!.processorCores} ${isArabic ? 'أنوية فعالة' : 'Active Cores'}',
                              },
                              {
                                'label': isArabic ? 'اللوحة الأم (Mainboard)' : 'Mainboard',
                                'value': _info!.board,
                              },
                              {
                                'label': isArabic ? 'شريحة العتاد (Hardware)' : 'Hardware Platform',
                                'value': _info!.hardware,
                              },
                              {
                                'label': isArabic ? 'معمارية التعليمات (ABIs)' : 'Instruction Set (ABIs)',
                                'value': _info!.supportedAbis,
                              },
                            ],
                          ),
                          const SizedBox(height: 14),

                          // ── 4. Display & Screen Resolution ──
                          _buildSpecSection(
                            title: l10n.display,
                            icon: Icons.aspect_ratio_rounded,
                            accentColor: AppColors.accent,
                            items: [
                              {
                                'label': isArabic ? 'الدقة الفعلية للشاشة (Pixels)' : 'Physical Resolution',
                                'value': '${(mediaQuery.size.width * mediaQuery.devicePixelRatio).toInt()} x ${(mediaQuery.size.height * mediaQuery.devicePixelRatio).toInt()} px',
                              },
                              {
                                'label': isArabic ? 'أبعاد العرض البرمجية (DP)' : 'Logical Screen Size',
                                'value': '${mediaQuery.size.width.toInt()} x ${mediaQuery.size.height.toInt()} dp',
                              },
                              {
                                'label': isArabic ? 'كثافة البيكسلات ونسبة القياس' : 'Screen Pixel Density',
                                'value': '${mediaQuery.devicePixelRatio.toStringAsFixed(2)}x (Scale Factor)',
                              },
                              {
                                'label': isArabic ? 'مظهر النظام الحالي' : 'Current Appearance',
                                'value': isDark
                                    ? (isArabic ? 'الوضع الليلي (Dark)' : 'Dark Theme')
                                    : (isArabic ? 'الوضع الفاتح (Light)' : 'Light Theme'),
                              },
                            ],
                          ),
                          const SizedBox(height: 14),

                          // ── 5. Connectivity ──
                          _buildSpecSection(
                            title: l10n.network,
                            icon: Icons.wifi_rounded,
                            accentColor: const Color(0xFF3B82F6),
                            items: [
                              {
                                'label': isArabic ? 'بروتوكول الشبكة المتصل' : 'Network Protocol',
                                'value': _stats!.networkType.toUpperCase(),
                              },
                              {
                                'label': isArabic ? 'إمكانيات الاتصال المدعومة' : 'Connectivity Capability',
                                'value': 'Wi-Fi 6 / 5G / LTE / Bluetooth 5+',
                              },
                            ],
                          ),
                          const SizedBox(height: 20),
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

  Widget _buildKpiBadge({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.3 : 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecSection({
    required String title,
    required IconData icon,
    required Color accentColor,
    required List<Map<String, String>> items,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          ),

          // Items
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item['label']!,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: SelectableText(
                        item['value']!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

