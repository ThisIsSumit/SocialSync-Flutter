import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/models/auth_models.dart';
import 'package:social_sync/providers/auth_provider.dart';
import 'package:social_sync/providers/reports_provider.dart';
import 'package:social_sync/screens/auth/login_screen.dart';
import 'package:social_sync/screens/reports/reports_screen.dart';
import 'package:social_sync/services/api_exceptions.dart';
import 'package:social_sync/services/api_service.dart';
import 'package:social_sync/services/token_storage_service.dart';

class FakeTokenStorageService extends TokenStorageService {
  String? _token;

  FakeTokenStorageService({String? token}) : _token = token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }

  @override
  Future<String?> readToken() async {
    return _token;
  }

  @override
  Future<void> clearToken() async {
    _token = null;
  }
}

class FakeAuthApiService extends ApiService {
  @override
  Future<Map<String, dynamic>> getProfile() async {
    return {
      'id': 1,
      'email': 'user@example.com',
      'firstName': 'John',
      'lastName': 'Doe',
    };
  }
}

class MfaRequiredApiService extends FakeAuthApiService {
  @override
  Future<LoginResponse> login(
    String email,
    String password, {
    String? mfaCode,
  }) async {
    throw const MfaRequiredException('MFA code required');
  }

  @override
  Future<MfaChallengeResponse> createMfaChallenge({
    required String email,
    required String password,
  }) async {
    return MfaChallengeResponse(
      message: 'MFA code generated',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
  }
}

void main() {
  testWidgets('login shows MFA sheet when API requires MFA', (
    WidgetTester tester,
  ) async {
    final authProvider = AuthProvider(
      apiService: MfaRequiredApiService(),
      tokenStorageService: FakeTokenStorageService(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Pass123!');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Multi-Factor Authentication'), findsOneWidget);
    expect(find.byKey(const Key('sendMfaCodeButton')), findsOneWidget);
  });

  testWidgets('reports screen validates date inputs before generate', (
    WidgetTester tester,
  ) async {
    final authProvider = AuthProvider(
      apiService: FakeAuthApiService(),
      tokenStorageService: FakeTokenStorageService(token: 'jwt-token'),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => ReportsProvider()),
        ],
        child: const MaterialApp(home: ReportsScreen()),
      ),
    );

    await tester.tap(find.byKey(const Key('generateReportButton')));
    await tester.pump();

    expect(
      find.text('Please select both start and end dates.'),
      findsOneWidget,
    );
  });
}
