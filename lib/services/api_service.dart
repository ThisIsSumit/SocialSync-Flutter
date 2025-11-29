import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:8080/api';
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // Auth endpoints
  Future<Map<String, dynamic>> signUp(String email, String password, 
      {String? firstName, String? lastName}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to sign up: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  // Profile endpoints
  Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get profile');
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/profile'),
      headers: _headers,
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update profile');
    }
  }

  // Social Media Accounts
  Future<List<dynamic>> getAccounts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/accounts'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get accounts');
    }
  }

  Future<Map<String, dynamic>> connectAccount({
    required String platform,
    required String accessToken,
    String? accountId,
    String? accountName,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/accounts'),
      headers: _headers,
      body: jsonEncode({
        'platform': platform,
        'accessToken': accessToken,
        'accountId': accountId,
        'accountName': accountName,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to connect account');
    }
  }

  Future<void> disconnectAccount(int accountId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/accounts/$accountId'),
      headers: _headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to disconnect account');
    }
  }

  // Posts
  Future<List<dynamic>> getPosts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/posts'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get posts');
    }
  }

  Future<Map<String, dynamic>> schedulePost({
    required int accountId,
    required String content,
    String? mediaUrl,
    required DateTime scheduledTime,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/posts'),
      headers: _headers,
      body: jsonEncode({
        'accountId': accountId,
        'content': content,
        'mediaUrl': mediaUrl,
        'scheduledTime': scheduledTime.toIso8601String(),
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to schedule post');
    }
  }

  Future<void> deletePost(int postId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/posts/$postId'),
      headers: _headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete post');
    }
  }

  // Analytics
  Future<List<dynamic>> getAnalytics() async {
    final response = await http.get(
      Uri.parse('$baseUrl/analytics'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get analytics');
    }
  }

  // Support
  Future<Map<String, dynamic>> createSupportTicket({
    required String subject,
    required String description,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/support'),
      headers: _headers,
      body: jsonEncode({
        'subject': subject,
        'description': description,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create support ticket');
    }
  }

  Future<List<String>> getFAQs() async {
    final response = await http.get(
      Uri.parse('$baseUrl/support/faqs'),
    );

    if (response.statusCode == 200) {
      return List<String>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get FAQs');
    }
  }
}
