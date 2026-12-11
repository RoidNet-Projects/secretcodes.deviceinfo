import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:huawei_ads/huawei_ads.dart' as hms;

import '../config/ad_config.dart';
import '../services/ad_service.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> with AutomaticKeepAliveClientMixin {
  BannerAd? _admobBanner;
  hms.BannerAd? _hmsBanner;
  bool _isBannerLoaded = false;
  bool _useHms = false;
  bool _isPremium = false;

  int _admobRetryDelay = 3;
  int _hmsRetryDelay = 3;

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
    if (Platform.isAndroid && AdConfig.bannerHuawei.isNotEmpty) {
      _useHms = !AdService.isGms;
    }

    if (_useHms) {
      try {
        _hmsBanner = hms.BannerAd(
          adSlotId: AdConfig.bannerHuawei,
          size: hms.BannerAdSize.sSmart,
          adParam: hms.AdParam(),
          listener: (hms.AdEvent event, {int? errorCode}) {
            if (event == hms.AdEvent.loaded) {
              _hmsRetryDelay = 3;
              if (mounted) {
                setState(() {
                  _isBannerLoaded = true;
                });
              }
            } else if (event == hms.AdEvent.failed) {
              debugPrint('HMS Banner Ad failed to load: $errorCode');
              _hmsBanner?.destroy();
              _hmsBanner = null;
              if (mounted) {
                setState(() {
                  _isBannerLoaded = false;
                });
              }
              _scheduleHmsRetry();
            }
          },
        );
        _hmsBanner!.loadAd();
      } catch (e) {
        debugPrint('HMS Banner init error: $e');
      }
    } else {
      if (!mounted || _isBannerLoaded || _admobBanner != null) return;
      final rawWidth = MediaQuery.sizeOf(context).width;
      final width = rawWidth > 0 ? rawWidth.truncate() : 320;
      // ignore: deprecated_member_use
      final adSize = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width) ?? AdSize.banner;

      _admobBanner = BannerAd(
        adUnitId: AdConfig.bannerAdUnitId,
        size: adSize,
        request: const AdRequest(),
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
  }

  void _scheduleAdMobRetry() {
    Future.delayed(Duration(seconds: _admobRetryDelay), () {
      if (mounted && !_isPremium && !_isBannerLoaded) {
        _initBanner();
      }
    });
    _admobRetryDelay = (_admobRetryDelay * 2).clamp(3, 64);
  }

  void _scheduleHmsRetry() {
    Future.delayed(Duration(seconds: _hmsRetryDelay), () {
      if (mounted && !_isPremium && !_isBannerLoaded) {
        _initBanner();
      }
    });
    _hmsRetryDelay = (_hmsRetryDelay * 2).clamp(3, 64);
  }

  double _getHmsBannerHeight() {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 728 ? 90.0 : 50.0;
  }

  @override
  void dispose() {
    _admobBanner?.dispose();
    _hmsBanner?.destroy();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_isPremium || !_isBannerLoaded) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.08);

    Widget? adContent;
    if (_useHms) {
      adContent = SizedBox(
        width: double.infinity,
        height: _getHmsBannerHeight(),
        child: hms.BannerView(
          adSlotId: AdConfig.bannerHuawei,
          size: hms.BannerAdSize.sSmart,
          adParam: hms.AdParam(),
        ),
      );
    } else if (_admobBanner != null) {
      adContent = SizedBox(
        width: _admobBanner!.size.width.toDouble(),
        height: _admobBanner!.size.height.toDouble(),
        child: AdWidget(ad: _admobBanner!),
      );
    }

    if (adContent == null) {
      return const SizedBox.shrink();
    }

    // Visual separation between scrollable content and anchored banner to prevent accidental clicks
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: dividerColor, width: 1)),
      ),
      padding: const EdgeInsets.only(top: 4),
      alignment: Alignment.center,
      child: adContent,
    );
  }
}
