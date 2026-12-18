class ApiConfig {
  static const String baseUrl = 'http://localhost:8081/api/v1';

  static const String login = '$baseUrl/auth/login';
  static const String profile = '$baseUrl/auth/me';
  static const String dashboard = '$baseUrl/dashboard/summary';
  static const String customers = '$baseUrl/customers';
  static const String services = '$baseUrl/services';
  static const String orders = '$baseUrl/orders';
}
