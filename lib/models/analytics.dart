class Analytics {
  final int accountId;
  final String platform;
  final String accountName;
  final int followers;
  final int totalLikes;
  final int totalComments;
  final int totalShares;
  final int totalImpressions;
  final double engagementRate;
  final DateTime? lastUpdated;

  Analytics({
    required this.accountId,
    required this.platform,
    required this.accountName,
    required this.followers,
    required this.totalLikes,
    required this.totalComments,
    required this.totalShares,
    required this.totalImpressions,
    required this.engagementRate,
    this.lastUpdated,
  });

  factory Analytics.fromJson(Map<String, dynamic> json) {
    return Analytics(
      accountId: json['accountId'],
      platform: json['platform'],
      accountName: json['accountName'],
      followers: json['followers'] ?? 0,
      totalLikes: json['totalLikes'] ?? 0,
      totalComments: json['totalComments'] ?? 0,
      totalShares: json['totalShares'] ?? 0,
      totalImpressions: json['totalImpressions'] ?? 0,
      engagementRate: (json['engagementRate'] ?? 0).toDouble(),
      lastUpdated: json['lastUpdated'] != null 
          ? DateTime.parse(json['lastUpdated']) 
          : null,
    );
  }
}