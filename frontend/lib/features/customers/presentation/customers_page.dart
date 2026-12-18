import 'package:material_ui/material_ui.dart';

import '../data/customer_service.dart';
import '../domain/customer_model.dart';
import 'widgets/customer_form_dialog.dart';
import 'widgets/customer_table.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final CustomerService _customerService = CustomerService();
  final TextEditingController _searchController = TextEditingController();

  List<CustomerModel> _customers = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final customers = await _customerService.getCustomers();

      if (!mounted) return;

      setState(() {
        _customers = customers;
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

  List<CustomerModel> get _filteredCustomers {
    final keyword = _searchController.text.trim().toLowerCase();

    if (keyword.isEmpty) return _customers;

    return _customers.where((customer) {
      return customer.name.toLowerCase().contains(keyword) ||
          customer.phone.toLowerCase().contains(keyword);
    }).toList();
  }

  Future<void> _showCustomerDialog({CustomerModel? customer}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return CustomerFormDialog(
          customer: customer,
          onSubmit:
              ({
                required String name,
                required String phone,
                String? address,
              }) async {
                if (customer == null) {
                  await _customerService.createCustomer(
                    name: name,
                    phone: phone,
                    address: address,
                  );
                } else {
                  await _customerService.updateCustomer(
                    id: customer.id,
                    name: name,
                    phone: phone,
                    address: address,
                  );
                }
              },
        );
      },
    );

    if (result == true && mounted) {
      await _loadCustomers();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            customer == null
                ? 'Pelanggan berhasil ditambahkan.'
                : 'Data pelanggan berhasil diperbarui.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _toggleCustomerStatus(CustomerModel customer) async {
    final newStatus = !customer.isActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            newStatus ? 'Aktifkan Pelanggan' : 'Nonaktifkan Pelanggan',
          ),
          content: Text(
            'Apakah Anda yakin ingin '
            '${newStatus ? 'mengaktifkan' : 'menonaktifkan'} '
            'pelanggan ${customer.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC62828),
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Lanjutkan'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await _customerService.updateCustomerStatus(
        id: customer.id,
        isActive: newStatus,
      );

      if (!mounted) return;

      await _loadCustomers();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status pelanggan berhasil '
            '${newStatus ? 'diaktifkan' : 'dinonaktifkan'}.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildSummaryCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value.toString(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredCustomers = _filteredCustomers;

    final activeCount = _customers
        .where((customer) => customer.isActive)
        .length;

    final inactiveCount = _customers.length - activeCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadCustomers,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manajemen Pelanggan',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Kelola data pelanggan PipoSmart.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showCustomerDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah Pelanggan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC62828),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (!_isLoading && _errorMessage == null)
                  Row(
                    children: [
                      _buildSummaryCard(
                        title: 'Total Pelanggan',
                        value: _customers.length,
                        icon: Icons.people_outline,
                        color: const Color(0xFFC62828),
                      ),
                      const SizedBox(width: 12),
                      _buildSummaryCard(
                        title: 'Pelanggan Aktif',
                        value: activeCount,
                        icon: Icons.check_circle_outline,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 12),
                      _buildSummaryCard(
                        title: 'Pelanggan Nonaktif',
                        value: inactiveCount,
                        icon: Icons.block_outlined,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Cari nama atau nomor telepon...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close),
                              )
                            : null,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(
                        color: Color(0xFFC62828),
                      ),
                    ),
                  )
                else if (_errorMessage != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 40,
                          ),
                          const SizedBox(height: 12),
                          Text(_errorMessage!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _loadCustomers,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daftar Pelanggan (${filteredCustomers.length})',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh data',
                        onPressed: _loadCustomers,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomerTable(
                    customers: filteredCustomers,
                    onEdit: (customer) {
                      _showCustomerDialog(customer: customer);
                    },
                    onToggleStatus: _toggleCustomerStatus,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
