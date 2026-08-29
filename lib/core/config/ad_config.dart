import 'dart:io';

class AdConfig {
  // ── AdMob App IDs ──
  static const String admobAppIdAndroid = 'ca-app-pub-1953373847953177~8399907720';
  static const String admobAppIdIos = 'ca-app-pub-1953373847953177~6009598435';

  // ── AdMob Android Ad Unit IDs ──
  static const String bannerAndroid = 'ca-app-pub-1953373847953177/7821323227';
  static const String interstitialAndroid = 'ca-app-pub-1953373847953177/7825192655';
  static const String nativeAndroid = 'ca-app-pub-1953373847953177/9563876238';
  static const String rewardedAndroid = 'ca-app-pub-1953373847953177/3190039575';
  static const String appOpenAndroid = 'ca-app-pub-1953373847953177/3882078216';

  // ── AdMob iOS Ad Unit IDs ──
  static const String bannerIos = 'ca-app-pub-1953373847953177/4249794201';
  static const String interstitialIos = 'ca-app-pub-1953373847953177/2896299603';
  static const String nativeIos = 'ca-app-pub-1953373847953177/9589750799';
  static const String rewardedIos = 'ca-app-pub-1953373847953177/3690506520';
  static const String appOpenIos = 'ca-app-pub-1953373847953177/8276669127';

  // ── Unity Ads Mediation Game IDs ──
  static const String unityGameIdAndroid = '800363871';
  static const String unityGameIdIos = '800363873';

  // ── Huawei Petal Ads Slots ──
  static const String huaweiPublisherId = '30090000039784937';
  static const String huaweiAppId = '118793613';
  static const String splashHuawei = 't75szlo7h3';
  static const String bannerHuawei = 'r7ug2hfvb8';
  static const String nativeHuawei = 'k2aacfmwrr';
  static const String interstitialHuawei = 'y2qahrtm7x';
  static const String rewardedHuawei = 'x65wzrws1x';

  // ── Target Audience & Content Rating ──
  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'MA';

  static String get bannerAdUnitId => Platform.isAndroid ? bannerAndroid : bannerIos;
  static String get interstitialAdUnitId => Platform.isAndroid ? interstitialAndroid : interstitialIos;
  static String get nativeAdUnitId => Platform.isAndroid ? nativeAndroid : nativeIos;
  static String get rewardedAdUnitId => Platform.isAndroid ? rewardedAndroid : rewardedIos;
  static String get appOpenAdUnitId => Platform.isAndroid ? appOpenAndroid : appOpenIos;
}
