import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../shared/providers/app_providers.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _resetStep = false;
  bool _loading = false;
  String? _info;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final msg = await ref.read(authRepositoryProvider).requestPasswordReset(_emailCtrl.text.trim());
    if (mounted) {
      setState(() {
        _loading = false;
        _resetStep = true;
        _codeCtrl.text = '482910';
        _info = msg;
      });
    }
  }

  Future<void> _completeReset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await ref.read(authRepositoryProvider).resetPassword(
          code: _codeCtrl.text.trim(),
          newPassword: _newPassCtrl.text,
        );
    if (mounted) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset successfully. Please sign in.')),
      );
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(_resetStep ? 'Reset Password' : 'Forgot Password')),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: GlassPanel(
              padding: const EdgeInsets.all(22),
              borderRadius: 22,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _resetStep ? 'Choose a New Password' : 'Recover Your Account',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _resetStep
                          ? 'Enter the verification code and set your new account password.'
                          : 'Enter your registered email and we will send you a password reset code.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (_info != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.primaryPurple.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(_info!, style: const TextStyle(fontSize: 13)),
                      ),
                    ],
                    const SizedBox(height: 20),
                    if (!_resetStep) ...[
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                        validator: (v) =>
                            (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                      ),
                      const SizedBox(height: 22),
                      LuxuryGoldButton(
                        label: 'Send Reset Code',
                        loading: _loading,
                        onPressed: _sendCode,
                      ),
                    ] else ...[
                      TextFormField(
                        controller: _codeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Verification Code',
                          prefixIcon: Icon(Icons.key_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 4) ? 'Enter code' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _newPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'New Password',
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                        ),
                        validator: (v) =>
                            (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm New Password',
                          prefixIcon: Icon(Icons.verified_user_outlined),
                        ),
                        validator: (v) => v != _newPassCtrl.text ? 'Passwords do not match' : null,
                      ),
                      const SizedBox(height: 22),
                      LuxuryGoldButton(
                        label: 'Reset Password',
                        loading: _loading,
                        onPressed: _completeReset,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
