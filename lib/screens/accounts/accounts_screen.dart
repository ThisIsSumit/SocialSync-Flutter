import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/providers/account_provider.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Social Media Accounts'),
      ),
      body: Consumer<AccountProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.accounts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.link_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No accounts connected yet'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      _showConnectAccountDialog(context);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Connect Account'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.accounts.length,
            itemBuilder: (context, index) {
              final account = provider.accounts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: account.platformColor,
                    child: Icon(
                      account.platformIcon,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(account.platform),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(account.accountName),
                      const SizedBox(height: 4),
                      Text(
                        'Connected: ${_formatDate(account.connectedAt)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'disconnect',
                        child: Text('Disconnect'),
                      ),
                    ],
                    onSelected: (value) async {
                      if (value == 'disconnect') {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Disconnect Account'),
                            content: const Text(
                              'Are you sure you want to disconnect this account?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Disconnect'),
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
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showConnectAccountDialog(context);
        },
        child: const Icon(Icons.add),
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
    return '${date.day}/${date.month}/${date.year}';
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
    {'name': 'FACEBOOK', 'icon': Icons.facebook, 'color': Color(0xFF1877F2)},
    {'name': 'TWITTER', 'icon': Icons.close, 'color': Color(0xFF1DA1F2)},
    {'name': 'INSTAGRAM', 'icon': Icons.camera_alt, 'color': Color(0xFFE4405F)},
    {'name': 'LINKEDIN', 'icon': Icons.work, 'color': Color(0xFF0A66C2)},
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Connect Account'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedPlatform,
                decoration: const InputDecoration(
                  labelText: 'Platform',
                  border: OutlineInputBorder(),
                ),
                items: _platforms.map<DropdownMenuItem<String>>((platform) {
                  return DropdownMenuItem<String>(
                    value: platform['name'] as String,
                    child: Row(
                      children: [
                        Icon(
                          platform['icon'] as IconData,
                          color: platform['color'] as Color,
                        ),
                        const SizedBox(width: 8),
                        Text(platform['name'] as String),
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
              const SizedBox(height: 16),
              TextFormField(
                controller: _accountNameController,
                decoration: const InputDecoration(
                  labelText: 'Account Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter account name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tokenController,
                decoration: const InputDecoration(
                  labelText: 'Access Token',
                  border: OutlineInputBorder(),
                  helperText: 'Get this from your social media platform',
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
          child: const Text('Cancel'),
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
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              }
            }
          },
          child: const Text('Connect'),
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
