import 'package:flutter/material.dart';

class ScheduledPost {
  final int id;
  final int accountId;
  final String platform;
  final String content;
  final String? mediaUrl;
  final DateTime scheduledTime;
  final String status;
  final DateTime createdAt;
  final DateTime? publishedAt;

  ScheduledPost({
    required this.id,
    required this.accountId,
    required this.platform,
    required this.content,
    this.mediaUrl,
    required this.scheduledTime,
    required this.status,
    required this.createdAt,
    this.publishedAt,
  });

  factory ScheduledPost.fromJson(Map<String, dynamic> json) {
    return ScheduledPost(
      id: json['id'],
      accountId: json['accountId'],
      platform: json['platform'],
      content: json['content'],
      mediaUrl: json['mediaUrl'],
      scheduledTime: DateTime.parse(json['scheduledTime']),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      publishedAt: json['publishedAt'] != null 
          ? DateTime.parse(json['publishedAt']) 
          : null,
    );
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'published':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}