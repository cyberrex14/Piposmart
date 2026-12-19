import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../data/dashboard_service.dart';
import '../../customers/presentation/customers_page.dart';
import '../../services/presentation/services_page.dart';
import '../../transactions/data/transaction_service.dart';
import '../../transactions/domain/transaction_model.dart';
import '../../transactions/presentation/transactions_page.dart';
import '../../status/presentation/status_page.dart';
import '../../account/presentation/account_page.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback onLogout;

  const DashboardPage({super.key, required this.onLogout});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    DashboardContent(onNavigate: _selectPage),
    const CustomersPage(),
    const ServicesPage(),
    const TransactionsPage(),
    const StatusPage(),
    AccountPage(onLogout: widget.onLogout),
  ];

  void _selectPage(int index) {
    if (index >= 0 && index < _pages.length) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 700;

    // Urutan navigasi mobile: Beranda, Transaksi, Status, Pelanggan, Layanan.
    // Nilainya mengacu pada index halaman yang sudah ada di _pages.
    const mobileNavigationIndexes = [0, 3, 4, 1, 2];
    final selectedMobileIndex = mobileNavigationIndexes.indexOf(_selectedIndex);

    return Scaffold(
      body: Row(
        children: [
          if (!isMobile)
            DashboardSidebar(
              selectedIndex: _selectedIndex,
              onItemSelected: _selectPage,
              onLogout: widget.onLogout,
            ),
          Expanded(
            child: Column(
              children: [
                DashboardHeader(
                  isMobile: isMobile,
                  onProfileTap: () => _selectPage(5),
                ),
                Expanded(
                  child: IndexedStack(index: _selectedIndex, children: _pages),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              currentIndex: selectedMobileIndex < 0 ? 0 : selectedMobileIndex,
              onTap: (index) {
                _selectPage(mobileNavigationIndexes[index]);
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: AppTheme.primaryRed,
              unselectedItemColor: AppTheme.secondaryText,
              selectedFontSize: 12,
              unselectedFontSize: 11,
              showUnselectedLabels: true,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Beranda',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined),
                  activeIcon: Icon(Icons.receipt_long),
                  label: 'Transaksi',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.track_changes_outlined),
                  activeIcon: Icon(Icons.track_changes),
                  label: 'Status',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.people_outline),
                  activeIcon: Icon(Icons.people),
                  label: 'Pelanggan',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.local_laundry_service_outlined),
                  activeIcon: Icon(Icons.local_laundry_service),
                  label: 'Layanan',
                ),
              ],
            )
          : null,
    );
  }
}

// ==========================================
// DASHBOARD CONTENT
// ==========================================

class DashboardContent extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardContent({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkText,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ringkasan operasional laundry hari ini.',
            style: TextStyle(color: AppTheme.secondaryText),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.lightRed,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hai, Administrator!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryRed,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Selamat bekerja. Kelola operasional '
                  'laundry dengan mudah melalui PipoSmart.',
                  style: TextStyle(color: AppTheme.darkText, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const DashboardStatistics(),
          const SizedBox(height: 28),
          const Text(
            'Menu Pintasan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkText,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 600 ? 3 : 2;

              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  DashboardShortcut(
                    icon: Icons.receipt_long_outlined,
                    title: 'Transaksi',
                    onTap: () => onNavigate(3),
                  ),
                  DashboardShortcut(
                    icon: Icons.people_outline,
                    title: 'Pelanggan',
                    onTap: () => onNavigate(1),
                  ),
                  DashboardShortcut(
                    icon: Icons.local_laundry_service_outlined,
                    title: 'Layanan',
                    onTap: () => onNavigate(2),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 28),
          const RecentTransactions(),
        ],
      ),
    );
  }
}

class DashboardShortcut extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const DashboardShortcut({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: AppTheme.primaryRed),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// DASHBOARD SIDEBAR
// ==========================================

class DashboardSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onLogout;

  const DashboardSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.lightRed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_laundry_service,
                    color: AppTheme.primaryRed,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'PipoSmart',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryRed,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          const SizedBox(height: 12),

          SidebarItem(
            icon: Icons.dashboard_rounded,
            title: 'Dashboard',
            selected: selectedIndex == 0,
            onTap: () => onItemSelected(0),
          ),

          SidebarItem(
            icon: Icons.people_outline,
            title: 'Pelanggan',
            selected: selectedIndex == 1,
            onTap: () => onItemSelected(1),
          ),

          SidebarItem(
            icon: Icons.local_laundry_service_outlined,
            title: 'Layanan',
            selected: selectedIndex == 2,
            onTap: () => onItemSelected(2),
          ),

          SidebarItem(
            icon: Icons.receipt_long_outlined,
            title: 'Transaksi',
            selected: selectedIndex == 3,
            onTap: () => onItemSelected(3),
          ),

          SidebarItem(
            icon: Icons.track_changes_outlined,
            title: 'Status',
            selected: selectedIndex == 4,
            onTap: () => onItemSelected(4),
          ),

          SidebarItem(
            icon: Icons.person_outline,
            title: 'Akun',
            selected: selectedIndex == 5,
            onTap: () => onItemSelected(5),
          ),

          const Spacer(),
          const Divider(),
          SidebarItem(icon: Icons.logout, title: 'Keluar', onTap: onLogout),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ==========================================
// SIDEBAR ITEM
// ==========================================

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.title,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: Material(
        color: selected ? AppTheme.lightRed : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(
            icon,
            color: selected ? AppTheme.primaryRed : AppTheme.secondaryText,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected ? AppTheme.primaryRed : AppTheme.darkText,
            ),
          ),
          dense: true,
          onTap: onTap,
        ),
      ),
    );
  }
}

