class AppConfig {
  static const String appNameEn = 'Secret Codes & Device Info';
  static const String appNameAr = 'اكواد الهواتف و معلومات الجهاز';
  static const String packageName = 'com.roidnet.secretcodes.deviceinfo';

  static String get packageSuffix => packageName.replaceFirst('com.roidnet.', '');

  // Features flags
  static const bool supportsHuawei = false;
  static const bool isReligiousApp = false;

  // Firebase Firestore config
  static const String feedbackCollection = 'feedback';

  // Dynamic Links with automatic UTM Source tracking
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';

  // Branding & Contacts
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String developerName = 'RoidNet';
  // Syrian WhatsApp number: only inside the wa.me link behind the button,
  // never displayed as text in the UI.
  static const String whatsappNumber = '+963933025098';

  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appNameAr : appNameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات المخصصة.'
        : 'Hello, I am coming from ($appName) app and I want to inquire about custom app development services.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }

  static const String appStoreId = '6807771144';
  static String get appStoreUrl =>
      'https://apps.apple.com/us/app/secret-codes-device-info/id$appStoreId';
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';
}
