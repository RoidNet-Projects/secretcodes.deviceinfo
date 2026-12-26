import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../services/ad_service.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> with AutomaticKeepAliveClientMixin {
  BannerAd? _admobBanner;
  bool _isBannerLoaded = false;
  bool _isPremium = false;

  int _admobRetryDelay = 3;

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
      _initBanner();
    }
  }

  Future<void> _initBanner() async {
    if (!mounted || _isBannerLoaded || _admobBanner != null) return;
    final rawWidth = MediaQuery.sizeOf(context).width;
    final width = rawWidth > 0 ? rawWidth.truncate() : 320;
    // ignore: deprecated_member_use
    final adSize = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width) ?? AdSize.banner;

    _admobBanner = BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: adSize,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _admobRetryDelay = 3;
          if (mounted) {
            setState(() {
              _isBannerLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('AdMob BannerAd failed to load: $error');
          ad.dispose();
          _admobBanner = null;
          if (mounted) {
            setState(() {
              _isBannerLoaded = false;
            });
          }
          _scheduleAdMobRetry();
        },
      ),
    );
    _admobBanner!.load();
  }

  void _scheduleAdMobRetry() {
    Future.delayed(Duration(seconds: _admobRetryDelay), () {
      if (mounted && !_isPremium && !_isBannerLoaded) {
        _initBanner();
      }
    });
    _admobRetryDelay = (_admobRetryDelay * 2).clamp(3, 64);
  }

  @override
  void dispose() {
    _admobBanner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_isPremium || !_isBannerLoaded) {
      return const SizedBox.shrink();
    }

    if (!_isBannerLoaded || _admobBanner == null) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.08);

    // Visual separation between scrollable content and anchored banner to prevent accidental clicks
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: dividerColor, width: 1)),
      ),
      padding: const EdgeInsets.only(top: 4),
      alignment: Alignment.center,
      child: SizedBox(
        width: _admobBanner!.size.width.toDouble(),
        height: _admobBanner!.size.height.toDouble(),
        child: AdWidget(ad: _admobBanner!),
      ),
    );
  }
}
