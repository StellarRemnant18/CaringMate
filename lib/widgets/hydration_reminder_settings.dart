import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../services/local_notification_service.dart';
import '../services/reminder_scheduler.dart';

class HydrationReminderSettings extends StatefulWidget {
  const HydrationReminderSettings({super.key, required this.controller});

  final AppController controller;

  @override
  State<HydrationReminderSettings> createState() =>
      _HydrationReminderSettingsState();
}

class _HydrationReminderSettingsState extends State<HydrationReminderSettings> {
  bool _busy = false;

  Future<void> _updateSettings({
    bool? enabled,
    int? interval,
    int? startHour,
    int? endHour,
  }) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      final controller = widget.controller;
      final nextEnabled = enabled ?? controller.hydrationRemindersEnabled;

      if (nextEnabled) {
        final granted = await LocalNotificationService.instance
            .requestPermission();

        if (!granted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Notification permission was not granted. '
                  'Enable notifications in device settings to receive reminders.',
                ),
              ),
            );
          }
          return;
        }
      }

      controller.setHydrationReminderSettings(
        enabled: nextEnabled,
        intervalMinutes:
            interval ?? controller.hydrationReminderIntervalMinutes,
        startHour: startHour ?? controller.hydrationStartHour,
        endHour: endHour ?? controller.hydrationEndHour,
      );

      await ReminderScheduler.instance.synchronizeHydration(controller);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              nextEnabled
                  ? 'Hydration reminders updated.'
                  : 'Hydration reminders disabled.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update reminders: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _selectHour({required bool isStart}) async {
    final controller = widget.controller;
    final initialHour = isStart
        ? controller.hydrationStartHour
        : controller.hydrationEndHour;

    final initialTime = TimeOfDay(
      hour: initialHour == 24 ? 0 : initialHour,
      minute: 0,
    );

    final selected = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: isStart ? 'Reminder start time' : 'Reminder end time',
    );

    if (selected == null || !mounted) return;

    final selectedHour = selected.hour;
    final start = isStart ? selectedHour : controller.hydrationStartHour;
    final end = isStart ? controller.hydrationEndHour : selectedHour;

    if (start >= end) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The end time must be later than the start time.'),
        ),
      );
      return;
    }

    await _updateSettings(startHour: start, endHour: end);
  }

  String _formatHour(int hour) {
    final time = TimeOfDay(hour: hour == 24 ? 0 : hour, minute: 0);
    return hour == 24 ? '12:00 AM (midnight)' : time.format(context);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Hydration reminders',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                Switch(
                  value: controller.hydrationRemindersEnabled,
                  onChanged: _busy
                      ? null
                      : (value) => _updateSettings(enabled: value),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose when the app should send optional reminders. '
              'These settings do not prescribe how much water to drink.',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: controller.hydrationReminderIntervalMinutes,
              decoration: const InputDecoration(
                labelText: 'Reminder interval',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 15, child: Text('Every 15 minutes')),
                DropdownMenuItem(value: 30, child: Text('Every 30 minutes')),
                DropdownMenuItem(value: 45, child: Text('Every 45 minutes')),
                DropdownMenuItem(value: 60, child: Text('Every 1 hour')),
                DropdownMenuItem(value: 90, child: Text('Every 1.5 hours')),
                DropdownMenuItem(value: 120, child: Text('Every 2 hours')),
                DropdownMenuItem(value: 180, child: Text('Every 3 hours')),
                DropdownMenuItem(value: 240, child: Text('Every 4 hours')),
              ],
              onChanged: _busy || !controller.hydrationRemindersEnabled
                  ? null
                  : (value) {
                      if (value != null) {
                        _updateSettings(interval: value);
                      }
                    },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start time'),
              subtitle: Text(_formatHour(controller.hydrationStartHour)),
              trailing: const Icon(Icons.access_time),
              enabled: !_busy && controller.hydrationRemindersEnabled,
              onTap: () => _selectHour(isStart: true),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('End time'),
              subtitle: Text(_formatHour(controller.hydrationEndHour)),
              trailing: const Icon(Icons.access_time),
              enabled: !_busy && controller.hydrationRemindersEnabled,
              onTap: () => _selectHour(isStart: false),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}
