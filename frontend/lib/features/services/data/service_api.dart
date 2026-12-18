import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/network/token_storage.dart';
import '../domain/service_model.dart';

class ServiceApi {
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

  Future<List<ServiceModel>> getServices() async {
    final response = await http.get(
      Uri.parse(ApiConfig.services),
      headers: await _getHeaders(),
    );

    final responseData = await _decodeResponse(response);
    final data = responseData['data'];

    if (data is! List) {
      throw Exception('Format daftar layanan tidak valid.');
    }

    return data.map((item) {
      return ServiceModel.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Future<ServiceModel> getServiceById(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.services}/$id'),
      headers: await _getHeaders(),
    );

    final responseData = await _decodeResponse(response);

    return ServiceModel.fromJson(
      Map<String, dynamic>.from(responseData['data'] as Map),
    );
  }

  Future<ServiceModel> createService({
    required String name,
    String? description,
    required double price,
    required String unit,
    required int estimatedDays,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.services),
      headers: await _getHeaders(),
      body: jsonEncode({
        'name': name.trim(),
        'description': description?.trim(),
        'price': price,
        'unit': unit,
        'estimated_days': estimatedDays,
      }),
    );

    final responseData = await _decodeResponse(response);

    return ServiceModel.fromJson(
      Map<String, dynamic>.from(responseData['data'] as Map),
    );
  }

  Future<ServiceModel> updateService({
    required int id,
    required String name,
    String? description,
    required double price,
    required String unit,
    required int estimatedDays,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.services}/$id'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'name': name.trim(),
        'description': description?.trim(),
        'price': price,
        'unit': unit,
        'estimated_days': estimatedDays,
      }),
    );

    final responseData = await _decodeResponse(response);

    return ServiceModel.fromJson(
      Map<String, dynamic>.from(responseData['data'] as Map),
    );
  }

  Future<void> updateServiceStatus({
    required int id,
    required bool isActive,
  }) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.services}/$id/status'),
      headers: await _getHeaders(),
      body: jsonEncode({'is_active': isActive}),
    );

    await _decodeResponse(response);
  }
}
