import 'dart:async';

import 'package:flutter/material.dart';
import 'package:social_sync/models/auth_models.dart';

class MfaBottomSheet extends StatefulWidget {
  final Future<MfaChallengeResponse> Function() onSendCode;
  final Future<void> Function(String code) onVerifyCode;

  const MfaBottomSheet({
    super.key,
    required this.onSendCode,
    required this.onVerifyCode,
  });

  @override
  State<MfaBottomSheet> createState() => _MfaBottomSheetState();
}

class _MfaBottomSheetState extends State<MfaBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  DateTime? _expiresAt;
  Duration _remaining = Duration.zero;
  Timer? _timer;
  bool _isSending = false;
  bool _isSubmitting = false;
  String? _message;
  String? _error;

  bool get _canResend {
    if (_expiresAt == null) return true;
    return _remaining.inSeconds <= 0;
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, viewInsets.bottom + 16),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Multi-Factor Authentication',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the 6-digit code sent to your registered contact.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('mfaCodeField'),
              controller: _codeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'MFA Code',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.security),
              ),
              validator: (value) {
                final code = value?.trim() ?? '';
                if (code.isEmpty) return 'Please enter your MFA code';
                if (!RegExp(r'^\d{6}$').hasMatch(code)) {
                  return 'MFA code must be exactly 6 digits';
                }
                return null;
              },
            ),
            if (_expiresAt != null)
              Text(
                _remaining.inSeconds > 0
                    ? 'Code expires in ${_formatDuration(_remaining)}'
                    : 'Code has expired. Please resend a new one.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (_message != null) ...[
              const SizedBox(height: 8),
              Text(
                _message!,
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton.icon(
                  key: const Key('sendMfaCodeButton'),
                  onPressed: _isSending || !_canResend ? null : _sendCode,
                  icon: _isSending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    _expiresAt == null ? 'Send MFA Code' : 'Resend Code',
                  ),
                ),
                ElevatedButton(
                  key: const Key('verifyMfaCodeButton'),
                  onPressed: _isSubmitting ? null : _verifyCode,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Verify & Login'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendCode() async {
    setState(() {
      _isSending = true;
      _error = null;
      _message = null;
    });

    try {
      final response = await widget.onSendCode();
      setState(() {
        _expiresAt = response.expiresAt;
        _remaining = _expiresAt!.difference(DateTime.now());
        _message = response.message;
      });
      _startTimer();
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      await widget.onVerifyCode(_codeController.text.trim());
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final expiresAt = _expiresAt;
      if (expiresAt == null) return;

      final diff = expiresAt.difference(DateTime.now());
      if (diff.inSeconds <= 0) {
        setState(() {
          _remaining = Duration.zero;
        });
        _timer?.cancel();
      } else {
        setState(() {
          _remaining = diff;
        });
      }
    });
  }

  String _formatDuration(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }
}
