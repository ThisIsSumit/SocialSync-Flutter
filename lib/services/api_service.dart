import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:social_sync/models/auth_models.dart';
import 'package:social_sync/models/report_models.dart';
import 'package:social_sync/services/api_exceptions.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8080/api';
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // Auth endpoints
  Future<Map<String, dynamic>> signUp(
    String email,
    String password, {
    String? firstName,
    String? lastName,
  }) async {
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
      return _decodeJsonObject(response.body);
    }
    throw ApiException(
      _extractErrorMessage(response.body, fallback: 'Failed to sign up'),
      statusCode: response.statusCode,
    );
  }

  Future<LoginResponse> login(
    String email,
    String password, {
    String? mfaCode,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
        LoginRequest(
          email: email,
          password: password,
          mfaCode: mfaCode,
        ).toJson(),
      ),
    );

    if (response.statusCode == 200) {
      return LoginResponse.fromJson(_decodeJsonObject(response.body));
    }

    final message = _extractErrorMessage(
      response.body,
      fallback: 'Failed to login',
    );
    if (response.statusCode == 400 &&
        message.toLowerCase() == 'mfa code required') {
      throw MfaRequiredException(message, statusCode: response.statusCode);
    }
    throw _buildApiException(response);
  }

  Future<MfaChallengeResponse> createMfaChallenge({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/mfa/challenge'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
        MfaChallengeRequest(email: email, password: password).toJson(),
      ),
    );

    if (response.statusCode == 200) {
      return MfaChallengeResponse.fromJson(_decodeJsonObject(response.body));
    }
    throw _buildApiException(response);
  }

  Future<String> toggleMfa(bool enabled) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/mfa/toggle'),
      headers: _headers,
      body: jsonEncode(MfaToggleRequest(enabled: enabled).toJson()),
    );

    if (response.statusCode == 200) {
      final decoded = _decodeJson(response.body);
      if (decoded is String) {
        return decoded;
      }
      if (decoded is Map<String, dynamic>) {
        return decoded['message']?.toString() ??
            (enabled ? 'MFA enabled' : 'MFA disabled');
      }
      return enabled ? 'MFA enabled' : 'MFA disabled';
    }
    throw _buildApiException(response);
  }

  Future<ReportCsvResponse> downloadReportsCsv({
    required DateTime startDate,
    required DateTime endDate,
    bool analyticsReport = false,
  }) async {
    final endpoint = analyticsReport ? 'analytics/reports' : 'reports';
    final uri = Uri.parse('$baseUrl/$endpoint').replace(
      queryParameters: {
        'startDate': _formatDateOnly(startDate),
        'endDate': _formatDateOnly(endDate),
      },
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final fileName =
          _extractFilename(response.headers['content-disposition']) ??
          'social-report-${_formatDateOnly(startDate)}-to-${_formatDateOnly(endDate)}.csv';

      return ReportCsvResponse(
        bytes: Uint8List.fromList(response.bodyBytes),
        fileName: fileName,
      );
    }

    throw _buildApiException(response);
  }

  // Profile endpoints
  Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return _decodeJsonObject(response.body);
    }
    throw ApiException(
      'Failed to get profile',
      statusCode: response.statusCode,
    );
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
      return _decodeJsonObject(response.body);
    }
    throw ApiException(
      'Failed to update profile',
      statusCode: response.statusCode,
    );
  }

  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/profile/change-password'),
      headers: _headers,
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    if (response.statusCode == 200) {
      final decoded = _decodeJson(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded['message']?.toString() ??
            'Password changed successfully';
      }
      return 'Password changed successfully';
    }
    throw _buildApiException(response);
  }

  Future<Map<String, dynamic>> getNotificationPreferences() async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile/notifications'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return _decodeJsonObject(response.body);
    }
    throw ApiException(
      'Failed to get notification preferences',
      statusCode: response.statusCode,
    );
  }

  Future<Map<String, dynamic>> updateNotificationPreferences({
    required Map<String, bool> preferences,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/profile/notifications'),
      headers: _headers,
      body: jsonEncode(preferences),
    );

    if (response.statusCode == 200) {
      return _decodeJsonObject(response.body);
    }
    throw _buildApiException(response);
  }

  // Social Media Accounts
  Future<List<dynamic>> getAccounts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/accounts'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final decoded = _decodeJson(response.body);
      if (decoded is List<dynamic>) return decoded;
      return <dynamic>[];
    }
    throw ApiException(
      'Failed to get accounts',
      statusCode: response.statusCode,
    );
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
      return _decodeJsonObject(response.body);
    }
    throw ApiException(
      'Failed to connect account',
      statusCode: response.statusCode,
    );
  }

  Future<void> disconnectAccount(int accountId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/accounts/$accountId'),
      headers: _headers,
    );

    if (response.statusCode != 204) {
      throw ApiException(
        'Failed to disconnect account',
        statusCode: response.statusCode,
      );
    }
  }

  // Posts
  Future<List<dynamic>> getPosts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/posts'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final decoded = _decodeJson(response.body);
      if (decoded is List<dynamic>) return decoded;
      return <dynamic>[];
    }
    throw ApiException('Failed to get posts', statusCode: response.statusCode);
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
      return _decodeJsonObject(response.body);
    }
    throw ApiException(
      'Failed to schedule post',
      statusCode: response.statusCode,
    );
  }

  Future<void> deletePost(int postId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/posts/$postId'),
      headers: _headers,
    );

    if (response.statusCode != 204) {
      throw ApiException(
        'Failed to delete post',
        statusCode: response.statusCode,
      );
    }
  }

  // Analytics
  Future<List<dynamic>> getAnalytics() async {
    final response = await http.get(
      Uri.parse('$baseUrl/analytics'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final decoded = _decodeJson(response.body);
      if (decoded is List<dynamic>) return decoded;
      return <dynamic>[];
    }
    throw ApiException(
      'Failed to get analytics',
      statusCode: response.statusCode,
    );
  }

  // Support
  Future<Map<String, dynamic>> createSupportTicket({
    required String subject,
    required String description,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/support'),
      headers: _headers,
      body: jsonEncode({'subject': subject, 'description': description}),
    );

    if (response.statusCode == 200) {
      return _decodeJsonObject(response.body);
    }
    throw ApiException(
      'Failed to create support ticket',
      statusCode: response.statusCode,
    );
  }

  Future<List<String>> getFAQs() async {
    final response = await http.get(Uri.parse('$baseUrl/support/faqs'));

    if (response.statusCode == 200) {
      final decoded = _decodeJson(response.body);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
      return <String>[];
    }
    throw ApiException('Failed to get FAQs', statusCode: response.statusCode);
  }

  String _formatDateOnly(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  dynamic _decodeJson(String body) {
    try {
      if (body.trim().isEmpty) return null;
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _decodeJsonObject(String body) {
    final decoded = _decodeJson(body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{};
  }

  String _extractErrorMessage(String body, {required String fallback}) {
    final decoded = _decodeJson(body);
    if (decoded is Map<String, dynamic>) {
      final message = decoded['message']?.toString();
      if (message != null && message.isNotEmpty) {
        return message;
      }

      final validationErrors = decoded['errors'];
      if (validationErrors is Map<String, dynamic> &&
          validationErrors.isNotEmpty) {
        return validationErrors.values.first.toString();
      }
    }
    if (decoded is String && decoded.isNotEmpty) {
      return decoded;
    }
    return fallback;
  }

  ApiException _buildApiException(http.Response response) {
    final decoded = _decodeJson(response.body);
    if (decoded is Map<String, dynamic>) {
      final message = _extractErrorMessage(
        response.body,
        fallback: 'Request failed with status ${response.statusCode}',
      );

      final validationErrorsRaw = decoded['errors'];
      if (validationErrorsRaw is Map<String, dynamic>) {
        final normalized = validationErrorsRaw.map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
        return ValidationException(
          message: message,
          statusCode: response.statusCode,
          errors: normalized,
        );
      }

      return ApiException(message, statusCode: response.statusCode);
    }

    if (decoded is String && decoded.isNotEmpty) {
      return ApiException(decoded, statusCode: response.statusCode);
    }

    return ApiException(
      'Request failed with status ${response.statusCode}',
      statusCode: response.statusCode,
    );
  }

  String? _extractFilename(String? contentDisposition) {
    if (contentDisposition == null || contentDisposition.isEmpty) {
      return null;
    }

    final regex = RegExp(r'filename="?([^";]+)"?');
    final match = regex.firstMatch(contentDisposition);
    return match?.group(1);
  }
}
