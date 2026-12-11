import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:huawei_ads/huawei_ads.dart' as hms;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../config/ad_config.dart';
import '../config/iap_config.dart';
import '../utils/platform_utils.dart';

class AdService {
  static bool _useAdMob = true;
  static bool _initialized = false;
  static bool _isAdShowing = false;
  static Future<void>? _initFuture;
  static DateTime? _pausedTime;
  static bool _isPremiumCached = false;
  static bool _isPremiumCacheLoaded = false;
  static bool _observerAdded = false;

  static bool get isGms => _useAdMob;
  static bool get useAdMob => _useAdMob;
  static bool get initialized => _initialized;
  static bool get isAdShowing => _isAdShowing;

  // ── AdMob Ads Instances ──
  static InterstitialAd? _admobInterstitial;
  static RewardedAd? _admobRewarded;
  static AppOpenAd? _admobAppOpen;

  static bool _isInterstitialLoading = false;
  static bool _isRewardedLoading = false;
  static bool _isAppOpenLoading = false;

  static DateTime? _appOpenLoadTime;

  // ── Exponential Backoff Retry Delays (in seconds) ──
  static int _interstitialRetryDelay = 2;
  static int _rewardedRetryDelay = 2;
  static int _appOpenRetryDelay = 2;

  // ── HMS Ads Instances ──
  static hms.InterstitialAd? _hmsInterstitial;
  static hms.RewardAd? _hmsRewarded;

  /// Initialize Ad SDKs depending on GMS/HMS availability and Premium status
  static Future<void> init() {
    _initFuture ??= _doInit();
    return _initFuture!;
  }

