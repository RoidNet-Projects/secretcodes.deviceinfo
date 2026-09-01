import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../services/ad_service.dart';
import '../constants/app_colors.dart';

class NativeAdWidget extends StatefulWidget {
  final TemplateType templateType;
  final double? height;
  final EdgeInsetsGeometry margin;

  const NativeAdWidget({
    super.key,
    this.templateType = TemplateType.medium,
    this.height,
    this.margin = const EdgeInsets.symmetric(vertical: 8),
  });

  const NativeAdWidget.small({
    super.key,
    this.height = 100.0,
    this.margin = const EdgeInsets.symmetric(vertical: 6),
  }) : templateType = TemplateType.small;

  const NativeAdWidget.medium({
    super.key,
    this.height = 340.0,
    this.margin = const EdgeInsets.symmetric(vertical: 10),
  }) : templateType = TemplateType.medium;

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> with AutomaticKeepAliveClientMixin {
  NativeAd? _nativeAd;
  bool _isAdLoaded = false;
  bool _isPremium = false;
  int _retryDelay = 15;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPremiumAndInit();
    });
  }

  Future<void> _checkPremiumAndInit() async {
    if (!AdService.initialized) {
      await AdService.init();
    }

    final isPremium = await AdService.isPremiumUser();
    if (isPremium) {
      if (mounted) {
        setState(() {
          _isPremium = true;
        });
      }
      return;
    }
    if (mounted) {
      _initNativeAd();
    }
  }

  void _initNativeAd() {
    if (!AdService.useAdMob || !mounted) {
      return;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    _nativeAd = NativeAd(
      adUnitId: AdConfig.nativeAdUnitId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: widget.templateType,
        mainBackgroundColor: bgColor,
        cornerRadius: 16.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: AppColors.primary,
          style: NativeTemplateFontStyle.bold,
          size: 14.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: primaryTextColor,
          style: NativeTemplateFontStyle.bold,
          size: 15.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: secondaryTextColor,
          style: NativeTemplateFontStyle.normal,
          size: 12.0,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: secondaryTextColor,
          style: NativeTemplateFontStyle.normal,
          size: 11.0,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          _retryDelay = 15;
          final source = ad.responseInfo?.loadedAdapterResponseInfo?.adSourceName ?? 'AdMob Direct';
          debugPrint('NativeAd loaded successfully via [$source]');
          if (mounted) {
            setState(() {
              _isAdLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('NativeAd failed to load: $error');
          ad.dispose();
          _nativeAd = null;
          if (mounted) {
            setState(() {
              _isAdLoaded = false;
            });
          }
          _scheduleRetry();
        },
      ),
    );
    _nativeAd!.load();
  }

  void _scheduleRetry() {
    Future.delayed(Duration(seconds: _retryDelay), () {
      if (mounted && !_isPremium && !_isAdLoaded) {
        _initNativeAd();
      }
    });
    _retryDelay = (_retryDelay * 2).clamp(15, 120);
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // Strict zero-space reservation policy when loading, failed, or user is premium
    if (_isPremium || !_isAdLoaded || _nativeAd == null) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultHeight = widget.templateType == TemplateType.small ? 100.0 : 340.0;
    final adHeight = widget.height ?? defaultHeight;

    return Container(
      margin: widget.margin,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      height: adHeight,
      width: double.infinity,
      child: AdWidget(ad: _nativeAd!),
    );
  }
}
