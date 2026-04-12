import 'package:flutter/material.dart';
import 'package:social_sync/models/social_account.dart';
import 'package:social_sync/services/api_service.dart';
import 'package:social_sync/services/token_storage_service.dart';

class AccountProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final TokenStorageService _tokenStorageService = TokenStorageService();
  List<SocialAccount> _accounts = [];
  bool _isLoading = false;

  List<SocialAccount> get accounts => _accounts;
  bool get isLoading => _isLoading;

  Future<void> loadAccounts(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      _apiService.setToken(token);
      final response = await _apiService.getAccounts();
      _accounts = response.map((json) => SocialAccount.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> connectAccount({
    required String platform,
    required String accessToken,
    String? accountId,
    String? accountName,
  }) async {
    try {
      await _apiService.connectAccount(
        platform: platform,
        accessToken: accessToken,
        accountId: accountId,
        accountName: accountName,
      );
      // Reload accounts after connecting
      final token = await _tokenStorageService.readToken();
      if (token != null) {
        await loadAccounts(token);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> disconnectAccount(int accountId) async {
    try {
      await _apiService.disconnectAccount(accountId);
      _accounts.removeWhere((account) => account.id == accountId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
