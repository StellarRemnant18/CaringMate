import 'package:flutter/material.dart';
import 'first_aid_home_page.dart';
import '../core/app_navigation.dart';
import 'sos_page.dart';
import 'activities_page.dart';
import '../core/app_state.dart';
import '../services/activity_history_service.dart';
import '../models/activity_session.dart';
import '../widgets/app_widgets.dart';
import '../widgets/caring_mate_brand.dart';
import 'hospital_search_page.dart';
import 'medication_page.dart';
import 'notifications_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.displayName});

  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final columns = width >= 800 ? 4 : 2;
    final app = AppScope.of(context);
    final health = app.healthData;
    final bloodPressureValue =
        health.systolicMmHg != null && health.diastolicMmHg != null
        ? '${health.systolicMmHg!.round()}/${health.diastolicMmHg!.round()}'
        : '--';

    final bloodPressureUnit =
        health.systolicMmHg != null && health.diastolicMmHg != null
        ? 'mmHg'
        : 'Not available';

    final heartRateValue = health.heartRateBpm == null
        ? '--'
        : health.heartRateBpm!.round().toString();

    final stepsValue = health.hasStepsData ? health.steps.toString() : '--';

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _TopBar()),
        SliverToBoxAdapter(child: _WelcomeCard(displayName: displayName)),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          sliver: SliverToBoxAdapter(
            child: SectionHeading(
              title: 'Health vitals & movement',
              subtitle: health.hasAnyHealthData
                  ? 'Readings available from Android Health Connect'
                  : 'No synced readings available yet',
              actionText: 'View details',
              onAction: () => AppShellNavigation.of(context).selectTab(1),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverGrid(
            delegate: SliverChildListDelegate(<Widget>[
              HealthMetricCard(
                title: 'Heart rate',
                value: heartRateValue,
                unit: 'BPM',
                icon: Icons.favorite_rounded,
                color: const Color(0xFFE85D75),
              ),
              const HealthMetricCard(
                title: 'Blood oxygen',
                value: '—',
                unit: 'Not available',
                icon: Icons.air_rounded,
                color: Color(0xFF269B83),
              ),
              HealthMetricCard(
                title: 'Blood pressure',
                value: bloodPressureValue,
                unit: bloodPressureUnit,
                icon: Icons.monitor_heart_rounded,
                color: const Color(0xFF477ED4),
              ),
              HealthMetricCard(
                title: 'Steps today',
                value: stepsValue,
                unit: 'steps',
                icon: Icons.directions_walk_rounded,
                color: const Color(0xFFE49A36),
              ),
            ]),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.20,
            ),
          ),
        ),

        if (app.isHealthDataLoading)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(18, 12, 18, 0),
            sliver: SliverToBoxAdapter(child: LinearProgressIndicator()),
          ),

        if (app.healthConnectError != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                app.healthConnectError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
          ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
          sliver: SliverToBoxAdapter(
            child: Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: app.isHealthDataLoading
                    ? null
                    : () => _syncDashboardHealth(context, app),
                icon: app.isHealthDataLoading
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded),
                label: const Text('Sync Health Data'),
              ),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
          sliver: const SliverToBoxAdapter(
            child: SectionHeading(
              title: 'Quick actions',
              subtitle: 'Everyday care & assistance',
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverToBoxAdapter(child: _QuickActions(columns: 4)),
        ),

       SliverPadding(
  padding: const EdgeInsets.symmetric(horizontal: 18),
  sliver: SliverToBoxAdapter(
    child: Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              AppShellNavigation.of(context).openPage(
                3,
                const SosPage(),
              );
            },
            icon: const Icon(Icons.emergency_rounded),
            label: const Text('SOS'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              AppShellNavigation.of(context).openPage(
                2,
                const FirstAidHomePage(),
              );
            },
            icon: const Icon(Icons.medical_services_rounded),
            label: const Text('First Aid'),
          ),
        ),
      ],
    ),
  ),
),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
          sliver: const SliverToBoxAdapter(
            child: SectionHeading(
              title: 'Daily wellness',
              subtitle: 'Keep small routines on track',
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
          sliver: const SliverToBoxAdapter(child: _WellnessSummaryCard()),
        ),
      ],
    );
  }
}

