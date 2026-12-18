import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../customers/data/customer_service.dart';
import '../../../customers/domain/customer_model.dart';
import '../../../services/data/service_api.dart';
import '../../../services/domain/service_model.dart';
import '../../data/transaction_service.dart';

class TransactionFormDialog extends StatefulWidget {
  const TransactionFormDialog({super.key});

  @override
  State<TransactionFormDialog> createState() => _TransactionFormDialogState();
}

class _TransactionFormDialogState extends State<TransactionFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final CustomerService _customerService = CustomerService();
  final ServiceApi _serviceApi = ServiceApi();
  final TransactionService _transactionService = TransactionService();

  final TextEditingController _discountController = TextEditingController(
    text: '0',
  );

  final TextEditingController _notesController = TextEditingController();

  List<CustomerModel> _customers = [];
  List<ServiceModel> _services = [];
  final List<_TransactionLine> _lines = [];

  int? _selectedCustomerId;
  DateTime? _pickupDate;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFormData();
    _addLine();
  }

  @override
  void dispose() {
    _discountController.dispose();
    _notesController.dispose();

    for (final line in _lines) {
      line.dispose();
    }

    super.dispose();
  }

  Future<void> _loadFormData() async {
    try {
      final results = await Future.wait([
        _customerService.getCustomers(),
        _serviceApi.getServices(),
      ]);

      if (!mounted) return;

      final customers = results[0] as List<CustomerModel>;
      final services = results[1] as List<ServiceModel>;

      setState(() {
        _customers = customers.where((item) => item.isActive).toList();
        _services = services.where((item) => item.isActive).toList();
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

  void _addLine() {
    setState(() {
      _lines.add(_TransactionLine());
    });
  }

  void _removeLine(int index) {
    if (_lines.length <= 1) return;

    setState(() {
      _lines[index].dispose();
      _lines.removeAt(index);
    });
  }

  double get _subtotal {
    return _lines.fold(0, (total, line) {
      final service = _findService(line.serviceId);
      final quantity = double.tryParse(line.quantityController.text) ?? 0;

      if (service == null || quantity <= 0) return total;

      return total + (service.price * quantity);
    });
  }

  double get _discount {
    return double.tryParse(_discountController.text) ?? 0;
  }

  double get _total {
    return (_subtotal - _discount).clamp(0, double.infinity);
  }

  ServiceModel? _findService(int? id) {
    if (id == null) return null;

    for (final service in _services) {
      if (service.id == id) return service;
    }

    return null;
  }

  String _formatRupiah(double amount) {
    final formatted = amount.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  Future<void> _selectPickupDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _pickupDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      helpText: 'Pilih tanggal pengambilan',
    );

    if (selected != null && mounted) {
      setState(() {
        _pickupDate = selected;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCustomerId == null) {
      _showMessage('Pilih pelanggan terlebih dahulu.');
      return;
    }

    if (_lines.isEmpty || _lines.any((line) => line.serviceId == null)) {
      _showMessage('Pilih layanan untuk setiap detail transaksi.');
      return;
    }

    final discount = _discount;

    if (discount < 0 || discount > _subtotal) {
      _showMessage('Diskon tidak boleh melebihi subtotal.');
      return;
    }

    final details = <Map<String, dynamic>>[];

    for (final line in _lines) {
      final quantity = double.tryParse(line.quantityController.text.trim());

      if (quantity == null || quantity <= 0) {
        _showMessage('Kuantitas harus lebih besar dari nol.');
        return;
      }

      details.add({
        'service_id': line.serviceId,
        'quantity': quantity.toStringAsFixed(2),
      });
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _transactionService.createTransaction(
        customerId: _selectedCustomerId!,
        details: details,
        discount: discount,
        pickupDate: _pickupDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(width: 680, child: _buildContent()),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppTheme.primaryRed,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(_errorMessage!),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                    });
                    _loadFormData();
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (_customers.isEmpty || _services.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, size: 42),
            const SizedBox(height: 12),
            Text(
              _customers.isEmpty
                  ? 'Belum ada pelanggan aktif.'
                  : 'Belum ada layanan aktif.',
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      );
    }

    return Form(
      key: _formKey,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCustomerField(),
                    const SizedBox(height: 24),
                    _buildServiceSection(),
                    const SizedBox(height: 24),
                    _buildDiscountField(),
                    const SizedBox(height: 20),
                    _buildPickupDateField(),
                    const SizedBox(height: 20),
                    _buildNotesField(),
                    const SizedBox(height: 24),
                    _buildTotalSection(),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.add_shopping_cart, color: AppTheme.primaryRed),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Tambah Transaksi',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkText,
              ),
            ),
          ),
          IconButton(
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Informasi Pelanggan'),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _selectedCustomerId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Pilih Pelanggan',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
          items: _customers.map((customer) {
            return DropdownMenuItem<int>(
              value: customer.id,
              child: Text(
                '${customer.name} - ${customer.phone}',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCustomerId = value;
            });
          },
          validator: (value) =>
              value == null ? 'Pelanggan wajib dipilih.' : null,
        ),
      ],
    );
  }

  Widget _buildServiceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _sectionTitle('Detail Layanan')),
            TextButton.icon(
              onPressed: _addLine,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah Layanan'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(_lines.length, (index) {
          return _buildServiceLine(index);
        }),
      ],
    );
  }

  Widget _buildServiceLine(int index) {
    final line = _lines[index];
    final selectedService = _findService(line.serviceId);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Layanan ${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (_lines.length > 1)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _removeLine(index),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppTheme.primaryRed,
                  ),
                ),
            ],
          ),
          DropdownButtonFormField<int>(
            initialValue: line.serviceId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Pilih Layanan',
              border: OutlineInputBorder(),
            ),
            items: _services.map((service) {
              return DropdownMenuItem<int>(
                value: service.id,
                child: Text(
                  '${service.name} - ${_formatRupiah(service.price)}/${service.unit}',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                line.serviceId = value;
              });
            },
            validator: (value) => value == null ? 'Pilih layanan.' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: line.quantityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Kuantitas',
              hintText: 'Contoh: 2 atau 1.5',
              suffixText: selectedService?.unit ?? '',
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
            validator: (value) {
              final quantity = double.tryParse(value ?? '');

              if (quantity == null || quantity <= 0) {
                return 'Masukkan kuantitas yang valid.';
              }

              return null;
            },
          ),
          if (selectedService != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Estimasi: ${_formatRupiah(selectedService.price * (double.tryParse(line.quantityController.text) ?? 0))}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryRed,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDiscountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Diskon'),
        const SizedBox(height: 12),
        TextFormField(
          controller: _discountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Diskon',
            hintText: 'Masukkan nominal diskon',
            prefixText: 'Rp ',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
          validator: (value) {
            final discount = double.tryParse(value ?? '');

            if (discount == null || discount < 0) {
              return 'Masukkan nominal diskon yang valid.';
            }

            if (discount > _subtotal) {
              return 'Diskon melebihi subtotal.';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPickupDateField() {
    final dateText = _pickupDate == null
        ? 'Pilih tanggal pengambilan'
        : '${_pickupDate!.day.toString().padLeft(2, '0')}/'
              '${_pickupDate!.month.toString().padLeft(2, '0')}/'
              '${_pickupDate!.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Tanggal Pengambilan'),
        const SizedBox(height: 12),
        InkWell(
          onTap: _isSaving ? null : _selectPickupDate,
          borderRadius: BorderRadius.circular(8),
          child: InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_month),
            ),
            child: Text(dateText),
          ),
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Catatan'),
        const SizedBox(height: 12),
        TextFormField(
          controller: _notesController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Catatan tambahan (opsional)',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.lightRed,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _totalRow('Subtotal', _formatRupiah(_subtotal)),
          const SizedBox(height: 10),
          _totalRow('Diskon', _formatRupiah(_discount)),
          const Divider(height: 24),
          _totalRow('Total Transaksi', _formatRupiah(_total), isTotal: true),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 16 : 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTotal ? 19 : 14,
            color: isTotal ? AppTheme.primaryRed : AppTheme.darkText,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: AppTheme.darkText,
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _submit,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Transaksi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionLine {
  int? serviceId;
  final TextEditingController quantityController = TextEditingController();

  void dispose() {
    quantityController.dispose();
  }
}