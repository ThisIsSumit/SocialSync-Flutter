import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:social_sync/providers/auth_provider.dart';
import 'package:social_sync/services/api_exceptions.dart';
import 'package:social_sync/theme/app_theme.dart';
import 'package:social_sync/widgets/mfa_bottom_sheet.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mfaCodeController = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _showOptionalMfaInput = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient Orbs for glowing effect
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary.withOpacity(0.4),
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .scaleXY(end: 1.1, duration: 6.seconds, curve: Curves.easeInOut),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.secondary.withOpacity(0.3),
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .scaleXY(end: 1.15, duration: 8.seconds, curve: Curves.easeInOut),
          ),
          
          // Blur Layer for Glassmorphism Background
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
            child: Container(color: Colors.transparent),
          ),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: Form(
                  key: _formKey,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppTheme.surface.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 40,
                          offset: const Offset(0, 20),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.dashboard_rounded,
                          size: 72,
                          color: AppTheme.primaryAccent,
                        ).animate().fade(duration: 600.ms).scale(begin: const Offset(0.5, 0.5)),
                        
                        const SizedBox(height: 16),
                        
                        Text(
                          'Social Sync',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32),
                          textAlign: TextAlign.center,
                        ).animate().fade(delay: 200.ms).slideY(begin: 0.2, duration: 400.ms),
                        
                        const SizedBox(height: 8),
                        
                        Text(
                          _isLogin ? 'Log in to your command center' : 'Start your journey today',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ).animate().fade(delay: 300.ms),
                        
                        const SizedBox(height: 48),
                        
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: AppTheme.textPrimary),
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Please enter your email';
                            if (!value.contains('@')) return 'Please enter a valid email';
                            return null;
                          },
                        ).animate().fade(delay: 400.ms).slideX(begin: 0.1),
                        
                        const SizedBox(height: 16),
                        
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: AppTheme.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Please enter your password';
                            if (!_isLogin && value.length < 8) return 'Password must be at least 8 characters';
                            return null;
                          },
                        ).animate().fade(delay: 500.ms).slideX(begin: 0.1),
                        
                        const SizedBox(height: 32),
                        
                        ElevatedButton(
                          onPressed: authProvider.isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            backgroundColor: AppTheme.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: authProvider.isLoading
                              ? const SizedBox(
                                  height: 24, width: 24,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text(_isLogin ? 'Access Dashboard' : 'Create Account', 
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ).animate().fade(delay: 600.ms).scaleXY(begin: 0.9),
                        
                        if (_isLogin) ...[
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () => setState(() => _showOptionalMfaInput = !_showOptionalMfaInput),
                            child: Text(
                              _showOptionalMfaInput ? 'Hide MFA Code' : 'Have an MFA code already?',
                              style: const TextStyle(color: AppTheme.secondaryAccent),
                            ),
                          ).animate().fade(delay: 700.ms),
                          
                          if (_showOptionalMfaInput) ...[
                            const SizedBox(height: 8),
                            TextFormField(
                              key: const Key('optionalMfaCodeField'),
                              controller: _mfaCodeController,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'MFA Code (optional)',
                                prefixIcon: Icon(Icons.security),
                              ),
                              validator: (value) {
                                final code = value?.trim() ?? '';
                                if (code.isEmpty) return null;
                                if (!RegExp(r'^\d{6}$').hasMatch(code)) return 'MFA code must be exactly 6 digits';
                                return null;
                              },
                            ).animate().fade().slideY(begin: -0.1),
                          ],
                          
                          TextButton.icon(
                            key: const Key('sendMfaCodeFromLoginButton'),
                            onPressed: authProvider.isLoading ? null : _sendMfaCodeFromLogin,
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text('Send MFA Code'),
                            style: TextButton.styleFrom(foregroundColor: AppTheme.textSecondary),
                          ).animate().fade(delay: 800.ms),
                        ],
                        
                        const SizedBox(height: 8),
                        
                        TextButton(
                          onPressed: () => setState(() => _isLogin = !_isLogin),
                          style: TextButton.styleFrom(foregroundColor: AppTheme.textSecondary),
                          child: Text(_isLogin ? 'Don\'t have an account? Sign Up' : 'Already have an account? Login'),
                        ).animate().fade(delay: 900.ms),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      if (_isLogin) {
        await authProvider.login(
          _emailController.text.trim(),
          _passwordController.text,
          mfaCode: _mfaCodeController.text.trim().isEmpty ? null : _mfaCodeController.text.trim(),
        );
      } else {
        await authProvider.signUp(_emailController.text.trim(), _passwordController.text);
      }
    } on MfaRequiredException {
      await _showMfaBottomSheet();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString()), 
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _sendMfaCodeFromLogin() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please enter your email and password first.'),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      final result = await authProvider.sendMfaCode(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${result.message}. Code expires in 5 minutes.'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString()),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _showMfaBottomSheet() async {
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: MfaBottomSheet(
            onSendCode: () => authProvider.sendMfaCode(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
            onVerifyCode: (code) async {
              _mfaCodeController.text = code;
              await authProvider.login(
                _emailController.text.trim(),
                _passwordController.text,
                mfaCode: code,
              );
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _mfaCodeController.dispose();
    super.dispose();
  }
}
