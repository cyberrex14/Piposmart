
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/network/token_storage.dart';

class DashboardService {
  final TokenStorage _tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> getSummary() async {
    final token = await _tokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    final response = await http.get(
      Uri.parse(ApiConfig.dashboard),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final responseData =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 401) {
      throw Exception('Sesi login berakhir. Silakan login kembali.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Gagal mengambil data dashboard.',
      );
    }

    final data = responseData['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception('Format data dashboard tidak valid.');
    }

    return data;
  }
}
