import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_sync/models/user.dart';
import 'package:social_sync/services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  String? _token;
  User? _user;
  bool _isLoading = false;

  bool get isAuthenticated => _token != null;
  User? get user => _user;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    if (_token != null) {
      _apiService.setToken(_token);
      await loadUser();
    }
    notifyListeners();
  }

  Future<void> signUp(String email, String password, 
      {String? firstName, String? lastName}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.signUp(
        email, password,
        firstName: firstName,
        lastName: lastName,
      );
      
      _token = response['token'];
      _user = User(
        id: response['userId'],
        email: response['email'],
        firstName: response['firstName'],
        lastName: response['lastName'],
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      _apiService.setToken(_token);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.login(email, password);
      
      _token = response['token'];
      _user = User(
        id: response['userId'],
        email: response['email'],
        firstName: response['firstName'],
        lastName: response['lastName'],
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      _apiService.setToken(_token);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUser() async {
    try {
      final response = await _apiService.getProfile();
      _user = User.fromJson(response);
      notifyListeners();
    } catch (e) {
      // Token might be invalid
      await logout();
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _apiService.setToken(null);
    notifyListeners();
  }
}