// ==========================================
// DASHBOARD HEADER
// ==========================================

class DashboardHeader extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onProfileTap;

  const DashboardHeader({
    super.key,
    this.isMobile = false,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          if (isMobile)
            const Icon(Icons.local_laundry_service, color: AppTheme.primaryRed),
          const Spacer(),
          const Icon(Icons.notifications_none, color: AppTheme.secondaryText),
          const SizedBox(width: 20),
          IconButton(
            tooltip: 'Akun',
            onPressed: onProfileTap,
            icon: const CircleAvatar(
              backgroundColor: AppTheme.lightRed,
              child: Icon(Icons.person, color: AppTheme.primaryRed),
            ),
          ),
          const SizedBox(width: 10),
          if (!isMobile)
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Administrator',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  'Admin',
                  style: TextStyle(color: AppTheme.secondaryText, fontSize: 11),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ==========================================
// DASHBOARD STATISTICS - API
// ==========================================

class DashboardStatistics extends StatefulWidget {
  const DashboardStatistics({super.key});

  @override
  State<DashboardStatistics> createState() => _DashboardStatisticsState();
}

class _DashboardStatisticsState extends State<DashboardStatistics> {
  final DashboardService _dashboardService = DashboardService();

  bool _isLoading = true;
  String? _errorMessage;

  double _totalRevenue = 0;
  int _totalTransactions = 0;
  int _processingOrders = 0;
  int _completedOrders = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _dashboardService.getSummary();
      final statuses = data['order_statuses'] as List? ?? [];

      int getStatusTotal(String targetStatus) {
        for (final item in statuses) {
          if (item is Map && item['status']?.toString() == targetStatus) {
            return int.tryParse(item['total'].toString()) ?? 0;
          }
        }

        return 0;
      }

      final revenue = double.tryParse(data['total_revenue'].toString()) ?? 0;

      final transactions =
          int.tryParse(data['total_transactions'].toString()) ?? 0;

      final processing = getStatusTotal('processing');
      final completed = getStatusTotal('completed');

      if (!mounted) return;

      setState(() {
        _totalRevenue = revenue;
        _totalTransactions = transactions;
        _processingOrders = processing;
        _completedOrders = completed;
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

  String _formatRupiah(double amount) {
    final value = amount.round().toString();

    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: AppTheme.primaryRed),
        ),
      );
    }

    if (_errorMessage != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(
                Icons.error_outline,
                color: AppTheme.primaryRed,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadDashboard,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 550
            ? 2
            : 1;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: crossAxisCount == 1 ? 3.0 : 1.5,
          children: [
            StatisticCard(
              title: 'Total Pendapatan',
              value: _formatRupiah(_totalRevenue),
              icon: Icons.account_balance_wallet_outlined,
            ),
            StatisticCard(
              title: 'Total Transaksi',
              value: _totalTransactions.toString(),
              icon: Icons.receipt_long_outlined,
            ),
            StatisticCard(
              title: 'Sedang Diproses',
              value: _processingOrders.toString(),
              icon: Icons.local_laundry_service_outlined,
            ),
            StatisticCard(
              title: 'Pesanan Selesai',
              value: _completedOrders.toString(),
              icon: Icons.check_circle_outline,
            ),
          ],
        );
      },
    );
  }
}

// ==========================================
// STATISTIC CARD
// ==========================================

class StatisticCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const StatisticCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primaryRed),
                const Spacer(),
                const Icon(Icons.more_horiz, color: AppTheme.secondaryText),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkText,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// RECENT TRANSACTIONS - API
// ==========================================

class RecentTransactions extends StatefulWidget {
  const RecentTransactions({super.key});

  @override
  State<RecentTransactions> createState() => _RecentTransactionsState();
}

class _RecentTransactionsState extends State<RecentTransactions> {
  final TransactionService _transactionService = TransactionService();

  bool _isLoading = true;
  String? _errorMessage;

  List<TransactionModel> _transactions = [];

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

  String _formatRupiah(double amount) {
    final formatted = amount.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    return '$day/$month/$year';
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

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Transaksi Terbaru',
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
                  tooltip: 'Muat ulang transaksi',
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: AppTheme.primaryRed),
                ),
              )
            else if (_errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppTheme.primaryRed,
                        size: 32,
                      ),
                      const SizedBox(height: 10),
                      Text(_errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loadTransactions,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_transactions.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Belum ada transaksi.',
                    style: TextStyle(color: AppTheme.secondaryText),
                  ),
                ),
              )
            else
              Column(
                children: [
                  const Divider(),
                  ..._transactions.take(5).map((transaction) {
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      transaction.orderCode,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.darkText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Pelanggan #${transaction.customerId}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatRupiah(transaction.totalAmount),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatDate(transaction.orderDate),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    _statusLabel(transaction.status),
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: _statusColor(transaction.status),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(),
                      ],
                    );
                  }),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
