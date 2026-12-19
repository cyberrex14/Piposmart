import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../transactions/data/transaction_service.dart';
import '../../transactions/domain/transaction_model.dart';

class StatusPage extends StatefulWidget {
  const StatusPage({super.key});

  @override
  State<StatusPage> createState() => _StatusPageState();
}

class _StatusPageState extends State<StatusPage> {
  final TransactionService _transactionService = TransactionService();

  bool _isLoading = true;
  String? _errorMessage;
  List<TransactionModel> _transactions = [];
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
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

  DateTime _dateOnly(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  bool _isActive(TransactionModel transaction) {
    final status = transaction.status.toLowerCase();
    return status != 'completed' && status != 'cancelled';
  }

  List<TransactionModel> get _completedOrders => _transactions
      .where((transaction) => transaction.status.toLowerCase() == 'completed')
      .toList();

  List<TransactionModel> get _overdueOrders {
    final today = _dateOnly(DateTime.now());
    return _transactions.where((transaction) {
      final pickupDate = transaction.pickupDate;
      return _isActive(transaction) &&
          pickupDate != null &&
          _dateOnly(pickupDate).isBefore(today);
    }).toList();
  }

  List<TransactionModel> get _dueTodayOrders {
    final today = _dateOnly(DateTime.now());
    return _transactions.where((transaction) {
      final pickupDate = transaction.pickupDate;
      return _isActive(transaction) &&
          pickupDate != null &&
          _dateOnly(pickupDate) == today;
    }).toList();
  }

  List<TransactionModel> _ordersFor(String category) {
    switch (category) {
      case 'completed':
        return _completedOrders;
      case 'overdue':
        return _overdueOrders;
      case 'due_today':
        return _dueTodayOrders;
      default:
        return [];
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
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
    switch (status.toLowerCase()) {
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

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryRed),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppTheme.primaryRed,
                size: 36,
              ),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadTransactions,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppTheme.primaryRed,
      onRefresh: _loadTransactions,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Status Pesanan',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkText,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pantau pesanan yang telah selesai dan perlu diselesaikan.',
            style: TextStyle(color: AppTheme.secondaryText),
          ),
          const SizedBox(height: 22),
          _StatusSummaryCard(
            title: 'Selesai',
            count: _completedOrders.length,
            color: const Color(0xFF7026B5),
            icon: Icons.check_circle_outline,
            description: 'Pesanan telah selesai dikerjakan',
            onTap: () => setState(() => _selectedCategory = 'completed'),
          ),
          const SizedBox(height: 16),
          _StatusSummaryCard(
            title: 'Terlambat',
            count: _overdueOrders.length,
            color: const Color(0xFFC62828),
            icon: Icons.warning_amber_rounded,
            description: 'Melewati tanggal estimasi penyelesaian',
            onTap: () => setState(() => _selectedCategory = 'overdue'),
          ),
          const SizedBox(height: 16),
          _StatusSummaryCard(
            title: 'Harus Selesai',
            count: _dueTodayOrders.length,
            color: const Color(0xFFE5B83F),
            icon: Icons.schedule,
            description: 'Jatuh tempo hari ini',
            onTap: () => setState(() => _selectedCategory = 'due_today'),
          ),
          if (_selectedCategory != null) ...[
            const SizedBox(height: 26),
            _buildOrderDetails(),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderDetails() {
    final orders = _ordersFor(_selectedCategory!);
    final title = switch (_selectedCategory) {
      'completed' => 'Pesanan Selesai',
      'overdue' => 'Pesanan Terlambat',
      'due_today' => 'Pesanan Harus Selesai Hari Ini',
      _ => 'Daftar Pesanan',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup daftar',
                  onPressed: () => setState(() => _selectedCategory = null),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            if (orders.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text('Tidak ada pesanan dalam kategori ini.'),
                ),
              )
            else
              ...orders.map(
                (order) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.receipt_long,
                    color: AppTheme.primaryRed,
                  ),
                  title: Text(
                    order.orderCode,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Pelanggan #${order.customerId}'
                    '${order.pickupDate == null ? '' : ' • Estimasi ${_formatDate(order.pickupDate!)}'}',
                  ),
                  trailing: Text(
                    _statusLabel(order.status),
                    style: TextStyle(
                      color: _statusColor(order.status),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusSummaryCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;
  final String description;
  final VoidCallback onTap;

  const _StatusSummaryCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 170,
          child: Stack(
            children: [
              Positioned(
                right: -28,
                top: -38,
                child: Container(
                  width: 190,
                  height: 245,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(120),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: 68,
                            height: 68,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 48, color: Colors.white),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Lihat Detail',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 5),
                              Icon(
                                Icons.chevron_right,
                                color: Colors.black,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 22,
                bottom: 7,
                child: Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
