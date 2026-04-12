class LoginRequest {
  final String email;
  final String password;
  final String? mfaCode;

  const LoginRequest({
    required this.email,
    required this.password,
    this.mfaCode,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    if (mfaCode != null && mfaCode!.trim().isNotEmpty) 'mfaCode': mfaCode,
  };
}

class LoginResponse {
  final String token;
  final String type;
  final int userId;
  final String email;
  final String? firstName;
  final String? lastName;

  const LoginResponse({
    required this.token,
    required this.type,
    required this.userId,
    required this.email,
    this.firstName,
    this.lastName,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: _asString(json['token']),
      type: _asString(json['type'], fallback: 'Bearer'),
      userId: _asInt(json['userId']),
      email: _asString(json['email']),
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
    );
  }
}

class MfaChallengeRequest {
  final String email;
  final String password;

  const MfaChallengeRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

class MfaChallengeResponse {
  final String message;
  final DateTime expiresAt;

  const MfaChallengeResponse({required this.message, required this.expiresAt});

  factory MfaChallengeResponse.fromJson(Map<String, dynamic> json) {
    final expiresRaw = json['expiresAt']?.toString();
    final parsed = expiresRaw != null ? DateTime.tryParse(expiresRaw) : null;

    return MfaChallengeResponse(
      message: _asString(json['message'], fallback: 'MFA code generated'),
      expiresAt: parsed ?? DateTime.now().add(const Duration(minutes: 5)),
    );
  }
}

class MfaToggleRequest {
  final bool enabled;

  const MfaToggleRequest({required this.enabled});

  Map<String, dynamic> toJson() => {'enabled': enabled};
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

String _asString(dynamic value, {String fallback = ''}) {
  final str = value?.toString();
  if (str == null || str.isEmpty) return fallback;
  return str;
}
