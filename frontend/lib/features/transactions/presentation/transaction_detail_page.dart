import 'package:material_ui/material_ui.dart';

import '../domain/transaction_model.dart';
import '../data/transaction_service.dart';
import 'widgets/payment_form_dialog.dart';

class TransactionDetailPage extends StatefulWidget {
  final int transactionId;

  const TransactionDetailPage({super.key, required this.transactionId});

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  final TransactionService _transactionService = TransactionService();

  TransactionModel? _transaction;
  bool _isLoading = true;
  bool _isUpdatingStatus = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTransaction();
  }

  Future<void> _loadTransaction() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _transactionService.getTransactionById(
        widget.transactionId,
      );

      if (!mounted) return;

      setState(() {
        _transaction = result;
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

  Future<void> _openPaymentDialog() async {
    final transaction = _transaction;

    if (transaction == null) return;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentFormDialog(transaction: transaction),
    );

    if (!mounted || result != true) return;

    await _loadTransaction();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembayaran berhasil dicatat.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  double _getPaidAmount(TransactionModel transaction) {
    return transaction.payments
        .where((payment) => payment.paymentStatus.toLowerCase() == 'success')
        .fold<double>(0, (total, payment) => total + payment.amount);
  }

  Future<void> _openStatusDialog() async {
    final transaction = _transaction;

    if (transaction == null || _isUpdatingStatus) return;

    final currentStatus = transaction.status.toLowerCase();
    final paidAmount = _getPaidAmount(transaction);
    final isPaid = paidAmount >= transaction.totalAmount;

    const allowedTransitions = <String, List<String>>{
      'pending': ['processing', 'cancelled'],
      'processing': ['ready', 'cancelled'],
      'ready': ['completed', 'cancelled'],
    };

    final availableStatuses = List<String>.from(
      allowedTransitions[currentStatus] ?? [],
    );

    // Pesanan yang sudah menerima pembayaran tidak dapat dibatalkan.
    if (paidAmount > 0) {
      availableStatuses.remove('cancelled');
    }

    // Pesanan hanya dapat diselesaikan jika sudah lunas.
    if (!isPaid) {
      availableStatuses.remove('completed');
    }

    if (availableStatuses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada perubahan status yang tersedia.'),
        ),
      );
      return;
    }

    String selectedStatus = availableStatuses.first;
    final notesController = TextEditingController();

    final selected = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ubah Status Pesanan'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status saat ini: ${_statusLabel(currentStatus)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Status berikutnya',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: availableStatuses.map((status) {
                      return DropdownMenuItem<String>(
                        value: status,
                        child: Text(_statusLabel(status)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setDialogState(() {
                        selectedStatus = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Catatan (opsional)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan catatan perubahan status...',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (selectedStatus == 'completed') ...[
                    const SizedBox(height: 12),
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Pembayaran sudah lunas.',
                            style: TextStyle(color: Colors.green, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, selectedStatus);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Simpan Status'),
                ),
              ],
            );
          },
        );
      },
    );

    final notes = notesController.text.trim();
    notesController.dispose();

    if (!mounted || selected == null) return;

    await _updateTransactionStatus(
      status: selected,
      notes: notes.isEmpty ? null : notes,
    );
  }

  Future<void> _updateTransactionStatus({
    required String status,
    String? notes,
  }) async {
    if (_isUpdatingStatus) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      await _transactionService.updateTransactionStatus(
        orderId: widget.transactionId,
        status: status,
        notes: notes,
      );

      if (!mounted) return;

      await _loadTransaction();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status pesanan berhasil diubah menjadi ${_statusLabel(status)}.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengubah status: '
            '${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
      }
    }
  }

  String _formatRupiah(double amount) {
    final value = amount.round().toString();
    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year $hour:$minute';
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
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'ready':
        return Colors.teal;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _paymentMethodLabel(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Tunai';
      case 'transfer':
        return 'Transfer';
      case 'qris':
        return 'QRIS';
      default:
        return method;
    }
  }

  Widget _sectionCard({
    required String title,
    required Widget child,
    IconData? icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: const Color(0xFFC62828)),
                  const SizedBox(width: 8),
                ],
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInformation(TransactionModel transaction) {
    return _sectionCard(
      title: 'Informasi Pesanan',
      icon: Icons.receipt_long,
      child: Column(
        children: [
          _infoRow('Kode Pesanan', transaction.orderCode),
          _infoRow('ID Pelanggan', '#${transaction.customerId}'),
          _infoRow('Tanggal Pesanan', _formatDate(transaction.orderDate)),
          _infoRow('Tanggal Pengambilan', _formatDate(transaction.pickupDate)),
          _infoRow('Dibuat Pada', _formatDate(transaction.createdAt)),
          _infoRow(
            'Catatan',
            transaction.notes?.isNotEmpty == true ? transaction.notes! : '-',
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _statusColor(transaction.status).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _statusLabel(transaction.status),
                style: TextStyle(
                  color: _statusColor(transaction.status),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusManagement(TransactionModel transaction) {
    final currentStatus = transaction.status.toLowerCase();

    final canUpdate = [
      'pending',
      'processing',
      'ready',
    ].contains(currentStatus);

    return _sectionCard(
      title: 'Manajemen Status Pesanan',
      icon: Icons.sync_alt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow('Status Saat Ini', _statusLabel(currentStatus)),
          if (canUpdate) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isUpdatingStatus ? null : _openStatusDialog,
                icon: _isUpdatingStatus
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.edit),
                label: Text(
                  _isUpdatingStatus ? 'Memperbarui...' : 'Ubah Status Pesanan',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ] else
            const Text(
              'Status pesanan sudah final dan tidak dapat diubah.',
              style: TextStyle(color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _buildOrderItems(TransactionModel transaction) {
    return _sectionCard(
      title: 'Detail Layanan',
      icon: Icons.local_laundry_service,
      child: Column(
        children: [
          if (transaction.details.isEmpty)
            const Text('Tidak ada detail layanan.')
          else
            ...transaction.details.map((detail) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.only(bottom: 14),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail.serviceName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    _infoRow('Jumlah', '${detail.quantity} ${detail.unit}'),
                    _infoRow('Harga Satuan', _formatRupiah(detail.unitPrice)),
                    _infoRow('Subtotal', _formatRupiah(detail.subtotal)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary(TransactionModel transaction) {
    final paidAmount = _getPaidAmount(transaction);

    final remaining = (transaction.totalAmount - paidAmount)
        .clamp(0.0, double.infinity)
        .toDouble();

    final canAddPayment =
        remaining > 0 && transaction.status.toLowerCase() != 'cancelled';

    return _sectionCard(
      title: 'Ringkasan Pembayaran',
      icon: Icons.payments,
      child: Column(
        children: [
          _infoRow('Subtotal', _formatRupiah(transaction.subtotal)),
          _infoRow('Diskon', _formatRupiah(transaction.discount)),
          const Divider(),
          _infoRow('Total Tagihan', _formatRupiah(transaction.totalAmount)),
          _infoRow('Sudah Dibayar', _formatRupiah(paidAmount)),
          _infoRow('Sisa Pembayaran', _formatRupiah(remaining)),
          if (canAddPayment) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openPaymentDialog,
                icon: const Icon(Icons.add_card),
                label: const Text('Catat Pembayaran'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
          if (remaining <= 0) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'Pembayaran telah lunas',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentHistory(TransactionModel transaction) {
    return _sectionCard(
      title: 'Riwayat Pembayaran',
      icon: Icons.history,
      child: transaction.payments.isEmpty
          ? const Text('Belum ada pembayaran.')
          : Column(
              children: transaction.payments.map((payment) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFDECEC),
                    child: Icon(Icons.payments, color: Color(0xFFC62828)),
                  ),
                  title: Text(_formatRupiah(payment.amount)),
                  subtitle: Text(
                    '${_paymentMethodLabel(payment.paymentMethod)} • '
                    '${_formatDate(payment.paidAt)}',
                  ),
                  trailing: Text(
                    payment.paymentStatus.toLowerCase() == 'success'
                        ? 'Berhasil'
                        : payment.paymentStatus,
                    style: TextStyle(
                      color: payment.paymentStatus.toLowerCase() == 'success'
                          ? Colors.green
                          : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildStatusHistory(TransactionModel transaction) {
    final histories = transaction.statusHistories;

    return _sectionCard(
      title: 'Riwayat Status Pesanan',
      icon: Icons.timeline,
      child: histories.isEmpty
          ? const Text('Belum ada riwayat status.')
          : Column(
              children: histories.map((history) {
                final status = history['status']?.toString() ?? '-';
                final notes = history['notes']?.toString() ?? '-';
                final date = DateTime.tryParse(
                  history['created_at']?.toString() ?? '',
                );

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.circle,
                    size: 12,
                    color: _statusColor(status),
                  ),
                  title: Text(
                    _statusLabel(status),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('$notes\n${_formatDate(date)}'),
                  isThreeLine: true,
                );
              }).toList(),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transaction = _transaction;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        backgroundColor: const Color(0xFFC62828),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadTransaction,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang detail',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat detail transaksi.\n$_errorMessage',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _loadTransaction,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : transaction == null
          ? const Center(child: Text('Data transaksi tidak ditemukan.'))
          : RefreshIndicator(
              onRefresh: _loadTransaction,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildOrderInformation(transaction),
                  _buildStatusManagement(transaction),
                  _buildOrderItems(transaction),
                  _buildPaymentSummary(transaction),
                  _buildPaymentHistory(transaction),
                  _buildStatusHistory(transaction),
                ],
              ),
            ),
    );
  }
}
