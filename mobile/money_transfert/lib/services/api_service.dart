import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  // 10.0.2.2 = adresse spéciale pour joindre le localhost du PC depuis l'émulateur Android
  static const String baseUrl = "http://10.0.2.2:8081/api";

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "phone": phone,
        "password": password,
      }),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );
    return _handleResponse(response);
  }

  static Future<int> getBalance(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/wallet/balance"),
      headers: _authHeaders(token),
    );
    final data = _handleResponse(response);
    return data['balance'];
  }

  static Future<Map<String, dynamic>> transfer({
    required String token,
    required String recipient,
    required int amount,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/transfers"),
      headers: _authHeaders(token),
      body: jsonEncode({"recipient": recipient, "amount": amount}),
    );
    return _handleResponse(response);
  }

  static Future<List<dynamic>> getHistory(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/transfers/history"),
      headers: _authHeaders(token),
    );
    if (response.statusCode >= 400) {
      throw ApiException("Erreur lors du chargement de l'historique");
    }
    return response.body.isEmpty ? [] : jsonDecode(response.body);
  }

  static Map<String, String> _authHeaders(String token) => {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      };

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      throw ApiException(data['message'] ?? "Une erreur est survenue");
    }
  }
}
