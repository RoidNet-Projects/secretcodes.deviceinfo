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

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _admobBanner;
  hms.BannerAd? _hmsBanner;
  bool _isBannerLoaded = false;
  bool _useHms = false;
  bool _isPremium = false;

  int _admobRetryDelay = 2;
  int _hmsRetryDelay = 2;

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
    _initBanner();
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
              _hmsRetryDelay = 2;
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
      if (!mounted) return;
      final width = MediaQuery.of(context).size.width.truncate();
      final orientation = MediaQuery.of(context).orientation;
      // ignore: deprecated_member_use
      final adSize = (await AdSize.getAnchoredAdaptiveBannerAdSize(orientation, width)) ?? AdSize.banner;

      _admobBanner = BannerAd(
        adUnitId: AdConfig.bannerAdUnitId,
        size: adSize,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            _admobRetryDelay = 2;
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
    _admobRetryDelay = (_admobRetryDelay * 2).clamp(2, 64);
  }

  void _scheduleHmsRetry() {
    Future.delayed(Duration(seconds: _hmsRetryDelay), () {
      if (mounted && !_isPremium && !_isBannerLoaded) {
        _initBanner();
      }
    });
    _hmsRetryDelay = (_hmsRetryDelay * 2).clamp(2, 64);
  }

  @override
  void dispose() {
    _admobBanner?.dispose();
    _hmsBanner?.destroy();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isPremium || !_isBannerLoaded) {
      return const SizedBox.shrink();
    }

    if (_useHms) {
      return const SizedBox.shrink();
    } else {
      if (_admobBanner != null) {
        return SafeArea(
          top: false,
          child: Container(
            alignment: Alignment.center,
            width: double.infinity,
            height: _admobBanner!.size.height.toDouble(),
            child: SizedBox(
              width: _admobBanner!.size.width.toDouble(),
              height: _admobBanner!.size.height.toDouble(),
              child: AdWidget(ad: _admobBanner!),
            ),
          ),
        );
      }
    }

    return const SizedBox.shrink();
  }
}
