import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';

class WalletProvider extends ChangeNotifier {
  List<AppTransaction> _history = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AppTransaction> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<int?> refreshBalance(String token) async {
    try {
      return await ApiService.getBalance(token);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> transfer({
    required String token,
    required String recipient,
    required int amount,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await ApiService.transfer(token: token, recipient: recipient, amount: amount);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadHistory(String token) async {
    _isLoading = true;
    notifyListeners();
    try {
      final raw = await ApiService.getHistory(token);
      _history = raw.map((json) => AppTransaction.fromJson(json)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}