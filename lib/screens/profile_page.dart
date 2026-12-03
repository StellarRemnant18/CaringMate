import 'package:flutter/material.dart';
import '../widgets/firestore_profile_photo.dart';
import '../core/app_state.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import '../widgets/app_widgets.dart';
import 'app_permissions_page.dart';
import 'edit_profile_page.dart';
import 'health_connect_settings_page.dart';
import 'notifications_page.dart';
import 'privacy_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.user, required this.authService});

  final AuthUser user;
  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final displayName = user.displayName?.trim();
    final provider = _providerLabel(user);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
      children: [
        const PageHeader(
          title: 'Profile & Settings',
          subtitle: 'Account details, permissions, theme & app preferences',
        ),
        SurfaceCard(
          child: Column(
            children: [
              _ProfileAvatar(userId: user.uid),
              const SizedBox(height: 12),
              Text(
                displayName?.isNotEmpty == true
                    ? displayName!
                    : 'CaringMate user',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              _AccountBadge(isGuest: user.isAnonymous),
              const SizedBox(height: 16),
              const Divider(),
              _AccountDetail(
                icon: Icons.email_outlined,
                label: 'Email',
                value: user.email ?? 'Not provided',
              ),
              const SizedBox(height: 12),
              _AccountDetail(
                icon: Icons.phone_outlined,
                label: 'Phone number',
                value: user.phoneNumber ?? 'Not provided',
              ),
              const SizedBox(height: 12),
              _AccountDetail(
                icon: Icons.verified_user_outlined,
                label: 'Sign-in method',
                value: provider,
              ),
              const SizedBox(height: 12),
              _AccountDetail(
                icon: Icons.account_circle_outlined,
                label: 'Account type',
                value: user.isAnonymous
                    ? 'Guest account'
                    : 'Registered account',
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _editProfile(context, user, authService),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit profile'),
              ),
              const SizedBox(height: 8),
              _SignOutButton(authService: authService),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeading(title: 'Health data, permissions & privacy'),
        _ProfileTile(
          icon: Icons.health_and_safety_outlined,
          title: 'Health Connect settings',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const HealthConnectSettingsPage(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _ProfileTile(
          icon: Icons.tune_rounded,
          title: 'App permissions',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const AppPermissionsPage()),
          ),
        ),
        const SizedBox(height: 8),
        _ProfileTile(
          icon: Icons.privacy_tip_outlined,
          title: 'Privacy & data protection',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const PrivacyPage()),
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeading(title: 'Display & theme'),
        SurfaceCard(
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark theme'),
            subtitle: const Text('Enable or disable dark appearance'),
            value: app.themeMode == ThemeMode.dark,
            onChanged: (enabled) {
              app.setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
            },
          ),
        ),
        const SizedBox(height: 8),
        SurfaceCard(
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Larger text'),
            subtitle: const Text('Increase text size throughout the app'),
            value: app.largeTextEnabled,
            onChanged: app.setLargeTextEnabled,
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeading(title: 'General application settings'),
        _ProfileTile(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const NotificationsPage()),
          ),
        ),
        const SizedBox(height: 8),
        _ProfileTile(
          icon: Icons.settings_outlined,
          title: 'Application settings',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
          ),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'CaringMate · Development build',
            style: TextStyle(color: Colors.black38, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    return FirestoreProfilePhoto(
      userId: userId,
      size: 56,
      borderRadius: 16,
      iconSize: 32,
    );
  }
}
class _AccountBadge extends StatelessWidget {
  const _AccountBadge({required this.isGuest});

  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    final color = isGuest ? Colors.orange.shade800 : Colors.green.shade700;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isGuest ? 'Guest account' : 'Registered account',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AccountDetail extends StatelessWidget {
  const _AccountDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 3),
              SelectableText(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _editProfile(
  BuildContext context,
  AuthUser user,
  AuthService authService,
) => Navigator.push<void>(
  context,
  MaterialPageRoute<void>(
    builder: (_) => EditProfilePage(user: user, authService: authService),
  ),
);

String _providerLabel(AuthUser user) {
  if (user.isAnonymous) return 'Guest';

  switch (user.providerId) {
    case 'google.com':
      return 'Google';
    case 'github.com':
      return 'GitHub';
    case 'password':
      return 'Email and password';
    case 'phone':
      return 'Phone number';
    default:
      if (user.phoneNumber != null) return 'Phone number';
      if (user.email != null) return 'Email';
      return 'Other provider';
  }
}

class _SignOutButton extends StatefulWidget {
  const _SignOutButton({required this.authService});

  final AuthService authService;

  @override
  State<_SignOutButton> createState() => _SignOutButtonState();
}

class _SignOutButtonState extends State<_SignOutButton> {
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    if (_isSigningOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again to continue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final controller = AppScope.of(context);

    setState(() => _isSigningOut = true);

    try {
      await widget.authService.signOut();
      await controller.clearSessionData();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _isSigningOut ? null : _signOut,
      icon: _isSigningOut
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.logout),
      label: Text(_isSigningOut ? 'Signing out...' : 'Sign out'),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Icon(
          Icons.chevron_right,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
