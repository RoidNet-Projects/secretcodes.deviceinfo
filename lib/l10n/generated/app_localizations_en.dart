// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Secret Codes & Mobile Hacks';

  @override
  String get appTagline =>
      'Interactive Diagnostics & Engineering Codes Encyclopedia';

  @override
  String get home => 'Home';

  @override
  String get codes => 'Secret Codes';

  @override
  String get dialer => 'Dialer Simulator';

  @override
  String get deviceInfo => 'Device Specs';

  @override
  String get diagnostics => 'Diagnostics Hub';

  @override
  String get settings => 'Settings';

  @override
  String get generalSettings => 'General Settings';

  @override
  String get appLanguage => 'App Language';

  @override
  String get supportAndInteraction => 'Support & Interaction';

  @override
  String get rateApp => 'Rate App on Store';

  @override
  String get feedbackOrComplaint => 'Send Feedback or Suggestion';

  @override
  String get shareAppWithFriends => 'Share App with Friends';

  @override
  String get otherRecommendedApps => 'Our Other Apps';

  @override
  String get ourAppsChannel => 'Official WhatsApp Channel';

  @override
  String get legal => 'Legal & Terms';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfUse => 'Terms of Service';

  @override
  String get privacySettings => 'Privacy & Consent Settings';

  @override
  String get developedByRoidNet => 'Developed by RoidNet';

  @override
  String get requestCustomAppDescription =>
      'Order custom mobile apps, AI tools, or utility software tailored to your business needs.';

  @override
  String get contactUsOnWhatsApp => 'Contact Us on WhatsApp';

  @override
  String versionInfo(String version) {
    return 'Version $version';
  }

  @override
  String get adInspectorOpening => 'Opening Ad Inspector...';

  @override
  String get didYouLikeApp => 'Do you like the app?';

  @override
  String get ratingDialogSubtitle =>
      'Your feedback helps us continuously improve and add more secret codes!';

  @override
  String get yesILikeIt => 'Yes, I like it! ⭐';

  @override
  String get noIDidNotLikeIt => 'I have suggestions / feedback';

  @override
  String shareMessage(String appName, String storeLink) {
    return 'Explore secret codes, diagnostic tools, and live hardware details for Android, iPhone, and Huawei: $appName\n$storeLink';
  }

  @override
  String get submitFeedback => 'Send Feedback';

  @override
  String get feedbackHint =>
      'Write your comments, suggestions, or report missing codes...';

  @override
  String get feedbackSubmitted => 'Thank you! Your feedback has been sent.';

  @override
  String get cancel => 'Cancel';

  @override
  String get send => 'Send';

  @override
  String get searchHint => 'Search by code (*#0*#), brand, or feature...';

  @override
  String get filterAll => 'All';

  @override
  String exploreBrandCodes(String brand) {
    return 'Explore $brand Secret Codes';
  }

  @override
  String get detectedDevice => 'Detected Device';

  @override
  String get hardwareModel => 'Model & OS';

  @override
  String get battery => 'Battery';

  @override
  String get batteryHealth => 'Health';

  @override
  String get ramUsage => 'RAM Memory';

  @override
  String get cpuCores => 'CPU Cores';

  @override
  String get network => 'Network';

  @override
  String get display => 'Display';

  @override
  String get storage => 'Storage';

  @override
  String get system => 'System';

  @override
  String get brandUniversal => 'Universal (All Android)';

  @override
  String get brandSamsung => 'Samsung';

  @override
  String get brandXiaomi => 'Xiaomi / Redmi';

  @override
  String get brandHuawei => 'Huawei / Honor';

  @override
  String get brandBbk => 'Oppo / Realme / Vivo';

  @override
  String get brandApple => 'Apple iPhone (iOS)';

  @override
  String get brandSony => 'Sony Xperia';

  @override
  String get brandAsus => 'ASUS (Calculator)';

  @override
  String get brandGoogle => 'Google Pixel';

  @override
  String get brandMotorola => 'Motorola';

  @override
  String get brandNokia => 'Nokia';

  @override
  String get catHardware => 'Hardware & Testing';

  @override
  String get catBattery => 'Battery & Power';

  @override
  String get catNetwork => 'Network & RF Telemetry';

  @override
  String get catCalls => 'Call Diverting & SIM';

  @override
  String get catSystem => 'System & Firmware';

  @override
  String get catPerformance => 'Performance & Cache';

  @override
  String get catDestructive => 'Danger Zone (Reset/Wipe)';

  @override
  String get riskSafe => 'Safe (Read-only)';

  @override
  String get riskMedium => 'Medium (Settings/Diagnostics)';

  @override
  String get riskCritical => 'Critical (Data Wipe/Firmware)';

  @override
  String get callCode => 'Dial Code';

  @override
  String get copyCode => 'Copy Code';

  @override
  String codeCopied(String code) {
    return 'Code copied to clipboard: $code';
  }

  @override
  String get favoriteAdded => 'Added to bookmarks';

  @override
  String get favoriteRemoved => 'Removed from bookmarks';

  @override
  String get onlyFavorites => 'Bookmarks Only';

  @override
  String showingCodesCount(int count) {
    return 'Showing $count secret codes';
  }

  @override
  String get noCodesFound => 'No matching secret codes found';

  @override
  String get dangerWarningTitle => 'High-Risk Code Warning ⚠️';

  @override
  String get dangerWarningMessage =>
      'This code may execute sensitive actions or erase data on your device. Do you want to proceed with copying or dialing this code?';

  @override
  String get proceedAnyway => 'Proceed Anyway';

  @override
  String get ok => 'OK';

  @override
  String get disclaimerTitle => 'Safety & Usage Disclaimer';

  @override
  String get disclaimerBody =>
      'Secret codes (MMI/USSD/Broadcast) access internal device engineering menus. Some codes are manufacturer-specific and may behave differently across Android versions. Use caution with diagnostic and destructive commands. The developer is not responsible for any accidental changes or data loss.';

  @override
  String get agreeAndContinue => 'I Understand & Agree';

  @override
  String get batteryCalculatorTitle => 'Battery Health (SoH) Calculator';

  @override
  String get batteryCalculatorDesc =>
      'Calculate battery chemistry State of Health using telemetry values (MF_05 & MF_06) extracted from diagnostic codes.';

  @override
  String get currentCapacity => 'Actual Current Capacity (MF_05 in mAh)';

  @override
  String get designCapacity => 'Original Design Capacity (MF_06 in mAh)';

  @override
  String get cycleCount => 'Full Charge Cycles (MF_02)';

  @override
  String get calculatedSoH => 'Calculated State of Health (SoH)';

  @override
  String get sohExcellent => 'Excellent Condition';

  @override
  String get sohGood => 'Good Condition';

  @override
  String get sohDegraded => 'Service Recommended';

  @override
  String get screenTestTitle => 'Display & Dead Pixel Tester';

  @override
  String get screenTestDesc =>
      'Fullscreen multi-color inspection to detect stuck pixels, OLED burn-in, and color tinting.';

  @override
  String get tapToCycleColors =>
      'Tap anywhere to cycle colors. Long press to exit.';

  @override
  String get hardwareTestTitle => 'Sensors & Hardware Test';

  @override
  String get hardwareTestDesc =>
      'Test vibration motors, audio playback frequencies, and touch response.';

  @override
  String get testVibration => 'Test Vibration Motor';

  @override
  String get testAudio => 'Test Audio Speaker Tone';

  @override
  String get testTouch => 'Test Touchscreen Multi-Touch';

  @override
  String get protocolsGuideTitle => 'Protocol Architecture Guide';

  @override
  String get protoMmiDesc =>
      'Man-Machine Interface codes executed locally by modem firmware without network data.';

  @override
  String get protoUssdDesc =>
      'Supplementary service requests routed to carrier servers (HLR/HSS) via signaling channels.';

  @override
  String get protoBroadcastDesc =>
      'Android system broadcast intents that trigger internal hidden engineering diagnostic activities.';

  @override
  String get protoCalcDesc =>
      'Codes typed into official OEM calculator apps to unlock hidden test modes.';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get shareSubject => 'Secret Codes & Phone Diagnostics App';

  @override
  String get shareText =>
      'Explore secret codes, diagnostic tools, and live hardware details for Android, iPhone, and Huawei phones: https://play.google.com/store/apps/details?id=com.roidnet.secretcodes.deviceinfo';

  @override
  String get iqraAcademy => 'Iqra Academy';

  @override
  String get antiSpyAuditTitle => 'Anti-Spy & Call Security Audit';

  @override
  String get antiSpyAuditDesc =>
      'Check active call, SMS, and data forwarding numbers on your SIM and cancel unauthorized redirects.';

  @override
  String get screenBurnFixerTitle => 'Screen Burn-in & Pixel Restorer';

  @override
  String get screenBurnFixerDesc =>
      'High-frequency RGB and dynamic noise cycling to revitalize stuck pixels and alleviate OLED/LCD burn-in.';

  @override
  String get networkPingTitle => 'Gaming & DNS Latency Ping';

  @override
  String get networkPingDesc =>
      'Real-time latency and packet jitter testing for Cloudflare, Google DNS, and gaming servers.';

  @override
  String get systemShortcutsTitle => 'Hidden Settings & Power Hacks';

  @override
  String get systemShortcutsDesc =>
      'Direct shortcuts to hidden OS menus, developer tools, and platform power hacks for Android and iOS.';

  @override
  String get cancelAllDiverts => 'Cancel All Forwardings (##002#)';

  @override
  String get runSweep => 'Run Security Sweep';

  @override
  String get startRestoration => 'Start Pixel Refresh';

  @override
  String get stopRestoration => 'Stop Refresh';

  @override
  String get pingNow => 'Test Ping Latency';

  @override
  String get androidSpecific => 'Android Feature';

  @override
  String get iosSpecific => 'iOS Feature';

  @override
  String get supportedBrands => 'Phone Brands & Manufacturers';

  @override
  String get viewAll => 'View All';

  @override
  String get fullDeviceSpecs => 'Full Device Specs';

  @override
  String get myPhoneCodes => 'My Phone Codes';
}
