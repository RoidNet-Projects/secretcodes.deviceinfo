// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Secret Codes & Device Info';

  @override
  String get appTagline =>
      'Dialer codes reference and basic device information';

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
  String get themeMode => 'App Theme';

  @override
  String get themeModeSystem => 'System Default';

  @override
  String get themeModeLight => 'Light Mode';

  @override
  String get themeModeDark => 'Dark Mode';

  @override
  String get chooseTheme => 'Choose App Theme';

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
    return 'Browse dialer codes, simple device tests, and basic device information for Android, iPhone, and Huawei: $appName\n$storeLink';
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
  String get brandOppo => 'Oppo';

  @override
  String get brandVivo => 'Vivo';

  @override
  String get brandRealme => 'Realme';

  @override
  String get brandBbk => 'OnePlus / BBK';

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
  String get riskSafe => 'Safe';

  @override
  String get riskMedium => 'Moderate';

  @override
  String get riskCritical => 'Critical Risk';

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
      'This app is a reference list of dialer codes published by manufacturers and carriers, plus basic device information Android provides. Codes differ by brand, model, Android version and carrier, and some may not work on your device. The app does not unlock features, change system settings, or modify your phone. Use caution with high-risk codes that can erase data.';

  @override
  String get agreeAndContinue => 'I Understand & Agree';

  @override
  String get batteryCalculatorTitle => 'Battery Capacity Calculator';

  @override
  String get batteryCalculatorDesc =>
      'Estimate the capacity ratio by comparing the actual capacity you enter with the original design capacity. This is a manual calculation, not a measurement.';

  @override
  String get currentCapacity => 'Actual Current Capacity (mAh)';

  @override
  String get designCapacity => 'Original Design Capacity (mAh)';

  @override
  String get cycleCount => 'Full Charge Cycles';

  @override
  String get calculatedSoH => 'Battery State of Health (SoH)';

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
      'Codes typed into some manufacturers\' calculator apps to open built-in test screens on supported models.';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get shareSubject => 'Secret Codes & Phone Diagnostics App';

  @override
  String get shareText =>
      'Browse dialer codes, simple device tests, and basic device information for Android, iPhone, and Huawei phones: https://play.google.com/store/apps/details?id=com.roidnet.secretcodes.deviceinfo';

  @override
  String get iqraAcademy => 'Iqra Academy';

  @override
  String get antiSpyAuditTitle => 'Call Forwarding Check';

  @override
  String get antiSpyAuditDesc =>
      'Dial carrier codes to check call forwarding status on your SIM. Results come from your carrier.';

  @override
  String get screenBurnFixerTitle => 'Screen Color Patterns';

  @override
  String get screenBurnFixerDesc =>
      'Full-screen color patterns you can view to inspect your display. This does not repair pixels or screen burn-in.';

  @override
  String get networkPingTitle => 'Gaming & DNS Latency Ping';

  @override
  String get networkPingDesc =>
      'Measure response time to Cloudflare, Google DNS, and other servers.';

  @override
  String get systemShortcutsTitle => 'System Settings Shortcuts';

  @override
  String get systemShortcutsDesc =>
      'Shortcuts to system settings screens and developer options on Android and iOS.';

  @override
  String get cancelAllDiverts => 'Cancel All Forwardings (##002#)';

  @override
  String get runSweep => 'Show Check Codes';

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

  @override
  String coresCount(int count) {
    return '$count Cores';
  }

  @override
  String percentLost(String percent) {
    return '$percent% lost';
  }

  @override
  String get inputTelemetryValues => 'Input Telemetry Values';

  @override
  String get vibratorNotSupported =>
      'Vibrator not supported or available on this device';

  @override
  String get testMotorPulse => 'Test motor pulse and haptic engine';

  @override
  String get test => 'Test';

  @override
  String get testing => 'Testing...';

  @override
  String get testStereoSound => 'Test stereo sound & frequency';

  @override
  String get playTone => 'Play Tone';

  @override
  String get stop => 'Stop';

  @override
  String get touchScreenPrompt => 'Touch screen with multiple fingers';

  @override
  String get resetMaxCount => 'Reset Max Count';

  @override
  String get activeFingers => 'Active Fingers';

  @override
  String get maxDetected => 'Max Detected';

  @override
  String get securitySweepCompleted =>
      'Check codes shown. Dial them to see your carrier\'s forwarding status.';

  @override
  String get markChecked => 'Mark Checked';

  @override
  String get dialQuery => 'Dial Query';

  @override
  String get commandCopied => 'Command copied to clipboard!';

  @override
  String get copyAdbCommand => 'Copy ADB Command';

  @override
  String get clear => 'Clear';

  @override
  String get delete => 'Delete';

  @override
  String get pureRed => 'Pure Red';

  @override
  String get pureGreen => 'Pure Green';

  @override
  String get pureBlue => 'Pure Blue';

  @override
  String get pureWhite => 'Pure White';

  @override
  String get pureBlack => 'Pure Black';

  @override
  String get pureYellow => 'Pure Yellow';

  @override
  String get pureCyan => 'Pure Cyan';

  @override
  String get pureMagenta => 'Pure Magenta';

  @override
  String get neutralGray50 => '50% Neutral Gray';

  @override
  String get darkGray25 => '25% Dark Gray';

  @override
  String get lightGray75 => '75% Light Gray';

  @override
  String get gridPattern => 'Alignment Grid Pattern';

  @override
  String get checkerboardPattern => 'Contrast Checkerboard';

  @override
  String get gradientPattern => 'RGB Dynamic Gradients';

  @override
  String get colorBarsPattern => 'SMPTE Color Bars';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get pauseAutoCycle => 'Pause Auto-Cycle';

  @override
  String get startAutoCycle => 'Start Auto-Cycle';

  @override
  String get togglePatterns => 'Toggle Patterns';

  @override
  String get tapAnywhereToStop => 'Tap anywhere to stop';

  @override
  String get startPixelRefreshSession => 'Start Pixel Refresh Session';

  @override
  String get selectSessionDuration => 'Select Session Duration';

  @override
  String get minuteShort => 'min';

  @override
  String get recommendedUsage => 'Recommended Usage';

  @override
  String get screenFixTip1 =>
      'Set screen brightness to 80-100% during the session.';

  @override
  String get screenFixTip2 =>
      'Keep phone in cool room temperature to avoid excessive thermal buildup.';

  @override
  String get screenFixTip3 =>
      'Stop if the device feels hot. Patterns only display colors; they do not repair the screen.';

  @override
  String get averageNetworkPing => 'Average Network Ping';

  @override
  String get pingEndpoints => 'Ping Target Endpoints';

  @override
  String get testLatencyAgain => 'Test Latency Again';

  @override
  String get pingOffline => 'Offline';

  @override
  String get pingUltraFast => 'Ultra Fast (Gaming) ⚡';

  @override
  String get pingGood => 'Good & Stable';

  @override
  String get pingModerate => 'Moderate';

  @override
  String get pingHigh => 'High Latency';

  @override
  String get antiSpyShort => 'Forwarding Check';

  @override
  String get callDivertsShort => 'Call Diverts';

  @override
  String get networkPingShort => 'Network Ping';

  @override
  String get dnsLatencyShort => 'DNS & Latency';

  @override
  String get multiTouchDiagTitle => 'Multi-Touch Diagnostic';

  @override
  String get multiTouchDiagDesc =>
      'Test multi-finger touch responsiveness, pointer accuracy, and max simultaneous touch count.';

  @override
  String get dangerZoneDesc =>
      'Review high-risk factory format, modem dump and reset codes safely.';

  @override
  String get deviceCodes => 'Device Codes';

  @override
  String get hardwareSpecs => 'Device Specs';

  @override
  String get sharedViaApp => 'Shared via Secret Codes & Device Info app';

  @override
  String get unlockDangerZoneTitle => 'Show High-Risk Codes';

  @override
  String get unlockDangerZoneDesc =>
      'Would you like to watch a short video ad to view the high-risk codes in this session?';

  @override
  String get watchVideoNow => 'Watch Video Now';
}
