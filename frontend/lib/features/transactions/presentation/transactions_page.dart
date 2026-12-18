import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../data/transaction_service.dart';
import '../domain/transaction_model.dart';
import 'widgets/transaction_form_dialog.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final TransactionService _transactionService = TransactionService();
  final TextEditingController _searchController = TextEditingController();

  List<TransactionModel> _transactions = [];

  bool _isLoading = true;
  String? _errorMessage;
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _transactionService.getTransactions();

      if (!mounted) return;

      setState(() {
        _transactions = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _openCreateTransactionDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const TransactionFormDialog(),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadTransactions();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil ditambahkan.')),
      );
    }
  }

  List<TransactionModel> get _filteredTransactions {
    final keyword = _searchController.text.toLowerCase();

    return _transactions.where((transaction) {
      final matchesSearch = transaction.orderCode.toLowerCase().contains(
        keyword,
      );

      final matchesStatus =
          _selectedStatus == 'all' || transaction.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  String _formatRupiah(double amount) {
    final value = amount.round().toString();

    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu';
      case 'processing':
        return 'Diproses';
      case 'ready':
        return 'Siap Diambil';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'processing':
      case 'ready':
        return Colors.orange;
      case 'cancelled':
        return Colors.grey;
      default:
        return AppTheme.primaryRed;
    }
  }

  Widget _buildSummaryCard(String title, int value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primaryRed, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value.toString(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkText,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _statusColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: _statusColor(status),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPageHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 550;

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manajemen Transaksi',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkText,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kelola pesanan dan pembayaran laundry.',
                style: TextStyle(color: AppTheme.secondaryText),
              ),
              const SizedBox(height: 16),
              _buildCreateButton(),
            ],
          );
        }

        return Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manajemen Transaksi',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkText,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Kelola pesanan dan pembayaran laundry.',
                    style: TextStyle(color: AppTheme.secondaryText),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            _buildCreateButton(),
          ],
        );
      },
    );
  }

  Widget _buildCreateButton() {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _openCreateTransactionDialog,
      icon: const Icon(Icons.add),
      label: const Text('Tambah Transaksi'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
    );
  }

  Widget _buildStatusFilter() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedStatus,
      decoration: const InputDecoration(
        labelText: 'Filter status',
        border: OutlineInputBorder(),
      ),
      items: const [
        DropdownMenuItem(value: 'all', child: Text('Semua Status')),
        DropdownMenuItem(value: 'pending', child: Text('Menunggu')),
        DropdownMenuItem(value: 'processing', child: Text('Diproses')),
        DropdownMenuItem(value: 'ready', child: Text('Siap Diambil')),
        DropdownMenuItem(value: 'completed', child: Text('Selesai')),
        DropdownMenuItem(value: 'cancelled', child: Text('Dibatalkan')),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedStatus = value;
          });
        }
      },
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Cari kode pesanan...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          onPressed: () {
            _searchController.clear();
            setState(() {});
          },
          icon: const Icon(Icons.clear),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildTransactionTable(List<TransactionModel> transactions) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppTheme.lightRed),
        columns: const [
          DataColumn(label: Text('Kode Pesanan')),
          DataColumn(label: Text('Pelanggan')),
          DataColumn(label: Text('Tanggal')),
          DataColumn(label: Text('Total')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: transactions.map((transaction) {
          return DataRow(
            cells: [
              DataCell(Text(transaction.orderCode)),
              DataCell(Text('#${transaction.customerId}')),
              DataCell(Text(_formatDate(transaction.orderDate))),
              DataCell(Text(_formatRupiah(transaction.totalAmount))),
              DataCell(_buildStatusBadge(transaction.status)),
              DataCell(
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Detail transaksi akan diaktifkan pada tahap berikutnya.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.visibility_outlined,
                    color: AppTheme.primaryRed,
                  ),
                  tooltip: 'Detail transaksi',
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTransactionContent(
    List<TransactionModel> transactions,
    int completed,
  ) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: AppTheme.primaryRed),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadTransactions,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (transactions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Tidak ada transaksi ditemukan.'),
        ),
      );
    }

    return _buildTransactionTable(transactions);
  }

  @override
  Widget build(BuildContext context) {
    final transactions = _filteredTransactions;

    final pending = _transactions.where((e) => e.status == 'pending').length;
    final processing = _transactions
        .where((e) => e.status == 'processing')
        .length;
    final completed = _transactions
        .where((e) => e.status == 'completed')
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(),

          const SizedBox(height: 24),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 850
                  ? 3
                  : constraints.maxWidth >= 500
                  ? 2
                  : 1;

              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: columns == 1 ? 4 : 2.4,
                children: [
                  _buildSummaryCard(
                    'Total Transaksi',
                    _transactions.length,
                    Icons.receipt_long_outlined,
                  ),
                  _buildSummaryCard('Menunggu', pending, Icons.hourglass_empty),
                  _buildSummaryCard(
                    'Diproses',
                    processing,
                    Icons.local_laundry_service_outlined,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Daftar Pesanan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkText,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _isLoading ? null : _loadTransactions,
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Muat ulang',
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 550) {
                        return Column(
                          children: [
                            _buildSearchField(),
                            const SizedBox(height: 12),
                            _buildStatusFilter(),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: _buildSearchField()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatusFilter()),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildTransactionContent(transactions, completed),

                  const SizedBox(height: 12),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${transactions.length} transaksi ditampilkan'
                      ' • $completed selesai',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
