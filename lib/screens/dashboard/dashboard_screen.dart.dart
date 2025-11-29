import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_sync/providers/account_provider.dart';
import 'package:social_sync/providers/analytics_provider.dart';
import 'package:social_sync/providers/auth_provider.dart';
import 'package:social_sync/providers/post_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null) {
      Provider.of<AccountProvider>(context, listen: false).loadAccounts(token);
      Provider.of<PostProvider>(context, listen: false).loadPosts(token);
      Provider.of<AnalyticsProvider>(context, listen: false).loadAnalytics(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 24),
              Text(
                'Connected Accounts',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildAccountsSummary(),
              const SizedBox(height: 24),
              Text(
                'Upcoming Posts',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildUpcomingPosts(),
              const SizedBox(height: 24),
              Text(
                'Quick Stats',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildQuickStats(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, ${auth.user?.firstName ?? 'User'}!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage your social media presence from one place',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAccountsSummary() {
    return Consumer<AccountProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.accounts.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.link_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 8),
                  const Text('No accounts connected'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      // Navigate to accounts tab
                    },
                    child: const Text('Connect Account'),
                  ),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: provider.accounts.length,
            itemBuilder: (context, index) {
              final account = provider.accounts[index];
              return Card(
                margin: const EdgeInsets.only(right: 12),
                child: Container(
                  width: 150,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        account.platformIcon,
                        size: 36,
                        color: account.platformColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        account.platform,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        account.accountName,
                        style: const TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildUpcomingPosts() {
    return Consumer<PostProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final upcomingPosts = provider.posts
            .where((post) => 
                post.status == 'PENDING' && 
                post.scheduledTime.isAfter(DateTime.now()))
            .take(3)
            .toList();

        if (upcomingPosts.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No upcoming posts scheduled'),
            ),
          );
        }

        return Column(
          children: upcomingPosts.map((post) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(post.platform[0]),
                ),
                title: Text(
                  post.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Scheduled: ${_formatDateTime(post.scheduledTime)}',
                ),
                trailing: Chip(
                  label: Text(post.status),
                  backgroundColor: post.statusColor.withOpacity(0.2),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildQuickStats() {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.analytics.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No analytics data available'),
            ),
          );
        }

        final totalFollowers = provider.analytics
            .fold<int>(0, (sum, item) => sum + item.followers);
        final totalLikes = provider.analytics
            .fold<int>(0, (sum, item) => sum + item.totalLikes);
        final totalComments = provider.analytics
            .fold<int>(0, (sum, item) => sum + item.totalComments);

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Followers',
                totalFollowers.toString(),
                Icons.people,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Likes',
                totalLikes.toString(),
                Icons.favorite,
                Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Comments',
                totalComments.toString(),
                Icons.comment,
                Colors.green,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.inDays > 0) {
      return 'in ${difference.inDays} days';
    } else if (difference.inHours > 0) {
      return 'in ${difference.inHours} hours';
    } else if (difference.inMinutes > 0) {
      return 'in ${difference.inMinutes} minutes';
    } else {
      return 'Soon';
    }
  }
}

