import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../widgets/app_widgets.dart';

class HealthConnectSettingsPage extends StatefulWidget {
  const HealthConnectSettingsPage({super.key});

  @override
  State<HealthConnectSettingsPage> createState() =>
      _HealthConnectSettingsPageState();
}

class _HealthConnectSettingsPageState extends State<HealthConnectSettingsPage> {
  bool _loading = false;
  bool _requesting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshStatus());
  }

  Future<void> _refreshStatus() async {
    if (!mounted) return;
    final app = AppScope.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await app.checkHealthConnectAvailability();
      if (app.isHealthConnectAvailable) {
        await app.refreshHealthData();
      }
    } catch (error) {
      _error = 'Health Connect status could not be refreshed: $error';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _requestAccess() async {
    if (_requesting) return;
    final app = AppScope.of(context);
    setState(() {
      _requesting = true;
      _error = null;
    });

    try {
      final availability = await app.checkHealthConnectAvailability();
      if (availability != 'available') {
        if (mounted) {
          setState(() {
            _error =
                app.healthConnectError ??
                'Health Connect is unavailable on this device.';
          });
        }
        return;
      }

      await app.requestHealthPermissions();
      if (app.healthData.hasAnyPermission) {
        await app.refreshHealthData();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              app.healthData.hasAnyPermission
                  ? 'Health Connect access updated.'
                  : 'No Health Connect permissions were granted.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = 'Could not open Health Connect permissions: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final health = app.healthData;
    final connected = app.isHealthConnectAvailable;

    return Scaffold(
      appBar: AppBar(title: const Text('Health Connect access')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          const SectionHeading(
            title: 'Android Health Connect',
            subtitle: 'Read-only access controlled by Android',
          ),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFDDF3EE),
                      child: Icon(
                        Icons.health_and_safety_rounded,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Vendor-neutral health data',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    StatusPill(
                      label: connected ? 'Available' : 'Unavailable',
                      positive: connected,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'CaringMate reads supported records through Android Health Connect. Android shows the system permission sheet and keeps the final choice with you.',
                  style: TextStyle(fontSize: 12, height: 1.45),
                ),
                if (_loading) ...[
                  const SizedBox(height: 14),
                  const LinearProgressIndicator(),
                ],
                if (_error != null || app.healthConnectError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error ?? app.healthConnectError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _requesting ? null : _requestAccess,
                    icon: _requesting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.security_rounded),
                    label: Text(
                      _requesting
                          ? 'Opening Android permissions…'
                          : 'Review Android permissions',
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _loading ? null : _refreshStatus,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Refresh access status'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(
            title: 'Record types',
            subtitle: 'Grant or revoke each record type in Android settings',
          ),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _RecordAccessTile(
                  icon: Icons.directions_walk_rounded,
                  title: 'Steps',
                  recordType: 'StepsRecord',
                  supported: true,
                  granted: health.stepsPermissionGranted,
                ),
                const Divider(height: 1),
                _RecordAccessTile(
                  icon: Icons.favorite_rounded,
                  title: 'Heart rate',
                  recordType: 'HeartRateRecord',
                  supported: true,
                  granted: health.heartRatePermissionGranted,
                ),
                const Divider(height: 1),
                _RecordAccessTile(
                  icon: Icons.air_rounded,
                  title: 'Blood oxygen',
                  recordType: 'OxygenSaturationRecord',
                  supported: false,
                ),
                const Divider(height: 1),
                _RecordAccessTile(
                  icon: Icons.monitor_heart_outlined,
                  title: 'Blood pressure',
                  recordType: 'BloodPressureRecord',
                  supported: true,
                  granted: health.bloodPressurePermissionGranted,
                ),
                const Divider(height: 1),
                _RecordAccessTile(
                  icon: Icons.route_rounded,
                  title: 'Walking and running distance',
                  recordType: 'DistanceRecord',
                  supported: true,
                  granted: health.distancePermissionGranted,
                ),
                const Divider(height: 1),
                _RecordAccessTile(
                  icon: Icons.bedtime_outlined,
                  title: 'Sleep duration',
                  recordType: 'SleepSessionRecord',
                  supported: true,
                  granted: health.sleepPermissionGranted,
                ),
                const Divider(height: 1),
                _RecordAccessTile(
                  icon: Icons.local_fire_department_outlined,
                  title: 'Active calories burned',
                  recordType: 'ActiveCaloriesBurnedRecord',
                  supported: true,
                  granted: health.caloriesPermissionGranted,
                ),
                const Divider(height: 1),
                _RecordAccessTile(
                  icon: Icons.self_improvement_outlined,
                  title: 'Mindfulness',
                  recordType: 'MindfulnessSessionRecord',
                  supported: health.mindfulnessSupported,
                  granted: health.mindfulnessPermissionGranted,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SurfaceCard(
            child: Text(
              'Stress is recorded only when you choose a daily self-rating in CaringMate; it is not a Health Connect measurement. Blood pressure goals are personal targets that you enter yourself.',
              style: TextStyle(fontSize: 12, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordAccessTile extends StatelessWidget {
  const _RecordAccessTile({
    required this.icon,
    required this.title,
    required this.recordType,
    required this.supported,
    this.granted = false,
  });

  final IconData icon;
  final String title;
  final String recordType;
  final bool supported;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    final status = !supported
        ? 'Not available'
        : granted
        ? 'Granted'
        : 'Not granted';
    final color = !supported
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : granted
        ? const Color(0xFF21845B)
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(recordType),
      trailing: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
