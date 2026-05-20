import 'package:flutter/material.dart';

class ReportCenterPage extends StatefulWidget {
  const ReportCenterPage({super.key});

  @override
  State<ReportCenterPage> createState() => _ReportCenterPageState();
}

class _ReportCenterPageState extends State<ReportCenterPage> {
  void _showComingSoonSnackBar(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Fitur Segera Hadir'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Build action card
  Widget _buildActionCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: color.withValues(alpha: 0.05),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
          ),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ekspor & Laporan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kelola laporan keuangan dan ekspor data',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 24),

                // Export Section
                Text(
                  'Ekspor Data',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 12),

                // Export to Excel
                _buildActionCard(
                  title: 'Export ke Excel',
                  description: 'Unduh semua transaksi dalam format Excel (.xlsx)',
                  icon: Icons.table_chart,
                  color: Colors.green,
                  onPressed: () =>
                      _showComingSoonSnackBar('Export ke Excel'),
                ),
                const SizedBox(height: 12),

                // Export to CSV
                _buildActionCard(
                  title: 'Export ke CSV',
                  description: 'Unduh data transaksi dalam format CSV',
                  icon: Icons.insert_chart,
                  color: Colors.blue,
                  onPressed: () =>
                      _showComingSoonSnackBar('Export ke CSV'),
                ),
                const SizedBox(height: 24),

                // Report Section
                Text(
                  'Laporan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 12),

                // Generate PDF LPJ
                _buildActionCard(
                  title: 'Laporan Pertanggungjawaban (LPJ)',
                  description: 'Buat laporan PDF untuk pertanggungjawaban kas',
                  icon: Icons.picture_as_pdf,
                  color: Colors.red,
                  onPressed: () =>
                      _showComingSoonSnackBar('Generate LPJ PDF'),
                ),
                const SizedBox(height: 12),

                // Monthly Summary Report
                _buildActionCard(
                  title: 'Laporan Ringkasan Bulanan',
                  description: 'Lihat ringkasan pemasukan dan pengeluaran per bulan',
                  icon: Icons.calendar_month,
                  color: Colors.orange,
                  onPressed: () =>
                      _showComingSoonSnackBar('Laporan Ringkasan Bulanan'),
                ),
                const SizedBox(height: 12),

                // Member Transaction Report
                _buildActionCard(
                  title: 'Laporan Transaksi Per Anggota',
                  description: 'Detail transaksi untuk setiap anggota asosiasi',
                  icon: Icons.person_search,
                  color: Colors.purple,
                  onPressed: () =>
                      _showComingSoonSnackBar('Laporan Per Anggota'),
                ),
                const SizedBox(height: 24),

                // Settings Section
                Text(
                  'Pengaturan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 12),

                // Backup Data
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.indigo.withValues(alpha: 0.05),
                      border: Border.all(
                        color: Colors.indigo.withValues(alpha: 0.2),
                      ),
                    ),
                    child: InkWell(
                      onTap: () =>
                          _showComingSoonSnackBar('Backup Data'),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.indigo.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: const Icon(
                                Icons.backup,
                                color: Colors.indigo,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Backup Database',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Buat backup lengkap data kas dan anggota',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
