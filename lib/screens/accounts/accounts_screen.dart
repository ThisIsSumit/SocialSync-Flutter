import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/providers/account_provider.dart';
import 'package:social_sync/theme/app_theme.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Connected Accounts', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AccountProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryAccent));
          }

          if (provider.accounts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.link_off_rounded, size: 64, color: AppTheme.textSecondary),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 24),
                  const Text('No accounts connected yet', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _showConnectAccountDialog(context),
                    icon: const Icon(Icons.add_link_rounded),
                    label: const Text('Connect Account', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                  ).animate().fade(delay: 200.ms).slideY(begin: 0.2),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 120),
            physics: const BouncingScrollPhysics(),
            itemCount: provider.accounts.length,
            itemBuilder: (context, index) {
              final account = provider.accounts[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLight.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.08)),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: account.platformColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(account.platformIcon, color: account.platformColor, size: 28),
                        ),
                        title: Text(account.platform, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(account.accountName, style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 2),
                              Text(
                                'Connected: ${_formatDate(account.connectedAt)}',
                                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary.withOpacity(0.7)),
                              ),
                            ],
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert_rounded, color: AppTheme.textSecondary),
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'disconnect',
                              child: Row(
                                children: [
                                  Icon(Icons.link_off_rounded, color: AppTheme.error, size: 20),
                                  SizedBox(width: 12),
                                  Text('Disconnect', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) async {
                            if (value == 'disconnect') {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: AppTheme.surface,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                  title: const Text('Disconnect Account', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                                  content: const Text(
                                    'Are you sure you want to disconnect this account? You will need to re-authenticate to use it again.',
                                    style: TextStyle(color: AppTheme.textSecondary),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                                      child: const Text('Disconnect', style: TextStyle(fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              );

                              if (confirmed == true) {
                                await provider.disconnectAccount(account.id);
                              }
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ).animate().fade(delay: (index * 100).ms).slideX(begin: 0.1),
              );
            },
          );
        },
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90), // Pushes FAB above the custom glass nav bar
        child: FloatingActionButton.extended(
          onPressed: () => _showConnectAccountDialog(context),
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 8,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Connect', style: TextStyle(fontWeight: FontWeight.bold)),
        ).animate().scale(delay: 400.ms, curve: Curves.easeOutBack),
      ),
    );
  }

  void _showConnectAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const ConnectAccountDialog(),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

// Connect Account Dialog
class ConnectAccountDialog extends StatefulWidget {
  const ConnectAccountDialog({super.key});

  @override
  State<ConnectAccountDialog> createState() => _ConnectAccountDialogState();
}

class _ConnectAccountDialogState extends State<ConnectAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  String _selectedPlatform = 'FACEBOOK';
  final _tokenController = TextEditingController();
  final _accountNameController = TextEditingController();

  final List<Map<String, dynamic>> _platforms = [
    {'name': 'FACEBOOK', 'icon': Icons.facebook, 'color': const Color(0xFF1877F2)},
    {'name': 'TWITTER', 'icon': Icons.close, 'color': const Color(0xFF1DA1F2)},
    {'name': 'INSTAGRAM', 'icon': Icons.camera_alt, 'color': const Color(0xFFE4405F)},
    {'name': 'LINKEDIN', 'icon': Icons.work, 'color': const Color(0xFF0A66C2)},
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Connect Account', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedPlatform,
                dropdownColor: AppTheme.surfaceLight,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Platform',
                  labelStyle: const TextStyle(color: AppTheme.textSecondary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  filled: true,
                  fillColor: AppTheme.surfaceLight.withOpacity(0.3),
                ),
                items: _platforms.map<DropdownMenuItem<String>>((platform) {
                  return DropdownMenuItem<String>(
                    value: platform['name'] as String,
                    child: Row(
                      children: [
                        Icon(
                          platform['icon'] as IconData,
                          color: platform['color'] as Color,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(platform['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPlatform = value!;
                  });
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _accountNameController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Account Name',
                  labelStyle: const TextStyle(color: AppTheme.textSecondary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  filled: true,
                  fillColor: AppTheme.surfaceLight.withOpacity(0.3),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter account name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _tokenController,
                style: const TextStyle(color: AppTheme.textPrimary),
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Access Token',
                  labelStyle: const TextStyle(color: AppTheme.textSecondary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  filled: true,
                  fillColor: AppTheme.surfaceLight.withOpacity(0.3),
                  helperText: 'Get this from your social media platform',
                  helperStyle: const TextStyle(color: AppTheme.textSecondary),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter access token';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              try {
                await Provider.of<AccountProvider>(context, listen: false)
                    .connectAccount(
                  platform: _selectedPlatform,
                  accessToken: _tokenController.text,
                  accountName: _accountNameController.text,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Account connected successfully'),
                    backgroundColor: AppTheme.success,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Connect', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }
}
