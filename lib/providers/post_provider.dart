import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_sync/models/scheduled_post.dart';
import 'package:social_sync/services/api_service.dart';

class PostProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<ScheduledPost> _posts = [];
  bool _isLoading = false;

  List<ScheduledPost> get posts => _posts;
  bool get isLoading => _isLoading;

  Future<void> loadPosts(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      _apiService.setToken(token);
      final response = await _apiService.getPosts();
      _posts = response.map((json) => ScheduledPost.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> schedulePost({
    required int accountId,
    required String content,
    String? mediaUrl,
    required DateTime scheduledTime,
  }) async {
    try {
      await _apiService.schedulePost(
        accountId: accountId,
        content: content,
        mediaUrl: mediaUrl,
        scheduledTime: scheduledTime,
      );
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token != null) {
        await loadPosts(token);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePost(int postId) async {
    try {
      await _apiService.deletePost(postId);
      _posts.removeWhere((post) => post.id == postId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}