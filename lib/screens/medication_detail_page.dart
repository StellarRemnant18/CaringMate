import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../widgets/app_widgets.dart';

class MedicationDetailPage extends StatelessWidget {
  const MedicationDetailPage({
    super.key,
    required this.entry,
  });

  final MedicationEntry entry;

  @override
  Widget build(BuildContext context) {
    final reminderLabel = entry.reminderEnabled && entry.hasReminder
        ? 'Daily at ${TimeOfDay(hour: entry.reminderHour!, minute: entry.reminderMinute!).format(context)}'
        : 'No daily notification scheduled';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medication details'),
        actions: [
          IconButton(
            tooltip: 'Edit reminder',
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Color(0xFFDDF3EE),
                  child: Icon(Icons.medication_outlined, color: Color(0xFF0F766E), size: 28),
                ),
                const SizedBox(height: 14),
                Text(entry.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                if (entry.dosage.isNotEmpty)
                  Text(
                    '${entry.dosage}${entry.form.isNotEmpty ? ' · ${entry.form}' : ''}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                if (entry.purpose.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(entry.purpose),
                ],
                const Divider(height: 24),
                _DetailRow(
                  label: 'Frequency',
                  value: entry.frequency.isNotEmpty
                      ? entry.frequency
                      : entry.schedule,
                ),
                if (entry.times.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Schedule times', value: entry.times.join(', ')),
                ],
                if (entry.schedule.isNotEmpty && entry.frequency.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Schedule notes', value: entry.schedule),
                ],
                if (entry.remainingCount != null) ...[
                  const SizedBox(height: 12),
                  _DetailRow(
                    label: 'Supply left',
                    value: '${entry.remainingCount} ${entry.form.toLowerCase()}${entry.remainingCount == 1 ? '' : 's'}',
                  ),
                ],
                if (entry.instructions.isNotEmpty) ...[
                  const Divider(height: 24),
                  const Text('Intake instructions', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Text(entry.instructions),
                ],
                if (entry.notes.trim().isNotEmpty) ...[
                  const Divider(height: 24),
                  const Text('Notes', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Text(entry.notes),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Reminder'),
                  subtitle: Text(reminderLabel),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.check_circle_outline_rounded),
                  title: const Text('Completion status'),
                  subtitle: Text(
                    entry.isCompleted
                        ? 'Marked taken'
                        : entry.isSkipped
                            ? 'Skipped today'
                            : 'Pending',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'CaringMate stores the reminder information you entered. Follow the instructions provided by your healthcare professional for medicine use.',
            style: TextStyle(fontSize: 11, color: Colors.black54, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
