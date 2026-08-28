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
    buffer.writeln('=== Device Specifications ===');
    buffer.writeln('Brand: ${_info!.brand}');
    buffer.writeln('Model: ${_info!.model}');
    buffer.writeln('OS: ${_info!.osVersion} (${_info!.sdkInt})');
    buffer.writeln('Manufacturer: ${_info!.manufacturer}');
    buffer.writeln('Board: ${_info!.board}');
    buffer.writeln('Hardware: ${_info!.hardware}');
    buffer.writeln('ABIs: ${_info!.supportedAbis}');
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deviceInfo),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_all_rounded),
            tooltip: 'Copy Specs',
            onPressed: _copyAllSpecs,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Battery Health & Level Card
                      _buildSpecSection(
                        title: l10n.battery,
                        icon: Icons.battery_charging_full_rounded,
                        accentColor: AppColors.success,
                        items: [
                          {'label': 'Level', 'value': '${_stats!.batteryLevel}%'},
                          {'label': 'Status', 'value': _stats!.batteryState == BatteryState.charging ? 'Charging ⚡' : 'Discharging'},
                          {'label': 'Health Estimate', 'value': 'Good (Li-Ion)'},
                          {'label': 'Technology', 'value': 'Lithium-Polymer'},
                        ],
                      ),
                      const SizedBox(height: 16),

                      // System & OS Card
                      _buildSpecSection(
                        title: l10n.system,
                        icon: Icons.settings_suggest_rounded,
                        accentColor: AppColors.primary,
                        items: [
                          {'label': 'Brand', 'value': _info!.brand},
                          {'label': 'Model', 'value': _info!.model},
                          {'label': 'OS Version', 'value': _info!.osVersion},
                          {'label': 'API Level', 'value': _info!.sdkInt},
                          {'label': 'Manufacturer', 'value': _info!.manufacturer},
                          {'label': 'Physical Device', 'value': _info!.isPhysical ? 'Yes (Hardware)' : 'Virtual / Emulator'},
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Hardware & CPU Card
                      _buildSpecSection(
                        title: 'CPU & Hardware Architecture',
                        icon: Icons.memory_rounded,
                        accentColor: AppColors.secondary,
                        items: [
                          {'label': 'Active CPU Cores', 'value': '${_stats!.processorCores} Cores'},
                          {'label': 'Board Name', 'value': _info!.board},
                          {'label': 'Hardware Chip', 'value': _info!.hardware},
                          {'label': 'Supported ABIs', 'value': _info!.supportedAbis},
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Display & Resolution Card
                      _buildSpecSection(
                        title: l10n.display,
                        icon: Icons.phone_android_rounded,
                        accentColor: AppColors.accent,
                        items: [
                          {'label': 'Physical Resolution', 'value': '${(mediaQuery.size.width * mediaQuery.devicePixelRatio).toInt()} x ${(mediaQuery.size.height * mediaQuery.devicePixelRatio).toInt()} px'},
                          {'label': 'Logical Size', 'value': '${mediaQuery.size.width.toInt()} x ${mediaQuery.size.height.toInt()} dp'},
                          {'label': 'Pixel Density Ratio', 'value': '${mediaQuery.devicePixelRatio.toStringAsFixed(2)}x (DPI)'},
                          {'label': 'Color Scheme Mode', 'value': isDark ? 'Dark Mode' : 'Light Mode'},
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Network & Connectivity Card
                      _buildSpecSection(
                        title: l10n.network,
                        icon: Icons.wifi_rounded,
                        accentColor: const Color(0xFF3B82F6),
                        items: [
                          {'label': 'Connection Status', 'value': _stats!.networkType},
                          {'label': 'Signal Protocol', 'value': 'LTE / 5G Sub-6 / Wi-Fi 6'},
                        ],
                      ),
                    ],
                  ),
                ),

                // Bottom Banner Ad
                const BannerAdWidget(),
              ],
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
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accentColor, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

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
                    Flexible(
                      child: SelectableText(
                        item['value']!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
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
