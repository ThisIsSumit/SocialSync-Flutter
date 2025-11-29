import 'package:flutter/material.dart';
import 'package:social_sync/models/analytics.dart';
import 'package:social_sync/services/api_service.dart';

class AnalyticsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Analytics> _analytics = [];
  bool _isLoading = false;

  List<Analytics> get analytics => _analytics;
  bool get isLoading => _isLoading;

  Future<void> loadAnalytics(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      _apiService.setToken(token);
      final response = await _apiService.getAnalytics();
      _analytics = response.map((json) => Analytics.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
