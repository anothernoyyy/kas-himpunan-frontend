import 'package:flutter/material.dart';
import '../../services/transaction_service.dart';
import '../transaction_detail_screen.dart';

class OverviewVerificationPage extends StatefulWidget {
  const OverviewVerificationPage({super.key});

  @override
  State<OverviewVerificationPage> createState() =>
      _OverviewVerificationPageState();
}

class _OverviewVerificationPageState extends State<OverviewVerificationPage> {
  late TransactionService _transactionService;
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _transactionService = TransactionService();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final transactions = await _transactionService.fetchTransactions();
      setState(() {
        _transactions = transactions;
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

  /// Get pending transactions (verification queue)
  List<Map<String, dynamic>> _getPendingTransactions() {
    return _transactions
        .where((t) => (t['status'] ?? 'pending') == 'pending')
        .toList();
  }

  /// Calculate total income
  double _calculateTotalIncome() {
    return _transactions
        .where((t) =>
            t['type'] == 'in' && (t['status'] ?? 'pending') == 'approved')
        .fold<double>(0.0, (sum, t) => sum + double.parse(t['amount'].toString()));
  }

  /// Calculate total expense
  double _calculateTotalExpense() {
    return _transactions
        .where((t) =>
            t['type'] == 'out' && (t['status'] ?? 'pending') == 'approved')
        .fold<double>(0.0, (sum, t) => sum + double.parse(t['amount'].toString()));
  }

  /// Calculate balance
  double _calculateBalance() {
    return _calculateTotalIncome() - _calculateTotalExpense();
  }

  /// Build summary card
  Widget _buildSummaryCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: color.withValues(alpha: 0.1),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(icon, color: color, size: 20),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _transactionService.formatCurrency(amount),
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  /// Build pending transaction item
  Widget _buildPendingItem(Map<String, dynamic> transaction) {
    final type = transaction['type'];
    final isIncome = type == 'in';
    final amountColor = isIncome ? Colors.green : Colors.red;
    final amount = double.parse(transaction['amount'].toString());
    final description = transaction['description'] ?? 'Transaksi';
    final userName = transaction['user']?['name'] ?? 'Unknown';

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Container(
          decoration: BoxDecoration(
            color: amountColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(
            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: amountColor,
            size: 20,
          ),
        ),
        title: Text(
          description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          'Dari: $userName',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'}${_transactionService.formatCurrency(amount)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: amountColor,
            fontSize: 13,
          ),
        ),
        onTap: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (context) =>
                      TransactionDetailScreen(transaction: transaction),
                ),
              )
              .then((result) {
            if (result == true) {
              _loadData();
            }
          });
        },
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text('Error: $_errorMessage', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final pendingTransactions = _getPendingTransactions();
    final totalIncome = _calculateTotalIncome();
    final totalExpense = _calculateTotalExpense();
    final balance = _calculateBalance();

    return SingleChildScrollView(
      child: Column(
        children: [
          // Summary Cards
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildSummaryCard(
                      title: 'Pemasukan',
                      amount: totalIncome,
                      color: Colors.green,
                      icon: Icons.arrow_downward,
                    ),
                    const SizedBox(width: 12),
                    _buildSummaryCard(
                      title: 'Pengeluaran',
                      amount: totalExpense,
                      color: Colors.red,
                      icon: Icons.arrow_upward,
                    ),
                    const SizedBox(width: 12),
                    _buildSummaryCard(
                      title: 'Saldo',
                      amount: balance,
                      color: Colors.blue,
                      icon: Icons.account_balance_wallet,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Verification Queue Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Antrian Verifikasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        '${pendingTransactions.length}',
                        style: TextStyle(
                          color: Colors.amber.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Pending Transactions List
          if (pendingTransactions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 64,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tidak Ada Transaksi Pending',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Semua transaksi telah diproses',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: pendingTransactions
                  .map((transaction) => _buildPendingItem(transaction))
                  .toList(),
            ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
