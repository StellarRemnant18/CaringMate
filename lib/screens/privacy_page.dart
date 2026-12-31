import 'package:flutter/material.dart';

import '../widgets/app_widgets.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & data protection')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: const [
          SectionHeading(
            title: 'Your data in CaringMate',
            subtitle: 'A clear summary of the current app behavior',
          ),
          _PrivacyCard(
            icon: Icons.health_and_safety_outlined,
            title: 'Health Connect',
            body: 'Health readings are accessed from Android Health Connect only after you grant permission. Readings are used for current values and weekly charts, and are not uploaded to Firestore or saved as a separate history. Your stress self-ratings, goals, and milestones are stored locally on this device and cleared when you sign out.',
          ),
          SizedBox(height: 10),
          _PrivacyCard(
            icon: Icons.medication_outlined,
            title: 'Medication and hydration logs',
            body: 'Medication reminders, water totals, display settings, notification entries, and the date of birth, blood group, and medical note you add to your profile are stored locally on this device. Personal health details are removed when you sign out.',
          ),
          SizedBox(height: 10),
          _PrivacyCard(
            icon: Icons.location_on_outlined,
            title: 'Location and hospital search',
            body: 'Location is requested when you start a nearby hospital search. Search coordinates are used to request place results from Geoapify.',
          ),
          SizedBox(height: 10),
          _PrivacyCard(
            icon: Icons.cloud_outlined,
            title: 'Account and notifications',
            body: 'Sign-in is handled by Firebase Authentication. Firebase Cloud Messaging is used for push notification permission and delivery features configured for this app.',
          ),
          SizedBox(height: 10),
          _PrivacyCard(
            icon: Icons.analytics_outlined,
            title: 'Diagnostics',
            body: 'Crash reports, app usage analytics, and performance collection are controlled by the Share diagnostics setting. You can turn collection off in Application settings.',
          ),
          SizedBox(height: 10),
          _PrivacyCard(
            icon: Icons.tune_rounded,
            title: 'Permission choices',
            body: 'You can review Android permissions in the app permission screen or in Android settings. Features that need access should remain unavailable when access is not granted.',
          ),
          SizedBox(height: 14),
          Text(
            'This screen describes the current app build. It is not a substitute for a formal privacy notice.',
            style: TextStyle(fontSize: 11, color: Colors.black54, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(body, style: const TextStyle(fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
