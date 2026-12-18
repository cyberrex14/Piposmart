
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/network/token_storage.dart';

class AuthService {
  final TokenStorage _tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      final responseData =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          responseData['message'] ?? 'Login gagal.',
        );
      }

      if (responseData['success'] != true) {
        throw Exception(
          responseData['message'] ?? 'Login gagal.',
        );
      }

      final data = responseData['data'] as Map<String, dynamic>;
      final token = data['token'] as String?;

      if (token == null || token.isEmpty) {
        throw Exception('Token autentikasi tidak ditemukan.');
      }

      await _tokenStorage.saveToken(token);

      return responseData;
    } on FormatException {
      throw Exception('Format respons server tidak valid.');
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception('Tidak dapat terhubung ke server.');
    }
  }

  Future<void> logout() async {
    await _tokenStorage.deleteToken();
  }

  Future<bool> isLoggedIn() async {
    return await _tokenStorage.hasToken();
  }
}

