import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/bendahara_parent_dashboard.dart';
import 'screens/pimpinan_dashboard.dart';
import 'screens/anggota_dashboard.dart';
import 'utils/date_formatter.dart';

void main() async {
  // Initialize date formatting for Indonesian locale
  await initializeDateFormatting('id_ID', null);
  // Initialize timezone support for WIB
  DateFormatter.initializeWIB();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Association Treasury',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      routes: {
        '/dashboard': (context) => const DashboardScreen(),
        '/bendahara-dashboard': (context) => const BendaharaParentDashboard(),
        '/pimpinan-dashboard': (context) => const PimpinanDashboard(),
        '/anggota-dashboard': (context) => const AnggotaDashboard(),
      },
    );
  }
}


