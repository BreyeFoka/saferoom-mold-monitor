import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_routes.dart';
import 'data/user_profile_repository.dart';
import 'screens/alerts_screen.dart';
import 'screens/dashboard_high_risk_screen.dart';
import 'screens/dashboard_safe_screen.dart';
import 'screens/devices_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserProfileRepository.instance.initialize();
  runApp(const SafeRoomApp());
}

class SafeRoomApp extends StatelessWidget {
  const SafeRoomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SafeRoom',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F7F3),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF59E0B)),
        textTheme: GoogleFonts.outfitTextTheme(),
      ),
      initialRoute: AppRoutes.dashboardSafe,
      routes: {
        AppRoutes.dashboardSafe: (_) => const DashboardSafeScreen(),
        AppRoutes.dashboardHighRisk: (_) => const DashboardHighRiskScreen(),
        AppRoutes.history: (_) => const HistoryScreen(),
        AppRoutes.devices: (_) => const DevicesScreen(),
        AppRoutes.alerts: (_) => const AlertsScreen(),
        AppRoutes.settings: (_) => const SettingsScreen(),
      },
    );
  }
}
