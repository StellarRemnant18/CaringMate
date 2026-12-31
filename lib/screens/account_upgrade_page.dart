import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';

class AccountUpgradePage extends StatefulWidget {
  const AccountUpgradePage({super.key, required this.authService});

  final AuthService authService;

  @override
  State<AccountUpgradePage> createState() => _AccountUpgradePageState();
}

class _AccountUpgradePageState extends State<AccountUpgradePage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  String? _verificationId;
  String? _errorMessage;
  String? _successMessage;
  String? _busyAction;

  bool _otpSent = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _run(
    String action,
    Future<void> Function() operation, {
    bool closeOnSuccess = true,
  }) async {
    if (_busyAction != null) return;

    setState(() {
      _busyAction = action;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await operation();

      if (!mounted) return;

      if (closeOnSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your account has been upgraded successfully.'),
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = authErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _busyAction = null;
        });
      }
    }
  }

  Future<void> _linkGoogle() {
    return _run('google', () async {
      await widget.authService.signInWithGoogle();
    });
  }

  Future<void> _linkGitHub() {
    return _run('github', () async {
      await widget.authService.signInWithGitHub();
    });
  }

  Future<void> _linkEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Enter an email address and password.';
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        _errorMessage = 'Your password must contain at least 6 characters.';
      });
      return;
    }

    await _run('email', () async {
      await widget.authService.createAccountWithEmail(
        email: email,
        password: password,
      );
    });
  }

  Future<void> _sendPhoneCode() async {
    final phone = _phoneController.text.trim();

    if (!phone.startsWith('+')) {
      setState(() {
        _errorMessage =
            'Enter your phone number with its country code, such as +91.';
      });
      return;
    }

    await _run('phone', () async {
      final id = await widget.authService.sendPhoneVerificationCode(phone);

      if (!mounted) return;

      setState(() {
        _verificationId = id;
        _otpSent = true;
        _successMessage = 'Verification code sent.';
      });
    }, closeOnSuccess: false);
  }

  Future<void> _verifyPhone() async {
    final id = _verificationId;
    final code = _otpController.text.trim();

    if (id == null || code.isEmpty) {
      setState(() {
        _errorMessage = 'Enter the verification code.';
      });
      return;
    }

    await _run('verify-phone', () async {
      await widget.authService.verifyPhoneCode(
        verificationId: id,
        smsCode: code,
      );
    });
  }

  Widget _providerButton({
    required String label,
    required IconData icon,
    required String action,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: _busyAction == null ? onPressed : null,
        icon: _busyAction == action
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon),
        label: Text(_busyAction == action ? 'Please wait...' : label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Secure your account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(
              Icons.shield_outlined,
              size: 52,
              color: Color(0xFF1769AA),
            ),
            const SizedBox(height: 12),
            Text(
              'Create a permanent sign-in method',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your current guest account can be linked to a permanent '
              'sign-in method. This keeps the same Firebase account UID '
              'when linking succeeds.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: theme.colorScheme.onErrorContainer),
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (_successMessage != null) ...[
              Text(
                _successMessage!,
                style: TextStyle(color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 12),
            ],

            Text(
              'Link a provider',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            _providerButton(
              label: 'Link Google account',
              icon: Icons.g_mobiledata,
              action: 'google',
              onPressed: _linkGoogle,
            ),
            const SizedBox(height: 10),
            _providerButton(
              label: 'Link GitHub account',
              icon: Icons.code,
              action: 'github',
              onPressed: _linkGitHub,
            ),

            const SizedBox(height: 22),
            Text(
              'Create an email and password',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'New password',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _busyAction == null ? _linkEmail : null,
                child: _busyAction == 'email'
                    ? const CircularProgressIndicator()
                    : const Text('Create and link email account'),
              ),
            ),

            const SizedBox(height: 22),
            Text(
              'Link a phone number',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _phoneController,
              enabled: !_otpSent,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '+91XXXXXXXXXX',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            if (_otpSent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'SMS verification code',
                  prefixIcon: Icon(Icons.sms_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _busyAction == null ? _verifyPhone : null,
                  child: _busyAction == 'verify-phone'
                      ? const CircularProgressIndicator()
                      : const Text('Verify and link phone'),
                ),
              ),
              TextButton(
                onPressed: _busyAction == null
                    ? () {
                        setState(() {
                          _otpSent = false;
                          _verificationId = null;
                          _otpController.clear();
                          _errorMessage = null;
                          _successMessage = null;
                        });
                      }
                    : null,
                child: const Text('Change phone number'),
              ),
            ] else ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: _busyAction == null ? _sendPhoneCode : null,
                  child: _busyAction == 'phone'
                      ? const CircularProgressIndicator()
                      : const Text('Send verification code'),
                ),
              ),
            ],

            const SizedBox(height: 20),
            const Text(
              'If a provider or credential is already attached to another '
              'Firebase account, linking will be rejected. Sign in to that '
              'existing account instead; this screen does not merge accounts.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
