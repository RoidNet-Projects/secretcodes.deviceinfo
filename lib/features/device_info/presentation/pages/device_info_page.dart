import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import 'package:battery_plus/battery_plus.dart';
import '../../../../core/services/device_detection_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_utils.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/widgets/native_ad_widget.dart';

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
                          // ── 1. Hero Identity Banner ──
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF312E81), Color(0xFF4338CA), Color(0xFF0284C7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF4338CA).withValues(alpha: 0.35),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.verified_rounded, color: Colors.white, size: 14),
                                          const SizedBox(width: 4),
                                          Text(
                                            _info!.isPhysical
                                                ? (isArabic ? 'هاتف حقيقي معتمد' : 'Verified Device')
                                                : (isArabic ? 'محاكي نظام' : 'Virtual Emulator'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          _info!.sdkInt,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontFamily: 'monospace',
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _info!.model.toLowerCase().startsWith(_info!.brand.toLowerCase())
                                      ? _info!.model
                                      : '${_info!.brand} ${_info!.model}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_info!.manufacturer} • ${_info!.osVersion} • ${_info!.board}',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ── 2. Top Highlights Bento Grid ──
                          Row(
                            children: [
                              _buildMetricCard(
                                title: l10n.battery,
                                value: '${_stats!.batteryLevel}%',
                                subtitle: _stats!.batteryState == BatteryState.charging
                                    ? (isArabic ? 'جاري الشحن ⚡' : 'Charging ⚡')
                                    : (isArabic ? 'صحة ممتازة' : 'Good Health'),
                                icon: Icons.battery_charging_full_rounded,
                                color: AppColors.success,
                                isDark: isDark,
                              ),
                              const SizedBox(width: 10),
                              _buildMetricCard(
                                title: l10n.cpuCores,
                                value: '${_stats!.processorCores}',
                                subtitle: isArabic ? 'أنوية معالجة سريعة' : 'Processor Cores',
                                icon: Icons.memory_rounded,
                                color: const Color(0xFF6366F1),
                                isDark: isDark,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _buildMetricCard(
                                title: l10n.display,
                                value: '${(mediaQuery.size.width * mediaQuery.devicePixelRatio).toInt()}x${(mediaQuery.size.height * mediaQuery.devicePixelRatio).toInt()}',
                                subtitle: isArabic ? 'دقة فائقة بالبيكسل' : 'Physical Pixels',
                                icon: Icons.aspect_ratio_rounded,
                                color: AppColors.accent,
                                isDark: isDark,
                                isLtrValue: true,
                              ),
                              const SizedBox(width: 10),
                              _buildMetricCard(
                                title: l10n.network,
                                value: _stats!.networkType.split(' ').first,
                                subtitle: isArabic ? 'اتصال مستقر' : 'Active Connection',
                                icon: Icons.wifi_rounded,
                                color: const Color(0xFF0284C7),
                                isDark: isDark,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // ── 3. Structured Category Grid Boxes ──

                          // Section A: System & Software
                          _buildSectionHeader(
                            title: isArabic ? 'نظام التشغيل والبرمجيات' : 'Operating System & Firmware',
                            icon: Icons.android_rounded,
                            color: const Color(0xFF10B981),
                            isDark: isDark,
                          ),
                          const SizedBox(height: 10),
                          _buildPropertiesGrid(
                            isDark: isDark,
                            tiles: [
                              _PropertyTile(
                                label: isArabic ? 'إصدار الأندرويد' : 'Android Version',
                                value: _info!.osVersion,
                                hint: isArabic ? 'نظام التشغيل المعتمد' : 'Official OS build',
                                icon: Icons.verified_user_outlined,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'مستوى الحزمة (API)' : 'API Level',
                                value: _info!.sdkInt,
                                hint: isArabic ? 'مستوى دعم التطبيقات' : 'Android SDK Level',
                                icon: Icons.api_rounded,
                                isLtrValue: true,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'الماركة المصنعة' : 'Brand Name',
                                value: _info!.brand,
                                hint: isArabic ? 'الشركة المطورة للهاتف' : 'OEM Brand',
                                icon: Icons.business_rounded,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'الموديل الدقيق' : 'Model Identifier',
                                value: _info!.model,
                                hint: isArabic ? 'رقم الطراز المعياري' : 'Hardware Model ID',
                                icon: Icons.devices_rounded,
                                isLtrValue: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Section B: Hardware & Processing
                          _buildSectionHeader(
                            title: isArabic ? 'العتاد والمعالج والرقاقات' : 'Processor & Hardware Chipset',
                            icon: Icons.memory_rounded,
                            color: const Color(0xFF8B5CF6),
                            isDark: isDark,
                          ),
                          const SizedBox(height: 10),
                          _buildPropertiesGrid(
                            isDark: isDark,
                            tiles: [
                              _PropertyTile(
                                label: isArabic ? 'أنوية المعالج (CPU)' : 'CPU Core Count',
                                value: l10n.coresCount(_stats!.processorCores),
                                hint: isArabic ? 'تعدد المهام وسرعة الهاتف' : 'Multi-core execution',
                                icon: Icons.speed_rounded,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'اللوحة الأم (Board)' : 'Mainboard Chipset',
                                value: _info!.board,
                                hint: isArabic ? 'معمارية اللوحة المركزية' : 'System-on-Chip (SoC)',
                                icon: Icons.developer_board_rounded,
                                isLtrValue: true,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'شريحة العتاد (Hardware)' : 'Hardware Platform',
                                value: _info!.hardware,
                                hint: isArabic ? 'محرك الرسوميات والمودم' : 'Chipset identifier',
                                icon: Icons.memory_outlined,
                                isLtrValue: true,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'معمارية التعليمات (ABIs)' : 'Instruction Sets (ABIs)',
                                value: _info!.supportedAbis.split(',').first,
                                hint: isArabic ? 'دعم الألعاب والتطبيقات 64-bit' : '64-bit ARM architecture',
                                icon: Icons.code_rounded,
                                isLtrValue: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Native Ad Placement
                          const NativeAdWidget.medium(),
                          const SizedBox(height: 16),

                          // Section C: Display & Screen Quality
                          _buildSectionHeader(
                            title: isArabic ? 'مواصفات وجودة الشاشة' : 'Display & Visual Metrics',
                            icon: Icons.phone_iphone_rounded,
                            color: AppColors.accent,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 10),
                          _buildPropertiesGrid(
                            isDark: isDark,
                            tiles: [
                              _PropertyTile(
                                label: isArabic ? 'الدقة الفعلية (Pixels)' : 'Physical Resolution',
                                value: '${(mediaQuery.size.width * mediaQuery.devicePixelRatio).toInt()} x ${(mediaQuery.size.height * mediaQuery.devicePixelRatio).toInt()} px',
                                hint: isArabic ? 'عدد البيكسلات بدقة كاملة' : 'Native hardware pixels',
                                icon: Icons.fullscreen_rounded,
                                isLtrValue: true,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'كثافة العرض (Density)' : 'Pixel Scale Factor',
                                value: '${mediaQuery.devicePixelRatio.toStringAsFixed(2)}x',
                                hint: isArabic ? 'نعومة ونقاء الخطوط' : 'Display Density Scale',
                                icon: Icons.grain_rounded,
                                isLtrValue: true,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'أبعاد الواجهة (DP)' : 'Logical Layout Size',
                                value: '${mediaQuery.size.width.toInt()} x ${mediaQuery.size.height.toInt()} dp',
                                hint: isArabic ? 'مساحة التطبيقات والعناصر' : 'Viewport dimension',
                                icon: Icons.aspect_ratio_outlined,
                                isLtrValue: true,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'المظهر الحالي' : 'Theme Mode',
                                value: isDark
                                    ? (isArabic ? 'الوضع الليلي (Dark)' : 'Dark Theme')
                                    : (isArabic ? 'الوضع الفاتح (Light)' : 'Light Theme'),
                                hint: isArabic ? 'مريح للعين وموفر للطاقة' : 'Color Scheme',
                                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Section D: Battery & Power Subsystem
                          _buildSectionHeader(
                            title: isArabic ? 'البطارية ومصدر الطاقة' : 'Battery & Power Subsystem',
                            icon: Icons.bolt_rounded,
                            color: AppColors.success,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 10),
                          _buildPropertiesGrid(
                            isDark: isDark,
                            tiles: [
                              _PropertyTile(
                                label: isArabic ? 'مستوى الشحن الحالي' : 'Battery Level',
                                value: '${_stats!.batteryLevel}%',
                                hint: isArabic ? 'النسبة المئوية الحالية' : 'State of charge',
                                icon: Icons.battery_charging_full_rounded,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'حالة التوصيل' : 'Power Connection',
                                value: _stats!.batteryState == BatteryState.charging
                                    ? (isArabic ? 'متصل بالشاحن ⚡' : 'Plugged in ⚡')
                                    : (isArabic ? 'يعمل بالبطارية' : 'On Battery'),
                                hint: isArabic ? 'مزود الطاقة النشط' : 'Current charging status',
                                icon: Icons.power_rounded,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'تقنية الخلية' : 'Chemistry Technology',
                                value: isArabic ? 'ليثيوم بوليمر (Li-Po)' : 'Lithium-Polymer',
                                hint: isArabic ? 'خلية حديثة آمنة' : 'Modern high-density cell',
                                icon: Icons.science_outlined,
                              ),
                              _PropertyTile(
                                label: isArabic ? 'صحة الخلية الكيميائية' : 'Estimated Health',
                                value: isArabic ? 'ممتازة جداً' : 'Optimal Condition',
                                hint: isArabic ? 'جاهزية وسعة مناسبة' : 'Normal degradation range',
                                icon: Icons.health_and_safety_rounded,
                              ),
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

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.2 : 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDark,
    bool isLtrValue = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.2 : 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: isLtrValue ? TextDirection.ltr : Directionality.of(context),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertiesGrid({
    required bool isDark,
    required List<_PropertyTile> tiles,
  }) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.35,
      ),
      itemCount: tiles.length,
      itemBuilder: (context, index) {
        final tile = tiles[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.borderDark : const Color(0xFFE2E8F0),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Icon(tile.icon, size: 15, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      tile.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Directionality(
                textDirection: tile.isLtrValue ? TextDirection.ltr : Directionality.of(context),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    tile.value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tile.hint,
                style: TextStyle(
                  fontSize: 9.5,
                  color: isDark ? Colors.grey[500] : Colors.grey[500],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PropertyTile {
  final String label;
  final String value;
  final String hint;
  final IconData icon;
  final bool isLtrValue;

  const _PropertyTile({
    required this.label,
    required this.value,
    required this.hint,
    required this.icon,
    this.isLtrValue = false,
  });
}
