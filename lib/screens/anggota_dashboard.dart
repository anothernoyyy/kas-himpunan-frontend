import 'package:flutter/material.dart';
import '../services/transaction_service.dart';
import '../services/auth_service.dart';
import '../utils/date_formatter.dart';
import 'add_transaction_screen.dart';
import 'transaction_detail_screen.dart';

class AnggotaDashboard extends StatefulWidget {
  const AnggotaDashboard({super.key});

  @override
  State<AnggotaDashboard> createState() => _AnggotaDashboardState();
}

class _AnggotaDashboardState extends State<AnggotaDashboard> {
  late TransactionService _transactionService;
  late AuthService _authService;
  List<Map<String, dynamic>> _personalTransactions = [];
  bool _isLoading = true;
  String? _errorMessage;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _transactionService = TransactionService();
    _authService = AuthService();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final userId = await _authService.getUserId();
      
      setState(() {
        _currentUserId = userId;
      });

      await _loadPersonalTransactions();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPersonalTransactions() async {
    try {
      final transactions = await _transactionService.fetchTransactions();
      
      // Filter transactions for current user (where user_id matches current user)
      // If user_id field is available in the transaction, filter by it
      // Otherwise, show all transactions related to the user
      final personal = transactions
          .where((t) => 
              (t['user_id'] == _currentUserId) || 
              (t['created_by'] == _currentUserId))
          .toList();

      setState(() {
        _personalTransactions = personal;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _navigateToTransactionDetail(Map<String, dynamic> transaction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TransactionDetailScreen(transaction: transaction),
      ),
    ).then((result) {
      if (result == true) {
        _loadPersonalTransactions();
      }
    });
  }

  void _navigateToUploadReceipt() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    ).then((result) {
      if (result == true) {
        _loadPersonalTransactions();
      }
    });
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

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    String label;

    switch (status) {
      case 'approved':
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade700;
        label = 'Disetujui';
        break;
      case 'rejected':
        backgroundColor = Colors.red.shade100;
        textColor = Colors.red.shade700;
        label = 'Ditolak';
        break;
      case 'pending':
      default:
        backgroundColor = Colors.amber.shade100;
        textColor = Colors.amber.shade700;
        label = 'Menunggu';
        break;
    }

    return Chip(
      label: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calculate billing status for current member
    final totalOutstanding = _personalTransactions
        .where((t) => (t['status'] ?? 'pending') != 'approved')
        .fold<double>(0.0, (sum, t) => sum + double.parse(t['amount'].toString()));

    final totalApproved = _personalTransactions
        .where((t) => (t['status'] ?? 'pending') == 'approved')
        .fold<double>(0.0, (sum, t) => sum + double.parse(t['amount'].toString()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Anggota'),
        centerTitle: true,
        elevation: 0,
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Error: $_errorMessage',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadDashboardData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPersonalTransactions,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Billing Status Card
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blue.shade400, Colors.blue.shade700],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Status Tagihan Saya',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Disetujui',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _transactionService.formatCurrency(
                                          totalApproved,
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Tertangguhkan',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _transactionService.formatCurrency(
                                          totalOutstanding,
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Upload Receipt Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: _navigateToUploadReceipt,
                          icon: const Icon(Icons.cloud_upload),
                          label: const Text('Upload Bukti Pembayaran'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Payment History
                      const Text(
                        'Riwayat Pembayaran',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      _personalTransactions.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Text(
                                  'Belum ada riwayat pembayaran',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children:
                                  _personalTransactions.map((transaction) {
                                final type = transaction['type'];
                                final isIncome = type == 'in';
                                final amountColor =
                                    isIncome ? Colors.green : Colors.red;

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ListTile(
                                    leading: Container(
                                      decoration: BoxDecoration(
                                        color: amountColor.withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      padding: const EdgeInsets.all(8),
                                      child: Icon(
                                        isIncome
                                            ? Icons.arrow_downward
                                            : Icons.arrow_upward,
                                        color: amountColor,
                                      ),
                                    ),
                                    title: Text(
                                      transaction['description'] ??
                                          'Transaksi',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Text(
                                      DateFormatter.formatToWIBDisplay(
                                        DateTime.parse(
                                            transaction['created_at'] as String),
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    trailing: SizedBox(
                                      width: 130,
                                      height: 40,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              '${isIncome ? '+' : '-'}${_transactionService.formatCurrency(double.parse(transaction['amount'].toString()))}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: amountColor,
                                                fontSize: 12,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          _buildStatusChip(transaction['status'] ??
                                              'pending'),
                                        ],
                                      ),
                                    ),
                                    onTap: () =>
                                        _navigateToTransactionDetail(
                                            transaction),
                                  ),
                                );
                              }).toList(),
                            ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToUploadReceipt,
        tooltip: 'Upload Bukti Pembayaran',
        child: const Icon(Icons.add),
      ),
    );
  }
}
