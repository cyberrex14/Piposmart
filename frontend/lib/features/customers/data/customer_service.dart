import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/network/token_storage.dart';
import '../domain/customer_model.dart';

class CustomerService {
  final TokenStorage _tokenStorage = TokenStorage();

  Future<Map<String, String>> _getHeaders() async {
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

  Future<Map<String, dynamic>> _decodeResponse(http.Response response) async {
    final Map<String, dynamic> responseData;

    try {
      responseData = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw Exception('Format respons server tidak valid.');
    }

    if (response.statusCode == 401) {
      throw Exception('Sesi login berakhir. Silakan login kembali.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Permintaan gagal diproses.');
    }

    return responseData;
  }

  Future<List<CustomerModel>> getCustomers() async {
    final response = await http.get(
      Uri.parse(ApiConfig.customers),
      headers: await _getHeaders(),
    );

    final responseData = await _decodeResponse(response);
    final data = responseData['data'];

    if (data is! List) {
      throw Exception('Format daftar pelanggan tidak valid.');
    }

    return data.map((item) {
      return CustomerModel.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Future<CustomerModel> getCustomerById(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.customers}/$id'),
      headers: await _getHeaders(),
    );

    final responseData = await _decodeResponse(response);

    return CustomerModel.fromJson(
      Map<String, dynamic>.from(responseData['data'] as Map),
    );
  }

  Future<CustomerModel> createCustomer({
    required String name,
    required String phone,
    String? address,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.customers),
      headers: await _getHeaders(),
      body: jsonEncode({
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address?.trim(),
      }),
    );

    final responseData = await _decodeResponse(response);

    return CustomerModel.fromJson(
      Map<String, dynamic>.from(responseData['data'] as Map),
    );
  }

  Future<void> updateCustomer({
    required int id,
    required String name,
    required String phone,
    String? address,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.customers}/$id'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address?.trim(),
      }),
    );

    await _decodeResponse(response);
  }

  Future<void> updateCustomerStatus({
    required int id,
    required bool isActive,
  }) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.customers}/$id/status'),
      headers: await _getHeaders(),
      body: jsonEncode({'is_active': isActive}),
    );

    await _decodeResponse(response);
  }
}
