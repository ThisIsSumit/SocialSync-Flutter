import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/providers/auth_provider.dart';
import 'package:social_sync/theme/app_theme.dart';
import 'package:social_sync/screens/support/support_screen.dart';
import 'package:social_sync/screens/profile/edit_profile_screen.dart';
import 'package:social_sync/screens/profile/change_password_screen.dart';
import 'package:social_sync/screens/profile/notification_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isMfaToggling = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.user;

          return ListView(
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: 120,
            ),
            physics: const BouncingScrollPhysics(),
            children: [
              // Profile Header Card
              _buildProfileHeader(
                user,
              ).animate().fade(duration: 500.ms).slideY(begin: -0.2),

              const SizedBox(height: 32),

              Text(
                'Account Settings',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
              ).animate().fade(delay: 200.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),

              _buildSettingsGroup([
                _buildActionTile(
                  Icons.edit_rounded,
                  'Edit Profile',
                  onTap: () => _navigateTo(context, const EditProfileScreen()),
                ),
                _buildActionTile(
                  Icons.lock_rounded,
                  'Change Password',
                  onTap: () =>
                      _navigateTo(context, const ChangePasswordScreen()),
                ),
                _buildActionTile(
                  Icons.notifications_rounded,
                  'Notifications',
                  onTap: () =>
                      _navigateTo(context, const NotificationSettingsScreen()),
                ),
                _buildMfaToggleTile(auth),
              ]).animate().fade(delay: 300.ms).slideX(begin: 0.1),

              const SizedBox(height: 32),

              Text(
                'App Details',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppTheme.textSecondary),
              ).animate().fade(delay: 400.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),

              _buildSettingsGroup([
                _buildActionTile(
                  Icons.table_chart_rounded,
                  'Reports',
                  subtitle: 'Generate CSV reports',
                  onTap: () => Navigator.pushNamed(context, '/reports'),
                ),
                _buildActionTile(
                  Icons.help_rounded,
                  'Help & Support',
                  onTap: () => _navigateTo(context, const SupportScreen()),
                ),
                _buildActionTile(
                  Icons.info_rounded,
                  'About',
                  onTap: () => _showAbout(context),
                ),
              ]).animate().fade(delay: 500.ms).slideX(begin: 0.1),

              const SizedBox(height: 48),

              // Logout Button
              ElevatedButton.icon(
                onPressed: () => _handleLogout(context, auth),
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Logout',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.error.withOpacity(0.8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ).animate().fade(delay: 600.ms).scaleXY(begin: 0.9),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.secondary],
                  ),
                ),
                child: const CircleAvatar(
                  radius: 46,
                  backgroundColor: AppTheme.surface,
                  child: Icon(
                    Icons.person_rounded,
                    size: 48,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.surface, width: 3),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ).animate().scale(delay: 800.ms, curve: Curves.elasticOut),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            user?.fullName ?? 'User',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? '',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup(List<Widget> children) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight.withOpacity(0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            children: children.asMap().entries.map((entry) {
              final index = entry.key;
              final child = entry.value;
              return Column(
                children: [
                  child,
                  if (index < children.length - 1)
                    Divider(
                      height: 1,
                      indent: 64,
                      color: Colors.white.withOpacity(0.05),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildActionTile(
    IconData icon,
    String title, {
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.primaryAccent, size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: const TextStyle(color: AppTheme.textSecondary),
            )
          : null,
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppTheme.textSecondary,
      ),
      onTap: onTap,
    );
  }

  Widget _buildMfaToggleTile(AuthProvider auth) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      secondary: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.secondary.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.security_rounded,
          color: AppTheme.secondaryAccent,
          size: 24,
        ),
      ),
      title: const Text(
        'Enable MFA',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
      subtitle: const Text(
        'Require a 6-digit code during login',
        style: TextStyle(color: AppTheme.textSecondary),
      ),
      activeColor: AppTheme.primaryAccent,
      activeTrackColor: AppTheme.primary,
      value: auth.isMfaEnabled,
      onChanged: _isMfaToggling
          ? null
          : (value) async {
              setState(() => _isMfaToggling = true);
              try {
                final message = await auth.toggleMfa(enabled: value);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(message),
                    backgroundColor: AppTheme.success,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: AppTheme.error,
                  ),
                );
              } finally {
                if (mounted) setState(() => _isMfaToggling = false);
              }
            },
    );
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Social Sync',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 Social Sync Inc.',
      applicationIcon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.dashboard_rounded,
          color: AppTheme.primaryAccent,
          size: 40,
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, AuthProvider auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Logout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to end your session?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true) await auth.logout();
  }
}
