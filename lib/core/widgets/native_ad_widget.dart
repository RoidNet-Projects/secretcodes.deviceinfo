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
      request: const AdRequest(nonPersonalizedAds: true),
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
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final defaultHeight = widget.templateType == TemplateType.small ? 110.0 : 350.0;
    final adHeight = widget.height ?? defaultHeight;

    // Distinct container + explicit Sponsored label to clearly separate native ads from app content
    return Container(
      margin: widget.margin,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.amber.withValues(alpha: 0.35) : Colors.amber.shade700.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4, bottom: 6),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isArabic ? 'إعلان ممول' : 'Sponsored Ad',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.amber.shade300 : Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: adHeight,
              width: double.infinity,
              child: AdWidget(ad: _nativeAd!),
            ),
          ),
        ],
      ),
    );
  }
}
