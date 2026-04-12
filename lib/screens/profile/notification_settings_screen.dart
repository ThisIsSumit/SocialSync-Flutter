import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/providers/auth_provider.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  late Map<String, bool> _preferences = {};
  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
  }

  Future<void> _loadNotificationPreferences() async {
    try {
      final auth = context.read<AuthProvider>();
      final prefs = await auth.getNotificationPreferences();

      setState(() {
        _preferences = Map<String, bool>.from(
          prefs.map((key, value) => MapEntry(key, value as bool)),
        );
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load preferences: $e'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveNotificationPreferences() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final auth = context.read<AuthProvider>();
      final message = await auth.updateNotificationPreferences(_preferences);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );

      setState(() {
        _hasChanges = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _togglePreference(String key, bool value) {
    setState(() {
      _preferences[key] = value;
      _hasChanges = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings'), elevation: 0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Email Notifications Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Email Notifications',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Control what notifications you receive via email',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('All Email Notifications'),
                          subtitle: const Text(
                            'Enable or disable all email notifications',
                          ),
                          value: _preferences['emailNotifications'] ?? true,
                          onChanged: (value) {
                            _togglePreference('emailNotifications', value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Push Notifications Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Push Notifications',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Receive instant notifications on your device',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('All Push Notifications'),
                          subtitle: const Text(
                            'Enable or disable all push notifications',
                          ),
                          value: _preferences['pushNotifications'] ?? true,
                          onChanged: (value) {
                            _togglePreference('pushNotifications', value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Social Activity Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Social Activity',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _NotificationTile(
                          icon: Icons.chat,
                          title: 'Post Comments',
                          subtitle:
                              'Get notified when someone comments on your posts',
                          value: _preferences['postComments'] ?? true,
                          onChanged: (value) {
                            _togglePreference('postComments', value);
                          },
                        ),
                        const Divider(height: 16),
                        _NotificationTile(
                          icon: Icons.favorite,
                          title: 'Post Likes',
                          subtitle:
                              'Get notified when someone likes your posts',
                          value: _preferences['postLikes'] ?? true,
                          onChanged: (value) {
                            _togglePreference('postLikes', value);
                          },
                        ),
                        const Divider(height: 16),
                        _NotificationTile(
                          icon: Icons.person_add,
                          title: 'New Followers',
                          subtitle: 'Get notified when you have new followers',
                          value: _preferences['newFollowers'] ?? true,
                          onChanged: (value) {
                            _togglePreference('newFollowers', value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Digest & Marketing Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Digest & Marketing',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _NotificationTile(
                          icon: Icons.mail_outline,
                          title: 'Weekly Digest',
                          subtitle:
                              'Receive a weekly summary of your social media activity',
                          value: _preferences['weeklyDigest'] ?? true,
                          onChanged: (value) {
                            _togglePreference('weeklyDigest', value);
                          },
                        ),
                        const Divider(height: 16),
                        _NotificationTile(
                          icon: Icons.local_offer,
                          title: 'Promotions & Updates',
                          subtitle:
                              'Receive news about new features and special offers',
                          value: _preferences['promotions'] ?? false,
                          onChanged: (value) {
                            _togglePreference('promotions', value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: (_isSaving || !_hasChanges)
                        ? null
                        : _saveNotificationPreferences,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : Text(
                            _hasChanges ? 'Save Changes' : 'No Changes',
                            style: const TextStyle(fontSize: 16),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Close'),
                ),
              ],
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Function(bool) onChanged;

  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: Colors.blue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}