  static Future<void> _doInit() async {
    if (_initialized) return;

    // 1. Check if user is Premium
    final premium = await isPremiumUser();
    if (premium) {
      debugPrint('Premium user detected. Disabling all ad loading.');
      _initialized = true;
      return;
    }

    // 2. Detect service provider
    if (Platform.isAndroid) {
      if (AppConfig.supportsHuawei) {
        final hasGms = await PlatformService.hasGms();
        _useAdMob = hasGms;
      } else {
        _useAdMob = true;
      }
    } else {
      _useAdMob = true;
    }

    if (_useAdMob) {
      final completer = Completer<void>();
      // 3. Request UMP Consent for GDPR Compliance
      final params = ConsentRequestParameters(
        tagForUnderAgeOfConsent: AdConfig.tagForChildDirectedTreatment,
      );
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          ConsentForm.loadAndShowConsentFormIfRequired((FormError? formError) async {
            if (formError != null) {
              debugPrint('Consent form error: ${formError.message}');
            }
            final canRequest = await ConsentInformation.instance.canRequestAds();
            if (canRequest) {
              await _initializeMobileAds();
            } else {
              debugPrint('AdMob consent not granted. Skipping MobileAds init.');
            }
            if (!completer.isCompleted) completer.complete();
          });
        },
        (FormError error) async {
          debugPrint(
            'Consent request update failed: ${error.message}. Checking canRequestAds.',
          );
          final canRequest = await ConsentInformation.instance.canRequestAds();
          if (canRequest) {
            await _initializeMobileAds();
          }
          if (!completer.isCompleted) completer.complete();
        },
      );
      await completer.future;
    } else {
      // 4. Initialize HMS Ads
      try {
        await hms.HwAds.init();
        _loadHMSInterstitial();
        _loadHMSRewarded();
      } catch (e) {
        debugPrint('HMS Ads initialization error: $e');
      }
    }

    _initialized = true;
  }

  /// Check if privacy settings form options are required for the user
  static Future<bool> get isConsentPrivacySettingsRequired async {
    if (!_useAdMob) return false;
    final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    return status == PrivacyOptionsRequirementStatus.required;
  }

  /// Show the privacy settings consent options form to let user change options
  static void showConsentRevocationForm(BuildContext context) {
    ConsentForm.loadConsentForm((ConsentForm consentForm) {
      consentForm.show((FormError? formError) {
        if (formError != null) {
          debugPrint('Revocation form show error: ${formError.message}');
        }
      });
    }, (FormError formError) {
      debugPrint('Revocation form load error: ${formError.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load privacy options.')),
      );
    });
  }

  /// Helper to check Premium status in SharedPreferences (cached)
  static Future<bool> isPremiumUser() async {
    if (_isPremiumCacheLoaded) return _isPremiumCached;
    try {
      final prefs = await SharedPreferences.getInstance();
      _isPremiumCached = prefs.getBool(IAPConfig.premiumStatusKey) ?? false;
      _isPremiumCacheLoaded = true;
      return _isPremiumCached;
    } catch (e) {
      debugPrint('Error loading premium status: $e');
      return _isPremiumCached;
    }
  }

  /// Update the cached premium status
  static void setPremiumCached(bool isPremium) {
    _isPremiumCached = isPremium;
    _isPremiumCacheLoaded = true;
  }

  /// Initialize Google Mobile Ads and preload all formats
  static Future<void> _initializeMobileAds() async {
    final requestConfig = RequestConfiguration(
      maxAdContentRating: _getMaxAdContentRating(AdConfig.maxAdContentRating),
    );
    await MobileAds.instance.updateRequestConfiguration(requestConfig);

    await MobileAds.instance.initialize();
    _loadAdMobAppOpen();
    _loadAdMobInterstitial();
    _loadAdMobRewarded();

    if (!_observerAdded) {
      WidgetsBinding.instance.addObserver(_AdLifecycleObserver());
      _observerAdded = true;
    }
  }

  static String _getMaxAdContentRating(String rating) {
    switch (rating.toUpperCase()) {
      case 'G':
        return MaxAdContentRating.g;
      case 'PG':
        return MaxAdContentRating.pg;
      case 'T':
        return MaxAdContentRating.t;
      case 'MA':
        return MaxAdContentRating.ma;
      default:
        return MaxAdContentRating.ma;
    }
  }

  // ── AdMob Interstitial ──
  static DateTime? _lastInterstitialShowTime;

  static void _loadAdMobInterstitial() async {
    if (await isPremiumUser()) return;
    if (_isInterstitialLoading || _admobInterstitial != null) return;
    _isInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _admobInterstitial = ad;
          _isInterstitialLoading = false;
          _interstitialRetryDelay = 2;
        },
        onAdFailedToLoad: (error) {
          _isInterstitialLoading = false;
          _admobInterstitial = null;
          debugPrint(
            'Interstitial failed to load: $error. Retrying in $_interstitialRetryDelay seconds...',
          );

          Future.delayed(Duration(seconds: _interstitialRetryDelay), () {
            _loadAdMobInterstitial();
          });
          _interstitialRetryDelay = (_interstitialRetryDelay * 2).clamp(2, 64);
        },
      ),
    );
  }

  // ── AdMob Rewarded ──
  static void _loadAdMobRewarded() async {
    if (await isPremiumUser()) return;
    if (_isRewardedLoading || _admobRewarded != null) return;
    _isRewardedLoading = true;

    RewardedAd.load(
      adUnitId: AdConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _admobRewarded = ad;
          _isRewardedLoading = false;
          _rewardedRetryDelay = 2;
        },
        onAdFailedToLoad: (error) {
          _isRewardedLoading = false;
          _admobRewarded = null;
          debugPrint(
            'Rewarded failed to load: $error. Retrying in $_rewardedRetryDelay seconds...',
          );

          Future.delayed(Duration(seconds: _rewardedRetryDelay), () {
            _loadAdMobRewarded();
          });
          _rewardedRetryDelay = (_rewardedRetryDelay * 2).clamp(2, 64);
        },
      ),
    );
  }

  // ── AdMob App Open ──
  static void _loadAdMobAppOpen() async {
    if (await isPremiumUser()) return;
    if (_isAppOpenLoading || _admobAppOpen != null) return;
    _isAppOpenLoading = true;

    AppOpenAd.load(
      adUnitId: AdConfig.appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _admobAppOpen = ad;
          _isAppOpenLoading = false;
          _appOpenLoadTime = DateTime.now();
          _appOpenRetryDelay = 2;
        },
        onAdFailedToLoad: (error) {
          _isAppOpenLoading = false;
          _admobAppOpen = null;
          debugPrint(
            'AppOpenAd failed to load: $error. Retrying in $_appOpenRetryDelay seconds...',
          );

          Future.delayed(Duration(seconds: _appOpenRetryDelay), () {
            _loadAdMobAppOpen();
          });
          _appOpenRetryDelay = (_appOpenRetryDelay * 2).clamp(2, 64);
        },
      ),
    );
  }

  // ── HMS Interstitial ──
  static void _loadHMSInterstitial() async {
    if (await isPremiumUser()) return;
    if (AdConfig.interstitialHuawei.isEmpty) return;

    try {
      _hmsInterstitial = hms.InterstitialAd(
        adSlotId: AdConfig.interstitialHuawei,
        adParam: hms.AdParam(),
      );
      _hmsInterstitial?.loadAd();
    } catch (e) {
      debugPrint('HMS Interstitial load error: $e');
    }
  }

  // ── HMS Rewarded ──
  static void _loadHMSRewarded() async {
    if (await isPremiumUser()) return;
    if (AdConfig.rewardedHuawei.isEmpty) return;

    try {
      _hmsRewarded = hms.RewardAd();
      _hmsRewarded?.loadAd(adSlotId: AdConfig.rewardedHuawei, adParam: hms.AdParam());
    } catch (e) {
      debugPrint('HMS Rewarded load error: $e');
    }
  }

  static DateTime? _lastFullScreenAdDismissedTime;

  // ── Public Display API ──

  /// Show App Open Ad on app startup or resume
  static void showAppOpenAd() async {
    if (await isPremiumUser() || _isAdShowing) return;

    // Suppress App Open ad if a fullscreen ad was recently dismissed within 30s
    if (_lastFullScreenAdDismissedTime != null) {
      final elapsedSinceAd = DateTime.now().difference(_lastFullScreenAdDismissedTime!);
      if (elapsedSinceAd.inSeconds < 30) {
        debugPrint('App Open Ad suppressed: fullscreen ad dismissed ${elapsedSinceAd.inSeconds}s ago.');
        return;
      }
    }

    if (_useAdMob) {
      final hasExpired =
          _appOpenLoadTime != null &&
          DateTime.now().difference(_appOpenLoadTime!) >
              const Duration(hours: 4);

      if (_admobAppOpen != null && !hasExpired) {
        _isAdShowing = true;
        _admobAppOpen!.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            _admobAppOpen = null;
            _isAdShowing = false;
            _lastFullScreenAdDismissedTime = DateTime.now();
            _loadAdMobAppOpen();
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            _admobAppOpen = null;
            _isAdShowing = false;
            _lastFullScreenAdDismissedTime = DateTime.now();
            _loadAdMobAppOpen();
          },
        );
        _admobAppOpen!.show();
      } else {
        _loadAdMobAppOpen();
      }
    }
  }

  static void setPausedTime(DateTime? time) {
    _pausedTime = time;
  }

  static void showAppOpenAdOnResume() {
    if (_isAdShowing) return;

    // Guard against showing App Open right after dismissed interstitial/rewarded (30s minimum)
    if (_lastFullScreenAdDismissedTime != null) {
      final elapsedSinceAd = DateTime.now().difference(_lastFullScreenAdDismissedTime!);
      if (elapsedSinceAd.inSeconds < 30) {
        return;
      }
    }

    // Only show on genuine background resume (paused for >= 30s), never on null _pausedTime
    if (_pausedTime != null) {
      final elapsed = DateTime.now().difference(_pausedTime!);
      _pausedTime = null;
      if (elapsed.inSeconds >= 30) {
        showAppOpenAd();
      }
    }
  }

  static int _actionCounter = 0;

  /// Increment action count and show Interstitial ad when threshold is reached
  static void incrementActionAndShowInterstitial(
    BuildContext context, {
    int threshold = 3,
    VoidCallback? onClosed,
  }) {
    _actionCounter++;
    if (_actionCounter >= threshold) {
      _actionCounter = 0;
      showInterstitial(context, onClosed: onClosed);
    } else {
      if (onClosed != null) onClosed();
    }
  }

  /// Show Interstitial Ad immediately
  static void showInterstitial(
    BuildContext context, {
    VoidCallback? onClosed,
  }) async {
    if (await isPremiumUser()) {
      if (onClosed != null) onClosed();
      return;
    }

    if (_isAdShowing) {
      if (onClosed != null) onClosed();
      return;
    }

    // Enforce a minimum 120-second (2-minute) cooldown between interstitial ads
    if (_lastInterstitialShowTime != null) {
      final elapsed = DateTime.now().difference(_lastInterstitialShowTime!);
      if (elapsed.inSeconds < 120) {
        if (onClosed != null) onClosed();
        return;
      }
    }

    if (_useAdMob) {
      if (_admobInterstitial != null) {
        _isAdShowing = true;
        final adToShow = _admobInterstitial!;
        adToShow.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            _admobInterstitial = null;
            _isAdShowing = false;
            _lastFullScreenAdDismissedTime = DateTime.now();
            _lastInterstitialShowTime = DateTime.now();
            _loadAdMobInterstitial();
            if (onClosed != null) onClosed();
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            _admobInterstitial = null;
            _isAdShowing = false;
            _lastFullScreenAdDismissedTime = DateTime.now();
            _loadAdMobInterstitial();
            if (onClosed != null) onClosed();
          },
        );
        adToShow.show();
      } else {
        _loadAdMobInterstitial();
        if (onClosed != null) onClosed();
      }
    } else {
      final isLoaded = (await _hmsInterstitial?.isLoaded()) ?? false;
      if (_hmsInterstitial != null && isLoaded) {
        _isAdShowing = true;
        final adToShow = _hmsInterstitial!;
        adToShow.show();
        _isAdShowing = false;
        _lastFullScreenAdDismissedTime = DateTime.now();
        _lastInterstitialShowTime = DateTime.now();
        _hmsInterstitial = null;
        _loadHMSInterstitial();
        if (onClosed != null) onClosed();
      } else {
        _loadHMSInterstitial();
        if (onClosed != null) onClosed();
      }
    }
  }

  /// Show Rewarded Ad
  static void showRewarded({
    required VoidCallback onReward,
    VoidCallback? onFailed,
    VoidCallback? onClosed,
  }) async {
    if (await isPremiumUser()) {
      if (onFailed != null) onFailed();
      return;
    }

    if (_isAdShowing) {
      if (onFailed != null) onFailed();
      return;
    }

    if (_useAdMob) {
      if (_admobRewarded != null) {
        _isAdShowing = true;
        final adToShow = _admobRewarded!;
        adToShow.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            _admobRewarded = null;
            _isAdShowing = false;
            _lastFullScreenAdDismissedTime = DateTime.now();
            _loadAdMobRewarded();
            if (onClosed != null) onClosed();
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            _admobRewarded = null;
            _isAdShowing = false;
            _lastFullScreenAdDismissedTime = DateTime.now();
            _loadAdMobRewarded();
            if (onClosed != null) onClosed();
          },
        );
        adToShow.show(
          onUserEarnedReward: (ad, reward) {
            onReward();
          },
        );
      } else {
        _loadAdMobRewarded();
        if (onFailed != null) onFailed();
      }
    } else {
      final isLoaded = (await _hmsRewarded?.isLoaded()) ?? false;
      if (_hmsRewarded != null && isLoaded) {
        _isAdShowing = true;
        final adToShow = _hmsRewarded!;
        adToShow.show();
        onReward();
        _isAdShowing = false;
        _lastFullScreenAdDismissedTime = DateTime.now();
        _hmsRewarded = null;
        _loadHMSRewarded();
        if (onClosed != null) onClosed();
      } else {
        _loadHMSRewarded();
        if (onFailed != null) onFailed();
      }
    }
  }

  /// Trigger AdMob Ad Inspector
  static void openAdInspector() {
    if (_useAdMob) {
      MobileAds.instance.openAdInspector((error) {
        if (error != null) {
          debugPrint('Ad Inspector error: ${error.message}');
        }
      });
    }
  }
}

class _AdLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (!AdService.isAdShowing) {
        AdService.setPausedTime(DateTime.now());
      }
    } else if (state == AppLifecycleState.resumed) {
      if (!AdService.isAdShowing) {
        AdService.showAppOpenAdOnResume();
      }
    }
  }
}
