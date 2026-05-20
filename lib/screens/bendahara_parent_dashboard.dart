import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'bendahara_pages/overview_verification_page.dart';
import 'bendahara_pages/transaction_history_page.dart';
import 'bendahara_pages/member_management_page.dart';
import 'bendahara_pages/report_center_page.dart';

class BendaharaParentDashboard extends StatefulWidget {
  const BendaharaParentDashboard({super.key});

  @override
  State<BendaharaParentDashboard> createState() =>
      _BendaharaParentDashboardState();
}

class _BendaharaParentDashboardState extends State<BendaharaParentDashboard> {
  late AuthService _authService;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _authService = AuthService();
  }

  Future<void> _handleLogout() async {
    try {
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const OverviewVerificationPage(),
      const TransactionHistoryPage(),
      const MemberManagementPage(),
      const ReportCenterPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Control Center'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _handleLogout();
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue.shade700,
        unselectedItemColor: Colors.grey.shade500,
        elevation: 8,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Ringkasan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat Kas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Anggota',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}
