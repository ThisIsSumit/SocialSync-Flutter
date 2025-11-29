// models/social_account.dart
import 'package:flutter/material.dart';

class SocialAccount {
  final int id;
  final String platform;
  final String accountName;
  final String? accountId;
  final bool isActive;
  final DateTime connectedAt;

  SocialAccount({
    required this.id,
    required this.platform,
    required this.accountName,
    this.accountId,
    required this.isActive,
    required this.connectedAt,
  });

  factory SocialAccount.fromJson(Map<String, dynamic> json) {
    return SocialAccount(
      id: json['id'],
      platform: json['platform'],
      accountName: json['accountName'] ?? '',
      accountId: json['accountId'],
      isActive: json['isActive'] ?? true,
      connectedAt: DateTime.parse(json['connectedAt']),
    );
  }

  IconData get platformIcon {
    switch (platform.toLowerCase()) {
      case 'facebook':
        return Icons.facebook;
      case 'twitter':
        return Icons.close; // Use Twitter icon
      case 'instagram':
        return Icons.camera_alt;
      case 'linkedin':
        return Icons.work;
      default:
        return Icons.public;
    }
  }

  Color get platformColor {
    switch (platform.toLowerCase()) {
      case 'facebook':
        return const Color(0xFF1877F2);
      case 'twitter':
        return const Color(0xFF1DA1F2);
      case 'instagram':
        return const Color(0xFFE4405F);
      case 'linkedin':
        return const Color(0xFF0A66C2);
      default:
        return Colors.grey;
    }
  }
}