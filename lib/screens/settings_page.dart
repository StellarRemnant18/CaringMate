import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../services/firebase_bootstrap.dart';
import '../services/reminder_scheduler.dart';
import '../widgets/app_widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _updatingChime = false;
  bool _updatingDiagnostics = false;

  Future<void> _setUnits(AppController app, bool useImperialUnits) async {
    try {
      await app.setUseImperialUnits(useImperialUnits);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save unit preference: $error')),
      );
    }
  }

  Future<void> _setReminderChime(AppController app, bool enabled) async {
    if (_updatingChime) return;
    setState(() => _updatingChime = true);
    var preferenceSaved = false;
    try {
      await app.setReminderChimeEnabled(enabled);
      preferenceSaved = true;
      await ReminderScheduler.instance.synchronizeAll(app);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            preferenceSaved
                ? 'Reminder sound was saved, but reminders could not be updated: $error'
                : 'Could not save reminder sound: $error',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _updatingChime = false);
    }
  }

  Future<void> _setDiagnostics(AppController app, bool enabled) async {
    if (_updatingDiagnostics) return;
    setState(() => _updatingDiagnostics = true);
    final previousValue = app.diagnosticsEnabled;
    try {
      await app.setDiagnosticsEnabled(enabled);
      await FirebaseBootstrap.setDiagnosticsCollectionEnabled(enabled);
    } catch (error) {
      var failureMessage = 'Could not update diagnostics setting: $error';
      try {
        await FirebaseBootstrap.setDiagnosticsCollectionEnabled(previousValue);
      } catch (rollbackError) {
        failureMessage +=
            ' Firebase collection could not be restored: $rollbackError';
      }
      if (app.diagnosticsEnabled != previousValue) {
        try {
          await app.setDiagnosticsEnabled(previousValue);
        } catch (rollbackError) {
          failureMessage +=
              ' The saved preference could not be restored: $rollbackError';
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failureMessage)));
    } finally {
      if (mounted) setState(() => _updatingDiagnostics = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SectionHeading(
            title: 'Appearance',
            subtitle: 'Choose how CaringMate looks on this device',
          ),
          SurfaceCard(
            child: Column(
              children: [
                _ThemeOption(
                  title: 'System default',
                  subtitle: 'Follow your device appearance',
                  value: ThemeMode.system,
                  groupValue: app.themeMode,
                  onChanged: app.setThemeMode,
                ),
                _ThemeOption(
                  title: 'Light',
                  subtitle: 'Use the light appearance',
                  value: ThemeMode.light,
                  groupValue: app.themeMode,
                  onChanged: app.setThemeMode,
                ),
                _ThemeOption(
                  title: 'Dark',
                  subtitle: 'Use the dark appearance',
                  value: ThemeMode.dark,
                  groupValue: app.themeMode,
                  onChanged: app.setThemeMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(
            title: 'Preferences',
            subtitle: 'Personalize measurements and reminders',
          ),
          SurfaceCard(
            child: Column(
              children: [
                RadioGroup<bool>(
                  groupValue: app.useImperialUnits,
                  onChanged: (value) {
                    if (value != null) _setUnits(app, value);
                  },
                  child: const Column(
                    children: [
                      RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Metric (ml)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('Show hydration volumes in millilitres'),
                        value: false,
                      ),
                      RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'US customary (fl oz)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Show hydration volumes in fluid ounces',
                        ),
                        value: true,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reminder chime'),
                  subtitle: const Text(
                    'Play a sound for medication and hydration reminders',
                  ),
                  value: app.reminderChimeEnabled,
                  onChanged: _updatingChime
                      ? null
                      : (enabled) => _setReminderChime(app, enabled),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(
            title: 'Privacy and data',
            subtitle: 'How CaringMate handles sensitive information',
          ),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _PrivacyNote(
                  icon: Icons.health_and_safety_outlined,
                  title: 'Health data permissions',
                  body:
                      'Request only the Health Connect record types required '
                      'for a user-visible feature. Explain why each permission '
                      'is needed and allow access to be revoked.',
                ),
                Divider(height: 24),
                _PrivacyNote(
                  icon: Icons.lock_outline,
                  title: 'Credentials and API keys',
                  body:
                      'Do not embed private server credentials, OAuth client '
                      'secrets or unrestricted API keys in the Flutter app.',
                ),
                Divider(height: 24),
                _PrivacyNote(
                  icon: Icons.cloud_outlined,
                  title: 'Cloud storage',
                  body:
                      'Do not upload every health record by default. Define '
                      'the purpose, user consent, retention and Firestore '
                      'security rules before storing health information.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Share diagnostics'),
              subtitle: const Text(
                'Allow Firebase to collect crash reports, app usage analytics, '
                'and performance data.',
              ),
              value: app.diagnosticsEnabled,
              onChanged: _updatingDiagnostics
                  ? null
                  : (enabled) => _setDiagnostics(app, enabled),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Application'),
          OutlinedButton.icon(
            onPressed: () => showInfoDialog(
              context,
              title: 'About CaringMate',
              message:
                  'CaringMate is a development application focused on '
                  'healthcare assistance and accessibility. Authentication, '
                  'Firebase services, hospital search and SOS functionality '
                  'have been implemented. Other features and integrations '
                  'are still under development and require further testing '
                  'before release.',
            ),
            icon: const Icon(Icons.info_outline),
            label: const Text('About this application'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ApplicationWorkflowPage(),
                ),
              );
            },
            icon: const Icon(Icons.account_tree_outlined),
            label: const Text('Application Workflow'),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'CaringMate · Development build',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class ApplicationWorkflowPage extends StatelessWidget {
  const ApplicationWorkflowPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Application Workflow')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'How CaringMate receives health data',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Follow the journey of health information from your '
              'mobile phone or smartwatch to CaringMate.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),

            _WorkflowStep(
              icon: Icons.watch_outlined,
              number: '01',
              title: 'Smartwatch',
              description:
                  'A compatible smartwatch can collect health information '
                  'such as heart rate, sleep, activity and other measurements.',
            ),
            const _WorkflowArrow(),

            _WorkflowStep(
              icon: Icons.phone_android,
              number: '02',
              title: 'Device Companion App',
              description:
                  'The smartwatch manufacturer’s companion application '
                  'synchronizes supported health records with the phone.',
            ),
            const _WorkflowArrow(),

            _WorkflowStep(
              icon: Icons.favorite_outline,
              number: '03',
              title: 'Health App / Google Fit',
              description:
                  'A compatible health application may receive or share '
                  'health records. This step depends on the device and '
                  'application integration.',
            ),
            const _WorkflowArrow(),

            _WorkflowStep(
              icon: Icons.health_and_safety_outlined,
              number: '04',
              title: 'Google Health Connect',
              description:
                  'Health Connect allows compatible applications to '
                  'share health records with authorized applications. '
                  'The required permissions must be granted.',
              highlighted: true,
            ),
            const _WorkflowArrow(),

            _WorkflowStep(
              icon: Icons.shield_outlined,
              number: '05',
              title: 'CaringMate',
              description:
                  'CaringMate reads the available, authorized health '
                  'records and displays the information in its dashboard '
                  'and health sections.',
              highlighted: true,
            ),

            const SizedBox(height: 24),

            Text(
              'Important information',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _WorkflowNote(
              icon: Icons.directions_walk,
              title: 'Phone-based steps',
              description:
                  'A compatible phone may record steps without a '
                  'smartwatch. Other health measurements may require '
                  'a compatible device or application.',
            ),
            _WorkflowNote(
              icon: Icons.sync,
              title: 'Data synchronization',
              description:
                  'The source application must support Health Connect '
                  'and successfully synchronize its records. Connecting '
                  'a device alone does not guarantee that data is shared.',
            ),
            _WorkflowNote(
              icon: Icons.lock_outline,
              title: 'Permissions and privacy',
              description:
                  'Grant CaringMate the required Health Connect '
                  'permissions to read the health information you choose '
                  'to share.',
            ),
            _WorkflowNote(
              icon: Icons.info_outline,
              title: 'Missing health data',
              description:
                  'CaringMate cannot create missing health records or '
                  'force another application to synchronize data. '
                  'If a measurement is unavailable in Health Connect, '
                  'it may not appear in CaringMate.',
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkflowStep extends StatelessWidget {
  const _WorkflowStep({
    required this.icon,
    required this.number,
    required this.title,
    required this.description,
    this.highlighted = false,
  });

  final IconData icon;
  final String number;
  final String title;
  final String description;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: highlighted
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted
              ? colors.primary.withValues(alpha: 0.4)
              : colors.outlineVariant,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: highlighted
                ? colors.primary
                : colors.secondaryContainer,
            child: Icon(
              icon,
              color: highlighted
                  ? colors.onPrimary
                  : colors.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  number,
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkflowArrow extends StatelessWidget {
  const _WorkflowArrow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Icon(
        Icons.arrow_downward_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: 28,
      ),
    );
  }
}

class _WorkflowNote extends StatelessWidget {
  const _WorkflowNote({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary, size: 23),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(description),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final ThemeMode value;
  final ThemeMode groupValue;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      value: value,
      groupValue: groupValue,
      onChanged: (selected) {
        if (selected != null) {
          onChanged(selected);
        }
      },
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: colors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                body,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
