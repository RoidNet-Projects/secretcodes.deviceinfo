import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/services/device_detection_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/app_update_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/widgets/double_back_to_close.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/widgets/native_ad_widget.dart';
import '../widgets/hero_brand_card.dart';
import '../widgets/quick_health_bar.dart';
import '../widgets/brand_grid.dart';
import '../widgets/protocol_guide_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DetectedDeviceInfo? _deviceInfo;
  LiveHealthStats? _healthStats;
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkDisclaimerAndUpdates();
      _handleSmartInAppReview();
    });
  }

  Future<void> _loadData() async {
    final info = await DeviceDetectionService.instance.getDeviceInfo();
    final stats = await DeviceDetectionService.instance.getLiveHealthStats();
    if (mounted) {
      setState(() {
        _deviceInfo = info;
        _healthStats = stats;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSmartInAppReview() async {
    final launchCount = await StorageService.instance.incrementAndGetLaunchCount();
    final hasPrompted = await StorageService.instance.hasPromptedForReview();
    if (launchCount >= 2 && !hasPrompted) {
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) {
        try {
          final inAppReview = InAppReview.instance;
          if (await inAppReview.isAvailable()) {
            await inAppReview.requestReview();
            await StorageService.instance.setPromptedForReview();
          }
        } catch (e) {
          debugPrint('Smart In-App Review notice: $e');
        }
      }
    }
  }

  Future<void> _checkDisclaimerAndUpdates() async {
    // 1. Check if user already agreed to disclaimer
    final agreed = await StorageService.instance.isDisclaimerAgreed();
    if (!agreed && mounted) {
      _showDisclaimerDialog();
    }

    // 2. Check for App Updates in Firestore (RoidNet requirement)
    if (mounted) {
      AppUpdateService.instance.checkForUpdates(context);
    }
  }

  void _showDisclaimerDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.security_rounded, color: AppColors.primary, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.disclaimerTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.disclaimerBody,
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              await StorageService.instance.setDisclaimerAgreed();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(
              l10n.agreeAndContinue,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _onBottomNavTapped(int index) {
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        break; // Already on Home
      case 1:
        context.push(AppRoutes.codes);
        break;
      case 2:
        context.push(AppRoutes.diagnostics);
        break;
      case 3:
        context.push(AppRoutes.settings);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DoubleBackToCloseWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.appName,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.dialpad_rounded, size: 24),
              tooltip: l10n.dialer,
              onPressed: () => context.push(AppRoutes.dialer),
            ),
            IconButton(
              icon: const Icon(Icons.settings_rounded, size: 24),
              tooltip: l10n.settings,
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onBottomNavTapped,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedItemColor: AppColors.primary,
          elevation: 8,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_rounded),
              activeIcon: const Icon(Icons.home_rounded, color: AppColors.primary),
              label: l10n.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.code_rounded),
              activeIcon: const Icon(Icons.code_rounded, color: AppColors.primary),
              label: l10n.codes,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.health_and_safety_rounded),
              activeIcon: const Icon(Icons.health_and_safety_rounded, color: AppColors.primary),
              label: l10n.diagnostics,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_rounded),
              activeIcon: const Icon(Icons.settings_rounded, color: AppColors.primary),
              label: l10n.settings,
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        children: [
                          // Search Bar Trigger
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => context.push(AppRoutes.codes),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.surfaceDark : Colors.white,
                                borderRadius: BorderRadius.circular(16),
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
                              child: Row(
                                children: [
                                  const Icon(Icons.search_rounded, color: AppColors.primary, size: 24),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n.searchHint,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Dynamic Hero Brand Card
                          if (_deviceInfo != null)
                            HeroBrandCard(info: _deviceInfo!),
                          const SizedBox(height: 16),

                          // Quick Health Bar
                          if (_healthStats != null)
                            QuickHealthBar(stats: _healthStats!),
                          const SizedBox(height: 20),

                          // Quick Power Utilities Section
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () => context.push(AppRoutes.antiSpy),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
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
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 22),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: AlignmentDirectional.centerStart,
                                                child: Text(
                                                  l10n.antiSpyShort,
                                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: AlignmentDirectional.centerStart,
                                                child: Text(
                                                  l10n.callDivertsShort,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () => context.push(AppRoutes.networkPing),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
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
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.teal.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(Icons.speed_rounded, color: Colors.teal, size: 22),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: AlignmentDirectional.centerStart,
                                                child: Text(
                                                  l10n.networkPingShort,
                                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: AlignmentDirectional.centerStart,
                                                child: Text(
                                                  l10n.dnsLatencyShort,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Supported Brands Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.supportedBrands,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                ),
                              ),
                              TextButton(
                                onPressed: () => context.push(AppRoutes.codes),
                                child: Text(
                                  l10n.filterAll,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Brand Grid
                          const BrandGrid(),
                          const SizedBox(height: 20),

                          // Native Ad Placement
                          const NativeAdWidget.medium(),
                          const SizedBox(height: 12),

                          // Protocol Guide
                          const ProtocolGuideCard(),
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
}
