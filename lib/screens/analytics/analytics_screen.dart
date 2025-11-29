import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/providers/analytics_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: Consumer<AnalyticsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.analytics.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.analytics, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No analytics data available'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.analytics.length,
            itemBuilder: (context, index) {
              final analytics = provider.analytics[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getPlatformIcon(analytics.platform),
                            color: _getPlatformColor(analytics.platform),
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  analytics.platform,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  analytics.accountName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _buildMetricRow(
                        'Followers',
                        analytics.followers.toString(),
                        Icons.people,
                        Colors.blue,
                      ),
                      const SizedBox(height: 12),
                      _buildMetricRow(
                        'Likes',
                        analytics.totalLikes.toString(),
                        Icons.favorite,
                        Colors.red,
                      ),
                      const SizedBox(height: 12),
                      _buildMetricRow(
                        'Comments',
                        analytics.totalComments.toString(),
                        Icons.comment,
                        Colors.green,
                      ),
                      const SizedBox(height: 12),
                      _buildMetricRow(
                        'Shares',
                        analytics.totalShares.toString(),
                        Icons.share,
                        Colors.orange,
                      ),
                      const SizedBox(height: 12),
                      _buildMetricRow(
                        'Impressions',
                        analytics.totalImpressions.toString(),
                        Icons.visibility,
                        Colors.purple,
                      ),
                      const SizedBox(height: 12),
                      _buildMetricRow(
                        'Engagement Rate',
                        '${analytics.engagementRate.toStringAsFixed(2)}%',
                        Icons.trending_up,
                        Colors.teal,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  IconData _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'facebook':
        return Icons.facebook;
      case 'twitter':
        return Icons.close;
      case 'instagram':
        return Icons.camera_alt;
      case 'linkedin':
        return Icons.work;
      default:
        return Icons.public;
    }
  }

  Color _getPlatformColor(String platform) {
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