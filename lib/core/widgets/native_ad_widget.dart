import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../services/ad_service.dart';

class NativeAdWidget extends StatefulWidget {
  final String factoryId;
  final double height;

  const NativeAdWidget({
    super.key,
    this.factoryId = 'mediumTemplate',
    this.height = 300.0,
  });

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> {
  NativeAd? _nativeAd;
  bool _isAdLoaded = false;
  bool _isPremium = false;
  int _retryDelay = 2;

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
    _initNativeAd();
  }

  void _initNativeAd() {
    if (!AdService.useAdMob) {
      return;
    }

    _nativeAd = NativeAd(
      adUnitId: AdConfig.nativeAdUnitId,
      factoryId: widget.factoryId,
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          _retryDelay = 2;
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
    _retryDelay = (_retryDelay * 2).clamp(2, 64);
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isPremium || !_isAdLoaded || _nativeAd == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AdWidget(ad: _nativeAd!),
    );
  }
}
