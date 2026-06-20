import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  AppUser? _user;
  String? _token;
  bool _isLoading = false;

  AppUser? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null;
  bool get isLoading => _isLoading;

  Future<void> tryAutoLogin() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) return;

    _token = token;
    _user = AppUser(
      id: await _storage.read(key: 'user_id') ?? '',
      name: await _storage.read(key: 'user_name') ?? '',
      email: await _storage.read(key: 'user_email') ?? '',
      balance: int.tryParse(await _storage.read(key: 'user_balance') ?? '0') ?? 0,
    );
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await ApiService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      await _saveSession(data);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login({required String email, required String password}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await ApiService.login(email: email, password: password);
      await _saveSession(data);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    _token = data['token'];
    _user = AppUser.fromJson(data);

    await _storage.write(key: 'jwt_token', value: _token);
    await _storage.write(key: 'user_id', value: _user!.id);
    await _storage.write(key: 'user_name', value: _user!.name);
    await _storage.write(key: 'user_email', value: _user!.email);
    await _storage.write(key: 'user_balance', value: _user!.balance.toString());

    notifyListeners();
  }

  Future<void> updateBalance(int newBalance) async {
    if (_user == null) return;
    _user = AppUser(
      id: _user!.id,
      name: _user!.name,
      email: _user!.email,
      balance: newBalance,
    );
    await _storage.write(key: 'user_balance', value: newBalance.toString());
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    await _storage.deleteAll();
    notifyListeners();
  }
}