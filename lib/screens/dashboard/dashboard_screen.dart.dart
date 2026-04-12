import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/providers/account_provider.dart';
import 'package:social_sync/providers/analytics_provider.dart';
import 'package:social_sync/providers/auth_provider.dart';
import 'package:social_sync/providers/post_provider.dart';
import 'package:social_sync/theme/app_theme.dart';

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
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token != null) {
      Provider.of<AccountProvider>(context, listen: false).loadAccounts(token);
      Provider.of<PostProvider>(context, listen: false).loadPosts(token);
      Provider.of<AnalyticsProvider>(
        context,
        listen: false,
      ).loadAnalytics(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.transparent, // Background handled by HomeScreen Stack
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        backgroundColor: AppTheme.surfaceLight,
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: 120,
          ), // Bottom padding for floating nav bar
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard()
                  .animate()
                  .fade(duration: 500.ms)
                  .slideY(begin: -0.2),

              const SizedBox(height: 32),

              Text(
                'Quick Stats',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
              ).animate().fade(delay: 100.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),
              _buildQuickStats()
                  .animate()
                  .fade(delay: 200.ms)
                  .scaleXY(begin: 0.9),

              const SizedBox(height: 32),

              Text(
                'Connected Accounts',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
              ).animate().fade(delay: 300.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),
              _buildAccountsSummary()
                  .animate()
                  .fade(delay: 400.ms)
                  .slideX(begin: 0.2),

              const SizedBox(height: 32),

              Text(
                'Upcoming Posts',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
              ).animate().fade(delay: 500.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),
              _buildUpcomingPosts()
                  .animate()
                  .fade(delay: 600.ms)
                  .slideY(begin: 0.2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, ${auth.user?.firstName ?? 'Commander'}!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your command center is ready. Social engagement looks brilliant today.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccountsSummary() {
    return Consumer<AccountProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.secondaryAccent),
          );
        }

        if (provider.accounts.isEmpty) {
          return GlassCard(
            child: Column(
              children: [
                const Icon(
                  Icons.link_off_rounded,
                  size: 48,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No accounts connected',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_link_rounded),
                  label: const Text('Connect Account'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.surfaceLight,
                    foregroundColor: AppTheme.primaryAccent,
                  ),
                ),
              ],
            ),
          );
        }

        return SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: provider.accounts.length,
            itemBuilder: (context, index) {
              final account = provider.accounts[index];
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GlassCard(
                  width: 140,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: account.platformColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          account.platformIcon,
                          size: 32,
                          color: account.platformColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        account.platform,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        account.accountName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ).animate().scale(delay: (index * 100).ms, duration: 300.ms),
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
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.secondaryAccent),
          );
        }

        final upcomingPosts = provider.posts
            .where(
              (post) =>
                  post.status == 'PENDING' &&
                  post.scheduledTime.isAfter(DateTime.now()),
            )
            .take(3)
            .toList();

        if (upcomingPosts.isEmpty) {
          return const GlassCard(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'No upcoming posts scheduled',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          );
        }

        return Column(
          children: upcomingPosts.asMap().entries.map((entry) {
            final index = entry.key;
            final post = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: post.statusColor.withOpacity(0.2),
                    child: Text(
                      post.platform[0],
                      style: TextStyle(
                        color: post.statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    post.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Scheduled: ${_formatDateTime(post.scheduledTime)}',
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: post.statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: post.statusColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      post.status,
                      style: TextStyle(
                        color: post.statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ).animate().fade(delay: (index * 150).ms).slideX(begin: 0.1),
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
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryAccent),
          );
        }

        final totalFollowers = provider.analytics.fold<int>(
          0,
          (sum, item) => sum + item.followers,
        );
        final totalLikes = provider.analytics.fold<int>(
          0,
          (sum, item) => sum + item.totalLikes,
        );
        final totalComments = provider.analytics.fold<int>(
          0,
          (sum, item) => sum + item.totalComments,
        );

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Followers',
                totalFollowers.toString(),
                Icons.people_alt_rounded,
                AppTheme.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Likes',
                totalLikes.toString(),
                Icons.favorite_rounded,
                AppTheme.error,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Comments',
                totalComments.toString(),
                Icons.mode_comment_rounded,
                AppTheme.success,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.inDays > 0) return 'in ${difference.inDays} days';
    if (difference.inHours > 0) return 'in ${difference.inHours} hours';
    if (difference.inMinutes > 0) return 'in ${difference.inMinutes} minutes';
    return 'Soon';
  }
}

// Reusable Glassmorphism Card Widget
class GlassCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;

  const GlassCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight.withOpacity(0.4),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
