import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../models/activity_session.dart';
import '../services/activity_history_service.dart';
import '../widgets/app_widgets.dart';
import 'health_connect_settings_page.dart';
import 'hospital_search_page.dart';
import 'activities_page.dart';
import 'notifications_page.dart';
import 'sos_page.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final unreadCount = AppScope.of(context).unreadNotificationCount;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
      children: [
        const PageHeader(
          title: 'Services & Activities',
          subtitle: 'Emergency assistance, nearby hospitals, alerts & active sessions',
        ),
        _EmergencySosCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const SosPage()),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _DiscoveryTile(
                icon: Icons.local_hospital_rounded,
                color: const Color(0xFF4F67C8),
                title: 'Find Hospitals',
                description: 'Nearby care and directions',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const HospitalSearchPage(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DiscoveryTile(
                icon: Icons.notifications_active_outlined,
                color: const Color(0xFF8B69C7),
                title: 'Notifications',
                description: unreadCount == 0
                    ? 'Alerts and reminders'
                    : '$unreadCount unread alert${unreadCount == 1 ? '' : 's'}',
                badge: unreadCount == 0 ? null : '$unreadCount',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsPage(),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SectionHeading(
          title: 'Physical Activities',
          subtitle: 'Exercise, yoga, and sports with session timers',
          actionText: 'Session History',
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const ActivitiesPage(showHistory: true),
            ),
          ),
        ),
        _ActivityCategoryCard(
          icon: Icons.directions_walk_rounded,
          title: 'Exercise',
          description: 'Walking, stretching, and strength routines',
          color: const Color(0xFF25805D),
          category: ActivityCategory.exercises,
        ),
        const SizedBox(height: 9),
        _ActivityCategoryCard(
          icon: Icons.self_improvement_rounded,
          title: 'Yoga',
          description: 'Gentle movement and mindfulness routines',
          color: const Color(0xFF8B69C7),
          category: ActivityCategory.yoga,
        ),
        const SizedBox(height: 9),
        _ActivityCategoryCard(
          icon: Icons.sports_soccer_rounded,
          title: 'Sports',
          description: 'Browse sports and time a session',
          color: const Color(0xFF347AC5),
          category: ActivityCategory.sports,
        ),
        const SizedBox(height: 10),
        const _RecentActivityCard(),
        const SizedBox(height: 18),
        const SectionHeading(title: 'Device & Health Data Sync'),
        _HealthConnectShortcut(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const HealthConnectSettingsPage(),
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

class _DiscoveryTile extends StatelessWidget {
  const _DiscoveryTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const Spacer(),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE7EA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          color: Color(0xFF9E3346),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 11),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 10,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentActivityCard extends StatefulWidget {
  const _RecentActivityCard();

  @override
  State<_RecentActivityCard> createState() => _RecentActivityCardState();
}

class _RecentActivityCardState extends State<_RecentActivityCard> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ActivityHistoryService.revision,
      builder: (context, revision, _) => FutureBuilder<List<ActivitySessionRecord>>(
        key: ValueKey<int>(revision),
        future: ActivityHistoryService().load(),
        builder: (context, snapshot) {
        final records = snapshot.data ?? const <ActivitySessionRecord>[];
        final latest = records.isEmpty ? null : records.first;
        final localizations = MaterialLocalizations.of(context);
        final subtitle = snapshot.hasError
            ? 'Activity history could not be loaded.'
            : snapshot.connectionState != ConnectionState.done
                ? 'Loading saved session history'
                : latest == null
                    ? 'No completed sessions recorded yet'
                    : '${_formatDuration(latest.durationSeconds)} · ${localizations.formatMediumDate(latest.completedAt.toLocal())}';

        return SurfaceCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const ActivitiesPage(showHistory: true),
              ),
            ),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE5F4EC),
              child: Icon(Icons.history_rounded, color: Color(0xFF25805D)),
            ),
            title: Text(
              latest?.activityName ?? 'Recent activity session',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        );
        },
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    if (minutes == 0) return '$remainder sec session';
    if (remainder == 0) return '$minutes min session';
    return '$minutes min ${remainder.toString().padLeft(2, '0')} sec session';
  }
}

class _HealthConnectShortcut extends StatelessWidget {
  const _HealthConnectShortcut({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final status = app.healthConnectError ?? switch (
      app.healthConnectAvailability
    ) {
      'available' => app.healthData.hasAnyPermission
          ? 'Health Connect available; read permission granted'
          : 'Health Connect available; permission not granted',
      'unknown' => 'Connection status has not been checked',
      _ => 'Health Connect is unavailable on this device',
    };

    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: const Icon(
          Icons.health_and_safety_outlined,
          color: Color(0xFF0F766E),
          size: 28,
        ),
        title: const Text(
          'Health Connect',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(status),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _ActivityCategoryCard extends StatelessWidget {
  const _ActivityCategoryCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.category,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final ActivityCategory category;

  @override
  Widget build(BuildContext context) {
    return _ServiceItem(
      icon: icon,
      color: color,
      title: title,
      description: description,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ActivitiesPage(initialCategory: category),
        ),
      ),
    );
  }
}

class _EmergencySosCard extends StatelessWidget {
  const _EmergencySosCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF321D25)
        : const Color(0xFFFFF1F2);
    final border = isDark
        ? const Color(0xFF6B3441)
        : const Color(0xFFF3C6CC);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE34E61),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.emergency_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Emergency SOS',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Call 112 or share your location',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
                  label: const Text('Open emergency options'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFDF4055),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceItem extends StatelessWidget {
  const _ServiceItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
