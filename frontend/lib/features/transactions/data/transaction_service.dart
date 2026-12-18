import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/network/token_storage.dart';
import '../domain/transaction_model.dart';

class TransactionService {
  final TokenStorage _tokenStorage = TokenStorage();

  Future<Map<String, String>> _headers() async {
    final token = await _tokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  dynamic _decodeResponse(http.Response response) {
    if (response.statusCode == 401) {
      throw Exception('Sesi login berakhir. Silakan login kembali.');
    }

    final dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw Exception('Format respons server tidak valid.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons server tidak sesuai.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        decoded['message']?.toString() ??
            'Permintaan transaksi gagal. HTTP ${response.statusCode}',
      );
    }

    if (decoded['success'] != true) {
      throw Exception(
        decoded['message']?.toString() ?? 'Permintaan transaksi gagal.',
      );
    }

    return decoded['data'];
  }

  Future<List<TransactionModel>> getTransactions() async {
    final response = await http.get(
      Uri.parse(ApiConfig.orders),
      headers: await _headers(),
    );

    final data = _decodeResponse(response);

    if (data is! List) {
      throw Exception('Format daftar transaksi tidak valid.');
    }

    return data
        .map(
          (item) => TransactionModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<TransactionModel> getTransactionById(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.orders}/$id'),
      headers: await _headers(),
    );

    final data = _decodeResponse(response);

    return TransactionModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<TransactionModel> createTransaction({
    required int customerId,
    required List<Map<String, dynamic>> details,
    double discount = 0,
    DateTime? pickupDate,
    String? notes,
  }) async {
    final body = {
      'customer_id': customerId,
      'details': details,
      'discount': discount.toStringAsFixed(2),
      'pickup_date': pickupDate?.toUtc().toIso8601String(),
      'notes': notes,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.orders),
      headers: await _headers(),
      body: jsonEncode(body),
    );

    final data = _decodeResponse(response);

    return TransactionModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<PaymentModel> addPayment({
    required int orderId,
    required double amount,
    required String paymentMethod,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.orders}/$orderId/payments'),
      headers: await _headers(),
      body: jsonEncode({
        'amount': amount.toStringAsFixed(2),
        'payment_method': paymentMethod,
      }),
    );

    final data = _decodeResponse(response);

    return PaymentModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<List<PaymentModel>> getPayments(int orderId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.orders}/$orderId/payments'),
      headers: await _headers(),
    );

    final data = _decodeResponse(response);

    if (data is! List) {
      throw Exception('Format riwayat pembayaran tidak valid.');
    }

    return data
        .map((item) => PaymentModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> updateTransactionStatus({
    required int orderId,
    required String status,
    String? notes,
  }) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.orders}/$orderId/status'),
      headers: await _headers(),
      body: jsonEncode({'status': status, 'notes': notes}),
    );

    _decodeResponse(response);
  }
}
