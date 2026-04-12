import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/models/social_account.dart';
import 'package:social_sync/providers/account_provider.dart';
import 'package:social_sync/providers/post_provider.dart';
import 'package:social_sync/theme/app_theme.dart';

class PostsScreen extends StatelessWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Scheduled Posts', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<PostProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryAccent));
          }

          if (provider.posts.isEmpty) {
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
                    child: const Icon(Icons.schedule_rounded, size: 64, color: AppTheme.textSecondary),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 24),
                  const Text('No scheduled posts yet', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _navigateToCreatePost(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create Post', style: TextStyle(fontWeight: FontWeight.bold)),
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
            itemCount: provider.posts.length,
            itemBuilder: (context, index) {
              final post = provider.posts[index];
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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: post.statusColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Text(post.platform[0], style: TextStyle(color: post.statusColor, fontWeight: FontWeight.bold, fontSize: 18)),
                        ),
                        title: Text(
                          post.content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Scheduled: ${_formatDateTime(post.scheduledTime)}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: post.statusColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: post.statusColor.withOpacity(0.3)),
                                ),
                                child: Text(post.status, style: TextStyle(color: post.statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                        trailing: post.status == 'PENDING'
                            ? IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: AppTheme.surface,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                      title: const Text('Delete Post', style: TextStyle(fontWeight: FontWeight.bold)),
                                      content: const Text('Are you sure you want to delete this scheduled post?', style: TextStyle(color: AppTheme.textSecondary)),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, false),
                                          child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
                                        ),
                                        ElevatedButton(
                                          onPressed: () => Navigator.pop(context, true),
                                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                                          child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmed == true) {
                                    await provider.deletePost(post.id);
                                  }
                                },
                              )
                            : null,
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
        padding: const EdgeInsets.only(bottom: 90), // Moves FAB above floating nav bar
        child: FloatingActionButton.extended(
          onPressed: () => _navigateToCreatePost(context),
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 8,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Create', style: TextStyle(fontWeight: FontWeight.bold)),
        ).animate().scale(delay: 400.ms, curve: Curves.easeOutBack),
      ),
    );
  }

  void _navigateToCreatePost(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const CreatePostScreen()));
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

// Create Post Screen
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  SocialAccount? _selectedAccount;
  DateTime _scheduledDate = DateTime.now().add(const Duration(hours: 1));
  TimeOfDay _scheduledTime = TimeOfDay.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Create Post', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          children: [
            Consumer<AccountProvider>(
              builder: (context, provider, _) {
                if (provider.accounts.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Text('Please connect an account first', style: TextStyle(color: AppTheme.textSecondary)),
                    ),
                  );
                }

                return DropdownButtonFormField<SocialAccount>(
                  value: _selectedAccount,
                  dropdownColor: AppTheme.surfaceLight,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Select Account',
                    labelStyle: const TextStyle(color: AppTheme.textSecondary),
                    filled: true,
                    fillColor: AppTheme.surfaceLight.withOpacity(0.3),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                  ),
                  items: provider.accounts.map((account) {
                    return DropdownMenuItem(
                      value: account,
                      child: Row(
                        children: [
                          Icon(account.platformIcon, color: account.platformColor, size: 20),
                          const SizedBox(width: 12),
                          Text('${account.platform} - ${account.accountName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedAccount = value),
                  validator: (value) => value == null ? 'Please select an account' : null,
                );
              },
            ).animate().fade().slideY(begin: 0.1),
            
            const SizedBox(height: 24),
            
            TextFormField(
              controller: _contentController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                labelText: 'Post Content',
                labelStyle: const TextStyle(color: AppTheme.textSecondary),
                alignLabelWithHint: true,
                filled: true,
                fillColor: AppTheme.surfaceLight.withOpacity(0.3),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
              ),
              maxLines: 5,
              validator: (value) => (value == null || value.isEmpty) ? 'Please enter post content' : null,
            ).animate().fade(delay: 100.ms).slideY(begin: 0.1),
            
            const SizedBox(height: 24),
            
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Schedule Date', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                    subtitle: Text('${_scheduledDate.day.toString().padLeft(2, '0')}/${_scheduledDate.month.toString().padLeft(2, '0')}/${_scheduledDate.year}', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16)),
                    trailing: const Icon(Icons.calendar_today_rounded, color: AppTheme.primaryAccent),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _scheduledDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) setState(() => _scheduledDate = date);
                    },
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white.withOpacity(0.1)),
                  ListTile(
                    title: const Text('Schedule Time', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                    subtitle: Text(_scheduledTime.format(context), style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16)),
                    trailing: const Icon(Icons.access_time_rounded, color: AppTheme.secondaryAccent),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _scheduledTime,
                      );
                      if (time != null) setState(() => _scheduledTime = time);
                    },
                  ),
                ],
              ),
            ).animate().fade(delay: 200.ms).slideY(begin: 0.1),
            
            const SizedBox(height: 32),
            
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final scheduledDateTime = DateTime(
                    _scheduledDate.year,
                    _scheduledDate.month,
                    _scheduledDate.day,
                    _scheduledTime.hour,
                    _scheduledTime.minute,
                  );

                  try {
                    await Provider.of<PostProvider>(context, listen: false).schedulePost(
                      accountId: _selectedAccount!.id,
                      content: _contentController.text,
                      scheduledTime: scheduledDateTime,
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Post scheduled successfully'), backgroundColor: AppTheme.success),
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
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Schedule Post', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ).animate().fade(delay: 300.ms).slideY(begin: 0.1),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }
}
