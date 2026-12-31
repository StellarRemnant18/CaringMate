import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/app_state.dart';
import '../services/firebase_messaging_service.dart';
import '../widgets/app_widgets.dart';
import 'health_connect_settings_page.dart';

class AppPermissionsPage extends StatefulWidget {
  const AppPermissionsPage({super.key});

  @override
  State<AppPermissionsPage> createState() => _AppPermissionsPageState();
}

class _AppPermissionsPageState extends State<AppPermissionsPage> {
  final _messaging = FirebaseMessagingService();
  AuthorizationStatus? _notificationStatus;
  LocationPermission? _locationStatus;
  String? _statusError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _statusError = null;
    });
    try {
      final result = await Future.wait<Object>([
        _messaging.getPermissionStatus(),
        Geolocator.checkPermission(),
      ]);
      if (!mounted) return;
      setState(() {
        _notificationStatus = result[0] as AuthorizationStatus;
        _locationStatus = result[1] as LocationPermission;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _statusError = 'Some permission states could not be checked.';
        _loading = false;
      });
    }
  }

  Future<void> _requestNotifications() async {
    try {
      await _messaging.requestPermission();
      await _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not request notification access.'),
          ),
        );
      }
    }
  }

  Future<void> _requestLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!mounted) return;
      setState(() => _locationStatus = permission);
      if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not check location access.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final healthStatus = app.isHealthConnectAvailable
        ? app.healthData.hasAnyPermission
              ? 'Access granted'
              : 'No record permissions granted'
        : app.healthConnectAvailability == 'unavailable'
        ? 'Unavailable on this device'
        : 'Not available or not checked';

    return Scaffold(
      appBar: AppBar(title: const Text('App permissions')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SectionHeading(
            title: 'Android permission status',
            subtitle: 'Current device access used by CaringMate features',
          ),
          if (_statusError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _statusError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _PermissionTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: _loading
                      ? 'Checking…'
                      : _notificationLabel(_notificationStatus),
                  actionLabel:
                      _notificationStatus == AuthorizationStatus.authorized
                      ? 'Refresh'
                      : 'Allow',
                  onPressed: _loading ? null : _requestNotifications,
                ),
                const Divider(height: 1),
                _PermissionTile(
                  icon: Icons.location_on_outlined,
                  title: 'Location',
                  subtitle: _loading
                      ? 'Checking…'
                      : _locationLabel(_locationStatus),
                  actionLabel: 'Review',
                  onPressed: _loading ? null : _requestLocation,
                ),
                const Divider(height: 1),
                _PermissionTile(
                  icon: Icons.health_and_safety_outlined,
                  title: 'Health Connect',
                  subtitle: healthStatus,
                  actionLabel: 'Manage',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const HealthConnectSettingsPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Activity recognition',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text(
                  'CaringMate does not currently use phone sensors for automatic step counting or activity recognition, so it does not request this permission.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Refresh permission status'),
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: TextButton(onPressed: onPressed, child: Text(actionLabel)),
    );
  }
}

String _notificationLabel(AuthorizationStatus? status) => switch (status) {
  AuthorizationStatus.authorized => 'Allowed',
  AuthorizationStatus.provisional => 'Provisional',
  AuthorizationStatus.denied => 'Denied',
  AuthorizationStatus.deniedPermanently => 'Blocked in system settings',
  AuthorizationStatus.notDetermined => 'Not requested',
  null => 'Unavailable',
};

String _locationLabel(LocationPermission? status) => switch (status) {
  LocationPermission.always => 'Allowed all the time',
  LocationPermission.whileInUse => 'Allowed while using app',
  LocationPermission.denied => 'Denied',
  LocationPermission.deniedForever => 'Blocked in system settings',
  LocationPermission.unableToDetermine => 'Could not determine',
  null => 'Unavailable',
};
