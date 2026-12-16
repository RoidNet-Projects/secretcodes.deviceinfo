import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Secret Codes & Device Info'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Dialer codes reference and basic device information'**
  String get appTagline;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @codes.
  ///
  /// In en, this message translates to:
  /// **'Secret Codes'**
  String get codes;

  /// No description provided for @dialer.
  ///
  /// In en, this message translates to:
  /// **'Dialer Simulator'**
  String get dialer;

  /// No description provided for @deviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Device Specs'**
  String get deviceInfo;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics Hub'**
  String get diagnostics;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @generalSettings.
  ///
  /// In en, this message translates to:
  /// **'General Settings'**
  String get generalSettings;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get themeMode;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get themeModeDark;

  /// No description provided for @chooseTheme.
  ///
  /// In en, this message translates to:
  /// **'Choose App Theme'**
  String get chooseTheme;

  /// No description provided for @supportAndInteraction.
  ///
  /// In en, this message translates to:
  /// **'Support & Interaction'**
  String get supportAndInteraction;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App on Store'**
  String get rateApp;

  /// No description provided for @feedbackOrComplaint.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback or Suggestion'**
  String get feedbackOrComplaint;

  /// No description provided for @shareAppWithFriends.
  ///
  /// In en, this message translates to:
  /// **'Share App with Friends'**
  String get shareAppWithFriends;

  /// No description provided for @otherRecommendedApps.
  ///
  /// In en, this message translates to:
  /// **'Our Other Apps'**
  String get otherRecommendedApps;

  /// No description provided for @ourAppsChannel.
  ///
  /// In en, this message translates to:
  /// **'Official WhatsApp Channel'**
  String get ourAppsChannel;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal & Terms'**
  String get legal;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfUse;

  /// No description provided for @privacySettings.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Consent Settings'**
  String get privacySettings;

  /// No description provided for @developedByRoidNet.
  ///
  /// In en, this message translates to:
  /// **'Developed by RoidNet'**
  String get developedByRoidNet;

  /// No description provided for @requestCustomAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Order custom mobile apps, AI tools, or utility software tailored to your business needs.'**
  String get requestCustomAppDescription;

  /// No description provided for @contactUsOnWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Contact Us on WhatsApp'**
  String get contactUsOnWhatsApp;

  /// No description provided for @versionInfo.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionInfo(String version);

  /// No description provided for @adInspectorOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening Ad Inspector...'**
  String get adInspectorOpening;

  /// No description provided for @didYouLikeApp.
  ///
  /// In en, this message translates to:
  /// **'Do you like the app?'**
  String get didYouLikeApp;

  /// No description provided for @ratingDialogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your feedback helps us continuously improve and add more secret codes!'**
  String get ratingDialogSubtitle;

  /// No description provided for @yesILikeIt.
  ///
  /// In en, this message translates to:
  /// **'Yes, I like it! ⭐'**
  String get yesILikeIt;

  /// No description provided for @noIDidNotLikeIt.
  ///
  /// In en, this message translates to:
  /// **'I have suggestions / feedback'**
  String get noIDidNotLikeIt;

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'Browse dialer codes, simple device tests, and basic device information for Android, iPhone, and Huawei: {appName}\n{storeLink}'**
  String shareMessage(String appName, String storeLink);

  /// No description provided for @submitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get submitFeedback;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Write your comments, suggestions, or report missing codes...'**
  String get feedbackHint;

  /// No description provided for @feedbackSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your feedback has been sent.'**
  String get feedbackSubmitted;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by code (*#0*#), brand, or feature...'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @exploreBrandCodes.
  ///
  /// In en, this message translates to:
  /// **'Explore {brand} Secret Codes'**
  String exploreBrandCodes(String brand);

  /// No description provided for @detectedDevice.
  ///
  /// In en, this message translates to:
  /// **'Detected Device'**
  String get detectedDevice;

  /// No description provided for @hardwareModel.
  ///
  /// In en, this message translates to:
  /// **'Model & OS'**
  String get hardwareModel;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get battery;

  /// No description provided for @batteryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get batteryHealth;

  /// No description provided for @ramUsage.
  ///
  /// In en, this message translates to:
  /// **'RAM Memory'**
  String get ramUsage;

  /// No description provided for @cpuCores.
  ///
  /// In en, this message translates to:
  /// **'CPU Cores'**
  String get cpuCores;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @display.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get display;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @brandUniversal.
  ///
  /// In en, this message translates to:
  /// **'Universal (All Android)'**
  String get brandUniversal;

  /// No description provided for @brandSamsung.
  ///
  /// In en, this message translates to:
  /// **'Samsung'**
  String get brandSamsung;

  /// No description provided for @brandXiaomi.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi / Redmi'**
  String get brandXiaomi;

  /// No description provided for @brandHuawei.
  ///
  /// In en, this message translates to:
  /// **'Huawei / Honor'**
  String get brandHuawei;

  /// No description provided for @brandOppo.
  ///
  /// In en, this message translates to:
  /// **'Oppo'**
  String get brandOppo;

  /// No description provided for @brandVivo.
  ///
  /// In en, this message translates to:
  /// **'Vivo'**
  String get brandVivo;

  /// No description provided for @brandRealme.
  ///
  /// In en, this message translates to:
  /// **'Realme'**
  String get brandRealme;

  /// No description provided for @brandBbk.
  ///
  /// In en, this message translates to:
  /// **'OnePlus / BBK'**
  String get brandBbk;

  /// No description provided for @brandApple.
  ///
  /// In en, this message translates to:
  /// **'Apple iPhone (iOS)'**
  String get brandApple;

  /// No description provided for @brandSony.
  ///
  /// In en, this message translates to:
  /// **'Sony Xperia'**
  String get brandSony;

  /// No description provided for @brandAsus.
  ///
  /// In en, this message translates to:
  /// **'ASUS (Calculator)'**
  String get brandAsus;

  /// No description provided for @brandGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Pixel'**
  String get brandGoogle;

  /// No description provided for @brandMotorola.
  ///
  /// In en, this message translates to:
  /// **'Motorola'**
  String get brandMotorola;

  /// No description provided for @brandNokia.
  ///
  /// In en, this message translates to:
  /// **'Nokia'**
  String get brandNokia;

  /// No description provided for @catHardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware & Testing'**
  String get catHardware;

  /// No description provided for @catBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery & Power'**
  String get catBattery;

  /// No description provided for @catNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network & RF Telemetry'**
  String get catNetwork;

  /// No description provided for @catCalls.
  ///
  /// In en, this message translates to:
  /// **'Call Diverting & SIM'**
  String get catCalls;

  /// No description provided for @catSystem.
  ///
  /// In en, this message translates to:
  /// **'System & Firmware'**
  String get catSystem;

  /// No description provided for @catPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance & Cache'**
  String get catPerformance;

  /// No description provided for @catDestructive.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone (Reset/Wipe)'**
  String get catDestructive;

  /// No description provided for @riskSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get riskSafe;

  /// No description provided for @riskMedium.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get riskMedium;

  /// No description provided for @riskCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical Risk'**
  String get riskCritical;

  /// No description provided for @callCode.
  ///
  /// In en, this message translates to:
  /// **'Dial Code'**
  String get callCode;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied to clipboard: {code}'**
  String codeCopied(String code);

  /// No description provided for @favoriteAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to bookmarks'**
  String get favoriteAdded;

  /// No description provided for @favoriteRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from bookmarks'**
  String get favoriteRemoved;

  /// No description provided for @onlyFavorites.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks Only'**
  String get onlyFavorites;

  /// No description provided for @showingCodesCount.
  ///
  /// In en, this message translates to:
  /// **'Showing {count} secret codes'**
  String showingCodesCount(int count);

  /// No description provided for @noCodesFound.
  ///
  /// In en, this message translates to:
  /// **'No matching secret codes found'**
  String get noCodesFound;

  /// No description provided for @dangerWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'High-Risk Code Warning ⚠️'**
  String get dangerWarningTitle;

  /// No description provided for @dangerWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'This code may execute sensitive actions or erase data on your device. Do you want to proceed with copying or dialing this code?'**
  String get dangerWarningMessage;

  /// No description provided for @proceedAnyway.
  ///
  /// In en, this message translates to:
  /// **'Proceed Anyway'**
  String get proceedAnyway;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @disclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety & Usage Disclaimer'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'This app is a reference list of dialer codes published by manufacturers and carriers, plus basic device information Android provides. Codes differ by brand, model, Android version and carrier, and some may not work on your device. The app does not unlock features, change system settings, or modify your phone. Use caution with high-risk codes that can erase data.'**
  String get disclaimerBody;

  /// No description provided for @agreeAndContinue.
  ///
  /// In en, this message translates to:
  /// **'I Understand & Agree'**
  String get agreeAndContinue;

  /// No description provided for @batteryCalculatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery Capacity Calculator'**
  String get batteryCalculatorTitle;

  /// No description provided for @batteryCalculatorDesc.
  ///
  /// In en, this message translates to:
  /// **'Estimate the capacity ratio by comparing the actual capacity you enter with the original design capacity. This is a manual calculation, not a measurement.'**
  String get batteryCalculatorDesc;

  /// No description provided for @currentCapacity.
  ///
  /// In en, this message translates to:
  /// **'Actual Current Capacity (mAh)'**
  String get currentCapacity;

  /// No description provided for @designCapacity.
  ///
  /// In en, this message translates to:
  /// **'Original Design Capacity (mAh)'**
  String get designCapacity;

  /// No description provided for @cycleCount.
  ///
  /// In en, this message translates to:
  /// **'Full Charge Cycles'**
  String get cycleCount;

  /// No description provided for @calculatedSoH.
  ///
  /// In en, this message translates to:
  /// **'Battery State of Health (SoH)'**
  String get calculatedSoH;

  /// No description provided for @sohExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent Condition'**
  String get sohExcellent;

  /// No description provided for @sohGood.
  ///
  /// In en, this message translates to:
  /// **'Good Condition'**
  String get sohGood;

  /// No description provided for @sohDegraded.
  ///
  /// In en, this message translates to:
  /// **'Service Recommended'**
  String get sohDegraded;

  /// No description provided for @screenTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Display & Dead Pixel Tester'**
  String get screenTestTitle;

  /// No description provided for @screenTestDesc.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen multi-color inspection to detect stuck pixels, OLED burn-in, and color tinting.'**
  String get screenTestDesc;

  /// No description provided for @tapToCycleColors.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to cycle colors. Long press to exit.'**
  String get tapToCycleColors;

  /// No description provided for @hardwareTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Sensors & Hardware Test'**
  String get hardwareTestTitle;

  /// No description provided for @hardwareTestDesc.
  ///
  /// In en, this message translates to:
  /// **'Test vibration motors, audio playback frequencies, and touch response.'**
  String get hardwareTestDesc;

  /// No description provided for @testVibration.
  ///
  /// In en, this message translates to:
  /// **'Test Vibration Motor'**
  String get testVibration;

  /// No description provided for @testAudio.
  ///
  /// In en, this message translates to:
  /// **'Test Audio Speaker Tone'**
  String get testAudio;

  /// No description provided for @testTouch.
  ///
  /// In en, this message translates to:
  /// **'Test Touchscreen Multi-Touch'**
  String get testTouch;

  /// No description provided for @protocolsGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Protocol Architecture Guide'**
  String get protocolsGuideTitle;

  /// No description provided for @protoMmiDesc.
  ///
  /// In en, this message translates to:
  /// **'Man-Machine Interface codes executed locally by modem firmware without network data.'**
  String get protoMmiDesc;

  /// No description provided for @protoUssdDesc.
  ///
  /// In en, this message translates to:
  /// **'Supplementary service requests routed to carrier servers (HLR/HSS) via signaling channels.'**
  String get protoUssdDesc;

  /// No description provided for @protoBroadcastDesc.
  ///
  /// In en, this message translates to:
  /// **'Android system broadcast intents that trigger internal hidden engineering diagnostic activities.'**
  String get protoBroadcastDesc;

  /// No description provided for @protoCalcDesc.
  ///
  /// In en, this message translates to:
  /// **'Codes typed into some manufacturers' calculator apps to open built-in test screens on supported models.'**
  String get protoCalcDesc;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @shareSubject.
  ///
  /// In en, this message translates to:
  /// **'Secret Codes & Phone Diagnostics App'**
  String get shareSubject;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Browse dialer codes, simple device tests, and basic device information for Android, iPhone, and Huawei phones: https://play.google.com/store/apps/details?id=com.roidnet.secretcodes.deviceinfo'**
  String get shareText;

  /// No description provided for @iqraAcademy.
  ///
  /// In en, this message translates to:
  /// **'Iqra Academy'**
  String get iqraAcademy;

  /// No description provided for @antiSpyAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Call Forwarding Check'**
  String get antiSpyAuditTitle;

  /// No description provided for @antiSpyAuditDesc.
  ///
  /// In en, this message translates to:
  /// **'Dial carrier codes to check call forwarding status on your SIM. Results come from your carrier.'**
  String get antiSpyAuditDesc;

  /// No description provided for @screenBurnFixerTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen Color Patterns'**
  String get screenBurnFixerTitle;

  /// No description provided for @screenBurnFixerDesc.
  ///
  /// In en, this message translates to:
  /// **'Full-screen color patterns you can view to inspect your display. This does not repair pixels or screen burn-in.'**
  String get screenBurnFixerDesc;

  /// No description provided for @networkPingTitle.
  ///
  /// In en, this message translates to:
  /// **'Gaming & DNS Latency Ping'**
  String get networkPingTitle;

  /// No description provided for @networkPingDesc.
  ///
  /// In en, this message translates to:
  /// **'Measure response time to Cloudflare, Google DNS, and other servers.'**
  String get networkPingDesc;

  /// No description provided for @systemShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'System Settings Shortcuts'**
  String get systemShortcutsTitle;

  /// No description provided for @systemShortcutsDesc.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts to system settings screens and developer options on Android and iOS.'**
  String get systemShortcutsDesc;

  /// No description provided for @cancelAllDiverts.
  ///
  /// In en, this message translates to:
  /// **'Cancel All Forwardings (##002#)'**
  String get cancelAllDiverts;

  /// No description provided for @runSweep.
  ///
  /// In en, this message translates to:
  /// **'Show Check Codes'**
  String get runSweep;

  /// No description provided for @startRestoration.
  ///
  /// In en, this message translates to:
  /// **'Start Pixel Refresh'**
  String get startRestoration;

  /// No description provided for @stopRestoration.
  ///
  /// In en, this message translates to:
  /// **'Stop Refresh'**
  String get stopRestoration;

  /// No description provided for @pingNow.
  ///
  /// In en, this message translates to:
  /// **'Test Ping Latency'**
  String get pingNow;

  /// No description provided for @androidSpecific.
  ///
  /// In en, this message translates to:
  /// **'Android Feature'**
  String get androidSpecific;

  /// No description provided for @iosSpecific.
  ///
  /// In en, this message translates to:
  /// **'iOS Feature'**
  String get iosSpecific;

  /// No description provided for @supportedBrands.
  ///
  /// In en, this message translates to:
  /// **'Phone Brands & Manufacturers'**
  String get supportedBrands;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @fullDeviceSpecs.
  ///
  /// In en, this message translates to:
  /// **'Full Device Specs'**
  String get fullDeviceSpecs;

  /// No description provided for @myPhoneCodes.
  ///
  /// In en, this message translates to:
  /// **'My Phone Codes'**
  String get myPhoneCodes;

  /// No description provided for @coresCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Cores'**
  String coresCount(int count);

  /// No description provided for @percentLost.
  ///
  /// In en, this message translates to:
  /// **'{percent}% lost'**
  String percentLost(String percent);

  /// No description provided for @inputTelemetryValues.
  ///
  /// In en, this message translates to:
  /// **'Input Telemetry Values'**
  String get inputTelemetryValues;

  /// No description provided for @vibratorNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Vibrator not supported or available on this device'**
  String get vibratorNotSupported;

  /// No description provided for @testMotorPulse.
  ///
  /// In en, this message translates to:
  /// **'Test motor pulse and haptic engine'**
  String get testMotorPulse;

  /// No description provided for @test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get test;

  /// No description provided for @testing.
  ///
  /// In en, this message translates to:
  /// **'Testing...'**
  String get testing;

  /// No description provided for @testStereoSound.
  ///
  /// In en, this message translates to:
  /// **'Test stereo sound & frequency'**
  String get testStereoSound;

  /// No description provided for @playTone.
  ///
  /// In en, this message translates to:
  /// **'Play Tone'**
  String get playTone;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @touchScreenPrompt.
  ///
  /// In en, this message translates to:
  /// **'Touch screen with multiple fingers'**
  String get touchScreenPrompt;

  /// No description provided for @resetMaxCount.
  ///
  /// In en, this message translates to:
  /// **'Reset Max Count'**
  String get resetMaxCount;

  /// No description provided for @activeFingers.
  ///
  /// In en, this message translates to:
  /// **'Active Fingers'**
  String get activeFingers;

  /// No description provided for @maxDetected.
  ///
  /// In en, this message translates to:
  /// **'Max Detected'**
  String get maxDetected;

  /// No description provided for @securitySweepCompleted.
  ///
  /// In en, this message translates to:
  /// **'Check codes shown. Dial them to see your carrier's forwarding status.'**
  String get securitySweepCompleted;

  /// No description provided for @markChecked.
  ///
  /// In en, this message translates to:
  /// **'Mark Checked'**
  String get markChecked;

  /// No description provided for @dialQuery.
  ///
  /// In en, this message translates to:
  /// **'Dial Query'**
  String get dialQuery;

  /// No description provided for @commandCopied.
  ///
  /// In en, this message translates to:
  /// **'Command copied to clipboard!'**
  String get commandCopied;

  /// No description provided for @copyAdbCommand.
  ///
  /// In en, this message translates to:
  /// **'Copy ADB Command'**
  String get copyAdbCommand;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @pureRed.
  ///
  /// In en, this message translates to:
  /// **'Pure Red'**
  String get pureRed;

  /// No description provided for @pureGreen.
  ///
  /// In en, this message translates to:
  /// **'Pure Green'**
  String get pureGreen;

  /// No description provided for @pureBlue.
  ///
  /// In en, this message translates to:
  /// **'Pure Blue'**
  String get pureBlue;

  /// No description provided for @pureWhite.
  ///
  /// In en, this message translates to:
  /// **'Pure White'**
  String get pureWhite;

  /// No description provided for @pureBlack.
  ///
  /// In en, this message translates to:
  /// **'Pure Black'**
  String get pureBlack;

  /// No description provided for @pureYellow.
  ///
  /// In en, this message translates to:
  /// **'Pure Yellow'**
  String get pureYellow;

  /// No description provided for @pureCyan.
  ///
  /// In en, this message translates to:
  /// **'Pure Cyan'**
  String get pureCyan;

  /// No description provided for @pureMagenta.
  ///
  /// In en, this message translates to:
  /// **'Pure Magenta'**
  String get pureMagenta;

  /// No description provided for @neutralGray50.
  ///
  /// In en, this message translates to:
  /// **'50% Neutral Gray'**
  String get neutralGray50;

  /// No description provided for @darkGray25.
  ///
  /// In en, this message translates to:
  /// **'25% Dark Gray'**
  String get darkGray25;

  /// No description provided for @lightGray75.
  ///
  /// In en, this message translates to:
  /// **'75% Light Gray'**
  String get lightGray75;

  /// No description provided for @gridPattern.
  ///
  /// In en, this message translates to:
  /// **'Alignment Grid Pattern'**
  String get gridPattern;

  /// No description provided for @checkerboardPattern.
  ///
  /// In en, this message translates to:
  /// **'Contrast Checkerboard'**
  String get checkerboardPattern;

  /// No description provided for @gradientPattern.
  ///
  /// In en, this message translates to:
  /// **'RGB Dynamic Gradients'**
  String get gradientPattern;

  /// No description provided for @colorBarsPattern.
  ///
  /// In en, this message translates to:
  /// **'SMPTE Color Bars'**
  String get colorBarsPattern;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @pauseAutoCycle.
  ///
  /// In en, this message translates to:
  /// **'Pause Auto-Cycle'**
  String get pauseAutoCycle;

  /// No description provided for @startAutoCycle.
  ///
  /// In en, this message translates to:
  /// **'Start Auto-Cycle'**
  String get startAutoCycle;

  /// No description provided for @togglePatterns.
  ///
  /// In en, this message translates to:
  /// **'Toggle Patterns'**
  String get togglePatterns;

  /// No description provided for @tapAnywhereToStop.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to stop'**
  String get tapAnywhereToStop;

  /// No description provided for @startPixelRefreshSession.
  ///
  /// In en, this message translates to:
  /// **'Start Pixel Refresh Session'**
  String get startPixelRefreshSession;

  /// No description provided for @selectSessionDuration.
  ///
  /// In en, this message translates to:
  /// **'Select Session Duration'**
  String get selectSessionDuration;

  /// No description provided for @minuteShort.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minuteShort;

  /// No description provided for @recommendedUsage.
  ///
  /// In en, this message translates to:
  /// **'Recommended Usage'**
  String get recommendedUsage;

  /// No description provided for @screenFixTip1.
  ///
  /// In en, this message translates to:
  /// **'Set screen brightness to 80-100% during the session.'**
  String get screenFixTip1;

  /// No description provided for @screenFixTip2.
  ///
  /// In en, this message translates to:
  /// **'Keep phone in cool room temperature to avoid excessive thermal buildup.'**
  String get screenFixTip2;

  /// No description provided for @screenFixTip3.
  ///
  /// In en, this message translates to:
  /// **'Stop if the device feels hot. Patterns only display colors; they do not repair the screen.'**
  String get screenFixTip3;

  /// No description provided for @averageNetworkPing.
  ///
  /// In en, this message translates to:
  /// **'Average Network Ping'**
  String get averageNetworkPing;

  /// No description provided for @pingEndpoints.
  ///
  /// In en, this message translates to:
  /// **'Ping Target Endpoints'**
  String get pingEndpoints;

  /// No description provided for @testLatencyAgain.
  ///
  /// In en, this message translates to:
  /// **'Test Latency Again'**
  String get testLatencyAgain;

  /// No description provided for @pingOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get pingOffline;

  /// No description provided for @pingUltraFast.
  ///
  /// In en, this message translates to:
  /// **'Ultra Fast (Gaming) ⚡'**
  String get pingUltraFast;

  /// No description provided for @pingGood.
  ///
  /// In en, this message translates to:
  /// **'Good & Stable'**
  String get pingGood;

  /// No description provided for @pingModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get pingModerate;

  /// No description provided for @pingHigh.
  ///
  /// In en, this message translates to:
  /// **'High Latency'**
  String get pingHigh;

  /// No description provided for @antiSpyShort.
  ///
  /// In en, this message translates to:
  /// **'Forwarding Check'**
  String get antiSpyShort;

  /// No description provided for @callDivertsShort.
  ///
  /// In en, this message translates to:
  /// **'Call Diverts'**
  String get callDivertsShort;

  /// No description provided for @networkPingShort.
  ///
  /// In en, this message translates to:
  /// **'Network Ping'**
  String get networkPingShort;

  /// No description provided for @dnsLatencyShort.
  ///
  /// In en, this message translates to:
  /// **'DNS & Latency'**
  String get dnsLatencyShort;

  /// No description provided for @multiTouchDiagTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-Touch Diagnostic'**
  String get multiTouchDiagTitle;

  /// No description provided for @multiTouchDiagDesc.
  ///
  /// In en, this message translates to:
  /// **'Test multi-finger touch responsiveness, pointer accuracy, and max simultaneous touch count.'**
  String get multiTouchDiagDesc;

  /// No description provided for @dangerZoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Review high-risk factory format, modem dump and reset codes safely.'**
  String get dangerZoneDesc;

  /// No description provided for @deviceCodes.
  ///
  /// In en, this message translates to:
  /// **'Device Codes'**
  String get deviceCodes;

  /// No description provided for @hardwareSpecs.
  ///
  /// In en, this message translates to:
  /// **'Device Specs'**
  String get hardwareSpecs;

  /// No description provided for @sharedViaApp.
  ///
  /// In en, this message translates to:
  /// **'Shared via Secret Codes & Device Info app'**
  String get sharedViaApp;

  /// No description provided for @unlockDangerZoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Show High-Risk Codes'**
  String get unlockDangerZoneTitle;

  /// No description provided for @unlockDangerZoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Would you like to watch a short video ad to view the high-risk codes in this session?'**
  String get unlockDangerZoneDesc;

  /// No description provided for @watchVideoNow.
  ///
  /// In en, this message translates to:
  /// **'Watch Video Now'**
  String get watchVideoNow;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
