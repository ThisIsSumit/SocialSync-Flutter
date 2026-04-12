import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_sync/models/auth_models.dart';
import 'package:social_sync/models/user.dart';
import 'package:social_sync/services/api_service.dart';
import 'package:social_sync/services/token_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  final TokenStorageService _tokenStorageService;
  String? _token;
  User? _user;
  bool _isLoading = false;
  bool _isMfaEnabled = false;

  bool get isAuthenticated => _token != null;
  String? get token => _token;
  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isMfaEnabled => _isMfaEnabled;

  AuthProvider({
    ApiService? apiService,
    TokenStorageService? tokenStorageService,
  }) : _apiService = apiService ?? ApiService(),
       _tokenStorageService = tokenStorageService ?? TokenStorageService() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _isMfaEnabled = prefs.getBool('mfa_enabled') ?? false;

    _token = await _tokenStorageService.readToken();
    if (_token != null) {
      _apiService.setToken(_token);
      await loadUser();
    }
    notifyListeners();
  }

  Future<void> signUp(
    String email,
    String password, {
    String? firstName,
    String? lastName,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.signUp(
        email,
        password,
        firstName: firstName,
        lastName: lastName,
      );

      _token = response['token'];
      _user = User(
        id: response['userId'] as int,
        email: response['email']?.toString() ?? '',
        firstName: response['firstName']?.toString(),
        lastName: response['lastName']?.toString(),
      );

      await _tokenStorageService.saveToken(_token!);
      _apiService.setToken(_token);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password, {String? mfaCode}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.login(
        email,
        password,
        mfaCode: mfaCode,
      );

      _token = response.token;
      _user = User(
        id: response.userId,
        email: response.email,
        firstName: response.firstName,
        lastName: response.lastName,
      );

      await _tokenStorageService.saveToken(_token!);
      _apiService.setToken(_token);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<MfaChallengeResponse> sendMfaCode({
    required String email,
    required String password,
  }) {
    return _apiService.createMfaChallenge(email: email, password: password);
  }

  Future<String> toggleMfa({required bool enabled}) async {
    final message = await _apiService.toggleMfa(enabled);
    _isMfaEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mfa_enabled', enabled);
    notifyListeners();
    return message;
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

  Future<String> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
  }) async {
    try {
      await _apiService.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
      );
      await loadUser();
      return 'Profile updated successfully';
    } catch (e) {
      rethrow;
    }
  }

  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      return await _apiService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getNotificationPreferences() async {
    try {
      return await _apiService.getNotificationPreferences();
    } catch (e) {
      // Return default preferences if API fails
      return {
        'emailNotifications': true,
        'pushNotifications': true,
        'weeklyDigest': true,
        'postComments': true,
        'postLikes': true,
        'newFollowers': true,
        'promotions': false,
      };
    }
  }

  Future<String> updateNotificationPreferences(
    Map<String, bool> preferences,
  ) async {
    try {
      await _apiService.updateNotificationPreferences(preferences: preferences);
      final prefs = await SharedPreferences.getInstance();
      preferences.forEach((key, value) {
        prefs.setBool('notification_$key', value);
      });
      return 'Notification preferences updated';
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    await _tokenStorageService.clearToken();
    _apiService.setToken(null);
    notifyListeners();
  }
}