Future<void> _syncDashboardHealth(
  BuildContext context,
  AppController app,
) async {
  try {
    if (!app.healthData.hasAnyPermission) {
      await app.requestHealthPermissions();
    } else {
      await app.refreshHealthData();
    }

    if (!context.mounted) return;

    final message = !app.healthData.hasAnyPermission
        ? 'Health Connect permissions were not granted.'
        : app.healthData.hasAnyHealthData
        ? 'Health data synchronized successfully.'
        : 'Sync completed. No health records found.';

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  } catch (error) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Health sync failed: $error')));
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final unreadCount = AppScope.of(context).unreadNotificationCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Row(
        children: [
          const Expanded(child: CaringMateWordmark(compact: true)),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () =>
                AppShellNavigation.of(context)
                    .openPage(3, const NotificationsPage()),
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({this.displayName});
  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hour = DateTime.now().hour;

    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    final firstName = displayName?.trim().split(RegExp(r'\s+')).first;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF31514C) : const Color(0xFFB8E5DC),
        ),
        gradient: LinearGradient(
          colors: isDark
              ? const <Color>[
                  Color(0xFF17342F),
                  Color(0xFF172B29),
                  Color(0xFF17252A),
                ]
              : const <Color>[
                  Color(0xFFE4F7F3),
                  Color(0xFFFFFFFF),
                  Color(0xFFF1F8F7),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting${firstName?.isNotEmpty == true ? ', $firstName' : ''}',
                  style: const TextStyle(
                    color: Color(0xFF0F766E),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Your Daily Health\nOverview',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    height: 1.18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your health and everyday care, together.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CaringMateLogoMark(size: 58, darkSurface: isDark),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.columns});

  final int columns;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 500;
    final app = AppScope.of(context);
    final actions = <_QuickActionItem>[
      _QuickActionItem(
        title: '+${app.formatVolume(250)}',
        icon: Icons.water_drop_rounded,
        color: const Color(0xFF2C9BC7),
        onTap: () {
          app.addWater(250, containerLabel: 'Glass');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${app.formatVolume(250)} logged')),
          );
        },
      ),
      _QuickActionItem(
        title: 'Hospitals',
        icon: Icons.local_hospital_rounded,
        color: const Color(0xFF347AC5),
        onTap: () =>
            AppShellNavigation.of(context)
                .openPage(3, const HospitalSearchPage()),
      ),
      _QuickActionItem(
        title: 'Add Med',
        icon: Icons.medication_rounded,
        color: const Color(0xFF279B76),
        onTap: () =>
            AppShellNavigation.of(context).openPage(2, const MedicationPage()),
      ),
      _QuickActionItem(
        title: 'Activity',
        icon: Icons.fitness_center_rounded,
        color: const Color(0xFF25805D),
        onTap: () =>
            AppShellNavigation.of(context).openPage(3, const ActivitiesPage()),
      ),
    ];

    return GridView.builder(
      itemCount: actions.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: compact ? 0.80 : 1.10,
      ),
      itemBuilder: (context, index) {
        final item = actions[index];

        return Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(17),
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: item.onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: item.color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Icon(item.icon, color: item.color, size: 19),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 11,
                      height: 1.05,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickActionItem {
  const _QuickActionItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _WellnessSummaryCard extends StatefulWidget {
  const _WellnessSummaryCard();

  @override
  State<_WellnessSummaryCard> createState() => _WellnessSummaryCardState();
}

class _WellnessSummaryCardState extends State<_WellnessSummaryCard> {
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final displayReference = app.hydrationGoalMl;
    final progress = (app.waterIntakeMl / displayReference)
        .clamp(0, 1)
        .toDouble();
    final pending = app.medications
        .where((item) => !item.isCompleted && !item.isSkipped)
        .length;

    return SurfaceCard(
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Icon(Icons.water_drop_rounded, color: colors.primary),
            ),
            title: const Text('Hydration progress'),
            subtitle: Text(
              '${app.formatVolume(app.waterIntakeMl)} logged · '
              '${app.formatVolume(displayReference)} personal tracking target',
            ),
            trailing: Text(
              '${(progress * 100).round()}%',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: colors.primary,
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: colors.surfaceContainerHighest,
              color: const Color(0xFF2C9BC7),
            ),
          ),
          const Divider(height: 18),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: colors.secondaryContainer,
              child: Icon(Icons.medication_outlined, color: colors.secondary),
            ),
            title: const Text('Medication schedule'),
            subtitle: Text(
              '$pending scheduled dose${pending == 1 ? '' : 's'} remaining',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => AppShellNavigation.of(context).selectTab(2),
          ),
          const Divider(height: 18),
          ValueListenableBuilder<int>(
            valueListenable: ActivityHistoryService.revision,
            builder: (context, revision, _) =>
                FutureBuilder<List<ActivitySessionRecord>>(
                  key: ValueKey<int>(revision),
                  future: ActivityHistoryService().load(),
                  builder: (context, snapshot) {
                    final latest = snapshot.data?.firstOrNull;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE5F4E8),
                        child: Icon(
                          Icons.directions_walk_rounded,
                          color: Color(0xFF25805D),
                        ),
                      ),
                      title: const Text(
                        'Recent movement',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        latest == null
                            ? 'No timed sessions saved yet'
                            : '${latest.activityName} · ${_formatDuration(latest.durationSeconds)}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => AppShellNavigation.of(context)
                          .openPage(3, const ActivitiesPage(showHistory: true)),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}

String _formatDuration(int seconds) {
  final minutes = seconds ~/ 60;
  final remainingSeconds = seconds % 60;
  return minutes > 0
      ? '${minutes}m ${remainingSeconds}s'
      : '${remainingSeconds}s';
}
