import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../widgets/app_widgets.dart';
import '../widgets/hydration_week_summary.dart';
import 'hydration_settings_page.dart';

class HydrationPage extends StatelessWidget {
  const HydrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final targetMl = app.hydrationGoalMl;
    final colors = Theme.of(context).colorScheme;
    final progress = (app.waterIntakeMl / targetMl).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('Hydration tracker')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SurfaceCard(
            child: Column(
              children: [
                Icon(Icons.water_drop_rounded, color: colors.primary, size: 48),
                const SizedBox(height: 10),
                Text(
                  app.formatVolume(app.waterIntakeMl),
                  style: TextStyle(
                    fontSize: 32,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'Water manually logged in this session',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 12,
                    backgroundColor: colors.surfaceContainerHighest,
                    color: const Color(0xFF2C9BC7),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Your tracking target is a personal setting, not a medical recommendation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.flag_outlined, color: colors.primary),
              title: const Text('Personal tracking target'),
              subtitle: Text(
                '${app.formatVolume(targetMl)} per day · not a prescription',
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const HydrationSettingsPage(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(
            title: 'Add water',
            subtitle: 'Select the amount you want to record',
          ),
          Row(
            children: [
              const Expanded(
                child: _WaterButton(amount: 150, label: 'Small cup'),
              ),
              const SizedBox(width: 9),
              const Expanded(child: _WaterButton(amount: 250, label: 'Glass')),
              const SizedBox(width: 9),
              const Expanded(child: _WaterButton(amount: 500, label: 'Bottle')),
            ],
          ),
          const SizedBox(height: 18),
          const SectionHeading(
            title: 'Recent water log',
            subtitle: 'Entries recorded on this device today',
          ),
          if (app.hydrationEntries.isEmpty)
            SurfaceCard(
              child: Text(
                'No individual water entries are saved for today yet.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (final entry in app.hydrationEntries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SurfaceCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      child: Icon(
                        Icons.water_drop_outlined,
                        color: colors.primary,
                      ),
                    ),
                    title: Text(
                      '+${app.formatVolume(entry.amountMl)}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${entry.containerLabel.isEmpty ? 'Water' : entry.containerLabel} · ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(entry.recordedAt.toLocal()))}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Remove entry',
                      onPressed: () =>
                          AppScope.of(context).removeWaterEntry(entry.id),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 18),
          HydrationWeekSummary(targetMl: targetMl),
          const SizedBox(height: 18),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('Goal & reminder settings'),
              subtitle: Text(
                app.hydrationRemindersEnabled
                    ? 'Reminders enabled · every ${app.hydrationReminderIntervalMinutes} minutes'
                    : 'Reminders are currently off',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const HydrationSettingsPage(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: app.waterIntakeMl == 0
                ? null
                : () => _confirmReset(context),
            icon: const Icon(Icons.refresh),
            label: const Text('Reset session counter'),
          ),
          const SizedBox(height: 14),
          Text(
            'Fluid needs vary. This tracker is a simple personal log and does '
            'not prescribe a daily intake target. Follow advice from a '
            'qualified healthcare professional where appropriate.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset counter?'),
        content: const Text('Clear the water entries from this session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      AppScope.of(context).resetWater();
    }
  }
}

class _WaterButton extends StatelessWidget {
  const _WaterButton({required this.amount, required this.label});
  final int amount;
  final String label;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return OutlinedButton(
      onPressed: () => app.addWater(amount, containerLabel: label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(
        '+ ${app.formatVolume(amount)}\n$label',
        textAlign: TextAlign.center,
      ),
    );
  }
}
