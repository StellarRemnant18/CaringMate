
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import '../widgets/caring_mate_brand.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.authService});

  final AuthService authService;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _errorMessage;
  String? _successMessage;
  String? _busyAction;

  bool _creatingAccount = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _runAuth(
    String action,
    Future<void> Function() operation,
  ) async {
    if (_busyAction != null) return;

    setState(() {
      _busyAction = action;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await operation();

      if (!mounted) return;

      if (action == 'google' || action == 'github') {
        setState(() {
          _successMessage = 'Signed in successfully.';
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = authErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() => _busyAction = null);
      }
    }
  }

  Future<void> _signInWithGoogle() {
    return _runAuth('google', () async {
      await widget.authService.signInWithGoogle();
    });
  }

  Future<void> _signInWithGitHub() {
    return _runAuth('github', () async {
      await widget.authService.signInWithGitHub();
    });
  }

  Future<void> _continueAsGuest() {
    return _runAuth('guest', () async {
      await widget.authService.signInAnonymously();
    });
  }

  Future<void> _submitEmail() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_creatingAccount && name.isEmpty) {
      setState(() {
        _errorMessage = 'Enter your full name.';
      });
      return;
    }

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Enter your email address and password.';
      });
      return;
    }

    if (_creatingAccount && password.length < 6) {
      setState(() {
        _errorMessage = 'Password must contain at least 6 characters.';
      });
      return;
    }

    await _runAuth('email', () async {
      if (_creatingAccount) {
        await widget.authService.createAccountWithEmail(
          email: email,
          password: password,
        );

        await widget.authService.updateDisplayName(name);
      } else {
        await widget.authService.signInWithEmail(
          email: email,
          password: password,
        );
      }
    });
  }

  Widget _buildProviderButton({
    required String label,
    required IconData icon,
    required String action,
    required VoidCallback onPressed,
  }) {
    final isBusy = _busyAction == action;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: _busyAction == null ? onPressed : null,
        icon: isBusy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon),
        label: Text(isBusy ? 'Please wait...' : label),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: CaringMateWordmark()),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome to CaringMate',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in or create an account to continue.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),

                  _buildSectionTitle('Continue with'),

                  _buildProviderButton(
                    label: 'Continue with Google',
                    icon: Icons.g_mobiledata,
                    action: 'google',
                    onPressed: _signInWithGoogle,
                  ),
                  const SizedBox(height: 10),

                  _buildProviderButton(
                    label: 'Continue with GitHub',
                    icon: Icons.code,
                    action: 'github',
                    onPressed: _signInWithGitHub,
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],

                  if (_successMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _successMessage!,
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                  ],

                  _buildSectionTitle('Email and password'),

                  if (_creatingAccount) ...[
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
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
                    autofillHints: _creatingAccount
                        ? const [AutofillHints.newPassword]
                        : const [AutofillHints.password],
                    decoration: InputDecoration(
                      labelText: 'Password',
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
                      onPressed: _busyAction == null ? _submitEmail : null,
                      child: _busyAction == 'email'
                          ? const CircularProgressIndicator()
                          : Text(
                              _creatingAccount
                                  ? 'Create account'
                                  : 'Sign in with email',
                            ),
                    ),
                  ),

                  TextButton(
                    onPressed: _busyAction == null
                        ? () {
                            setState(() {
                              _creatingAccount = !_creatingAccount;
                              _errorMessage = null;
                              _successMessage = null;
                            });
                          }
                        : null,
                    child: Text(
                      _creatingAccount
                          ? 'Already have an account? Sign in'
                          : 'New to CaringMate? Create an account',
                    ),
                  ),

                  _buildSectionTitle('Or continue without an account'),

                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed:
                          _busyAction == null ? _continueAsGuest : null,
                      icon: const Icon(Icons.person_outline),
                      label: _busyAction == 'guest'
                          ? const Text('Please wait...')
                          : const Text('Continue as guest'),
                    ),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    'You can link a permanent sign-in method to your guest '
                    'account later.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
