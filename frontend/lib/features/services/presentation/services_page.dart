import 'package:material_ui/material_ui.dart';

import '../data/service_api.dart';
import '../domain/service_model.dart';
import 'widgets/service_form_dialog.dart';
import 'widgets/service_table.dart';

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  final ServiceApi _serviceApi = ServiceApi();
  final TextEditingController _searchController = TextEditingController();

  List<ServiceModel> _services = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final services = await _serviceApi.getServices();

      if (!mounted) return;

      setState(() {
        _services = services;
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

  List<ServiceModel> get _filteredServices {
    final keyword = _searchController.text.trim().toLowerCase();

    if (keyword.isEmpty) return _services;

    return _services.where((service) {
      return service.name.toLowerCase().contains(keyword) ||
          service.unit.toLowerCase().contains(keyword);
    }).toList();
  }

  Future<void> _showServiceDialog({ServiceModel? service}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return ServiceFormDialog(
          service: service,
          onSubmit:
              ({
                required String name,
                String? description,
                required double price,
                required String unit,
                required int estimatedDays,
              }) async {
                if (service == null) {
                  await _serviceApi.createService(
                    name: name,
                    description: description,
                    price: price,
                    unit: unit,
                    estimatedDays: estimatedDays,
                  );
                } else {
                  await _serviceApi.updateService(
                    id: service.id,
                    name: name,
                    description: description,
                    price: price,
                    unit: unit,
                    estimatedDays: estimatedDays,
                  );
                }
              },
        );
      },
    );

    if (result == true && mounted) {
      await _loadServices();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            service == null
                ? 'Layanan berhasil ditambahkan.'
                : 'Layanan berhasil diperbarui.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _toggleServiceStatus(ServiceModel service) async {
    final newStatus = !service.isActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(newStatus ? 'Aktifkan Layanan' : 'Nonaktifkan Layanan'),
          content: Text(
            'Apakah Anda yakin ingin '
            '${newStatus ? 'mengaktifkan' : 'menonaktifkan'} '
            'layanan ${service.name}?',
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
      await _serviceApi.updateServiceStatus(
        id: service.id,
        isActive: newStatus,
      );

      if (!mounted) return;

      await _loadServices();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status layanan berhasil '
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
    final filteredServices = _filteredServices;

    final activeCount = _services.where((service) => service.isActive).length;
    final inactiveCount = _services.length - activeCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadServices,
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
                            'Manajemen Layanan',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Kelola layanan dan harga laundry PipoSmart.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showServiceDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah Layanan'),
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
                        title: 'Total Layanan',
                        value: _services.length,
                        icon: Icons.local_laundry_service_outlined,
                        color: const Color(0xFFC62828),
                      ),
                      const SizedBox(width: 12),
                      _buildSummaryCard(
                        title: 'Layanan Aktif',
                        value: activeCount,
                        icon: Icons.check_circle_outline,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 12),
                      _buildSummaryCard(
                        title: 'Layanan Nonaktif',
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
                        hintText: 'Cari nama atau satuan layanan...',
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
                            onPressed: _loadServices,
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
                        'Daftar Layanan (${filteredServices.length})',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh data',
                        onPressed: _loadServices,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ServiceTable(
                    services: filteredServices,
                    onEdit: (service) {
                      _showServiceDialog(service: service);
                    },
                    onToggleStatus: _toggleServiceStatus,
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
