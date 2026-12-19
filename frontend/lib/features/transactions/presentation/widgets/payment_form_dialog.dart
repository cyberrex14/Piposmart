import 'package:material_ui/material_ui.dart';

import '../../data/transaction_service.dart';
import '../../domain/transaction_model.dart';

class PaymentFormDialog extends StatefulWidget {
  final TransactionModel transaction;

  const PaymentFormDialog({super.key, required this.transaction});

  @override
  State<PaymentFormDialog> createState() => _PaymentFormDialogState();
}

class _PaymentFormDialogState extends State<PaymentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final TransactionService _transactionService = TransactionService();

  String _paymentType = 'dp';
  String _paymentMethod = 'cash';
  bool _isSaving = false;
  String? _errorMessage;

  double get _paidAmount {
    return widget.transaction.payments
        .where((payment) => payment.paymentStatus.toLowerCase() == 'success')
        .fold<double>(0, (total, payment) => total + payment.amount);
  }

  double get _remainingAmount {
    return (widget.transaction.totalAmount - _paidAmount)
        .clamp(0.0, double.infinity)
        .toDouble();
  }

  String _formatRupiah(double amount) {
    final value = amount.round().toString();
    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp$formatted';
  }

  double? _parseAmount(String value) {
    final normalized = value.replaceAll('.', '').replaceAll(',', '').trim();
    return double.tryParse(normalized);
  }

  @override
  void initState() {
    super.initState();

    if (_remainingAmount > 0) {
      _amountController.text = _remainingAmount.round().toString();
      _paymentType = 'pelunasan';
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nominal pembayaran wajib diisi.';
    }

    final amount = _parseAmount(value);

    if (amount == null || amount <= 0) {
      return 'Masukkan nominal pembayaran yang valid.';
    }

    if (amount > _remainingAmount) {
      return 'Pembayaran melebihi sisa tagihan.';
    }

    if (amount != amount.roundToDouble()) {
      return 'Nominal pembayaran harus berupa bilangan bulat.';
    }

    return null;
  }

  void _selectPaymentType(String? value) {
    if (value == null) return;

    setState(() {
      _paymentType = value;
      _errorMessage = null;

      if (value == 'pelunasan') {
        _amountController.text = _remainingAmount.round().toString();
      } else {
        _amountController.clear();
      }
    });
  }

  Future<void> _submitPayment() async {
    if (_isSaving || _remainingAmount <= 0) return;

    if (!_formKey.currentState!.validate()) return;

    final amount = _parseAmount(_amountController.text);

    if (amount == null) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await _transactionService.addPayment(
        orderId: widget.transaction.id,
        amount: amount,
        paymentMethod: _paymentMethod,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isSaving = false;
      });
    }
  }

  Widget _buildInfoRow(String label, double amount, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: emphasize ? Colors.black : Colors.grey.shade700,
                fontWeight: emphasize ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            _formatRupiah(amount),
            style: TextStyle(
              fontWeight: emphasize ? FontWeight.bold : FontWeight.w500,
              color: emphasize ? const Color(0xFFC62828) : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 500;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Catat Pembayaran',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.pop(context, false),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.transaction.orderCode,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F9F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          'Total Tagihan',
                          widget.transaction.totalAmount,
                        ),
                        _buildInfoRow('Sudah Dibayar', _paidAmount),
                        const Divider(height: 20),
                        _buildInfoRow(
                          'Sisa Pembayaran',
                          _remainingAmount,
                          emphasize: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Jenis Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _paymentType,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.payment),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'dp',
                        child: Text('Pembayaran DP'),
                      ),
                      DropdownMenuItem(
                        value: 'pelunasan',
                        child: Text('Pelunasan'),
                      ),
                    ],
                    onChanged: _isSaving ? null : _selectPaymentType,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Nominal Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amountController,
                    enabled: !_isSaving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: false,
                    ),
                    decoration: const InputDecoration(
                      prefixText: 'Rp ',
                      hintText: 'Contoh: 50000',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.money),
                    ),
                    validator: _validateAmount,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Maksimal pembayaran: ${_formatRupiah(_remainingAmount)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Metode Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _paymentMethod,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'cash', child: Text('Tunai')),
                      DropdownMenuItem(
                        value: 'transfer',
                        child: Text('Transfer'),
                      ),
                      DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                    ],
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() {
                                _paymentMethod = value;
                              });
                            }
                          },
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade800),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  if (isCompact)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton(
                          onPressed: _isSaving || _remainingAmount <= 0
                              ? null
                              : _submitPayment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC62828),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Simpan Pembayaran'),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.pop(context, false),
                          child: const Text('Batal'),
                        ),
                      ],
                    )
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.pop(context, false),
                          child: const Text('Batal'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _isSaving || _remainingAmount <= 0
                              ? null
                              : _submitPayment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC62828),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Simpan Pembayaran'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
