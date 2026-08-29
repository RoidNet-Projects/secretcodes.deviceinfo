import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';

import 'core/config/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/codes/presentation/pages/codes_list_page.dart';
import 'features/dialer/presentation/pages/dialer_page.dart';
import 'features/device_info/presentation/pages/device_info_page.dart';
import 'features/diagnostics/presentation/pages/diagnostics_hub_page.dart';
import 'features/diagnostics/presentation/pages/battery_calculator_page.dart';
import 'features/diagnostics/presentation/pages/screen_test_page.dart';
import 'features/diagnostics/presentation/pages/multi_touch_test_page.dart';
import 'features/diagnostics/presentation/pages/sensor_audio_test_page.dart';
import 'features/diagnostics/presentation/pages/danger_zone_page.dart';
import 'features/diagnostics/presentation/pages/anti_spy_audit_page.dart';
import 'features/diagnostics/presentation/pages/screen_burn_fixer_page.dart';
import 'features/diagnostics/presentation/pages/network_ping_page.dart';
import 'features/diagnostics/presentation/pages/system_shortcuts_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/settings/presentation/providers/settings_provider.dart';

final _router = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: AppRoutes.codes,
      builder: (context, state) => CodesListPage(
        initialOem: state.uri.queryParameters['oem'],
        initialCategory: state.uri.queryParameters['cat'],
      ),
    ),
    GoRoute(
      path: AppRoutes.dialer,
      builder: (context, state) => const DialerPage(),
    ),
    GoRoute(
      path: AppRoutes.deviceInfo,
      builder: (context, state) => const DeviceInfoPage(),
    ),
    GoRoute(
      path: AppRoutes.diagnostics,
      builder: (context, state) => const DiagnosticsHubPage(),
    ),
    GoRoute(
      path: AppRoutes.batteryCalculator,
      builder: (context, state) => const BatteryCalculatorPage(),
    ),
    GoRoute(
      path: AppRoutes.screenTest,
      builder: (context, state) => const ScreenTestPage(),
    ),
    GoRoute(
      path: AppRoutes.multiTouchTest,
      builder: (context, state) => const MultiTouchTestPage(),
    ),
    GoRoute(
      path: AppRoutes.hardwareTest,
      builder: (context, state) => const SensorAudioTestPage(),
    ),
    GoRoute(
      path: AppRoutes.dangerZone,
      builder: (context, state) => const DangerZonePage(),
    ),
    GoRoute(
      path: AppRoutes.antiSpy,
      builder: (context, state) => const AntiSpyAuditPage(),
    ),
    GoRoute(
      path: AppRoutes.screenFixer,
      builder: (context, state) => const ScreenBurnFixerPage(),
    ),
    GoRoute(
      path: AppRoutes.networkPing,
      builder: (context, state) => const NetworkPingPage(),
    ),
    GoRoute(
      path: AppRoutes.systemShortcuts,
      builder: (context, state) => const SystemShortcutsPage(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeStateProvider);
    final themeMode = ref.watch(themeModeStateProvider);

    return MaterialApp.router(
      title: 'Secret Codes & Device Info',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: currentLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
