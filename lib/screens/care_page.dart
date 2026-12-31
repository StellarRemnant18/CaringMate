import 'package:flutter/material.dart';
import 'first_aid_home_page.dart';
import '../core/app_state.dart';
import '../models/app_models.dart';
import '../widgets/app_widgets.dart';
import '../widgets/hydration_week_summary.dart';
import 'hydration_page.dart';
import 'hydration_settings_page.dart';
import 'medication_detail_page.dart';
import 'medication_history_page.dart';
import 'medication_page.dart';

class CarePage extends StatefulWidget {
  const CarePage({super.key});

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  static const _waterOptions = <MapEntry<int, String>>[
    MapEntry(150, 'Small Cup'),
    MapEntry(250, 'Glass'),
    MapEntry(500, 'Bottle'),
  ];

  String _activeSection = 'Overview';
  final _customWaterController = TextEditingController();

  @override
  void dispose() {
    _customWaterController.dispose();
    super.dispose();
  }

  void _logCustomWater(AppController app) {
    final int amount;
    try {
      amount = app.parseVolume(_customWaterController.text);
    } on FormatException {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid water amount.')),
      );
      return;
    }
    if (amount < 50 || amount > 1500) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            app.useImperialUnits
                ? 'Enter an amount from 1.7 to 50.7 fl oz.'
                : 'Enter an amount from 50 to 1,500 ml.',
          ),
        ),
      );
      return;
    }
    app.addWater(amount, containerLabel: 'Custom Intake');
    _customWaterController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final hydrationGoalMl = app.hydrationGoalMl;
    final hydrationProgress = (app.waterIntakeMl / hydrationGoalMl)
        .clamp(0.0, 1.0)
        .toDouble();
    final pendingCount = app.medications
        .where((entry) => !entry.isCompleted && !entry.isSkipped)
        .length;
    final recentWater = app.hydrationEntries.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
      children: [
        PageHeader(
          title: 'Everyday Care',
          subtitle: 'Medication reminders and hydration tracking',
          trailing: FilledButton.icon(
            onPressed: () => openMedicationForm(context),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 11),
            ),
            icon: const Icon(Icons.add_rounded, size: 17),
            label: const Text('Add Med'),
          ),
        ),
       SegmentedButton<String>(
  segments: const [
    ButtonSegment(value: 'Overview', label: Text('Overview')),
    ButtonSegment(value: 'Medications', label: Text('Medications')),
    ButtonSegment(value: 'Hydration', label: Text('Hydration')),
    ButtonSegment(value: 'First Aid', label: Text('First Aid')),
  ],
  selected: <String>{_activeSection},
  onSelectionChanged: (selection) =>
      setState(() => _activeSection = selection.first),
),
        if (_activeSection == 'Overview' ||
    _activeSection == 'Medications') ...[
          const SizedBox(height: 14),
          SurfaceCard(
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFDDF3EE),
                  child: Icon(
                    Icons.medication_outlined,
                    color: Color(0xFF0F766E),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pendingCount == 0
                            ? 'Medication routine'
                            : '$pendingCount reminder${pendingCount == 1 ? '' : 's'} pending',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        app.medications.isEmpty
                            ? 'Add reminders from instructions you already have.'
                            : '${app.medications.length} saved medication entr${app.medications.length == 1 ? 'y' : 'ies'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Medication history',
                  onPressed: () => _open(const MedicationHistoryPage()),
                  icon: const Icon(Icons.history_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionHeading(
            title: 'Medication schedule',
            subtitle: 'Your saved reminders for today',
            actionText: 'Manage',
            onAction: () => _open(const MedicationPage()),
          ),
          if (app.medications.isEmpty)
            SurfaceCard(
              child: Column(
                children: [
                  const EmptyState(
                    icon: Icons.medication_outlined,
                    title: 'No medication reminders',
                    message: 'Create a reminder using instructions already provided by your healthcare professional.',
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () => _open(const MedicationPage()),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add medication reminder'),
                  ),
                ],
              ),
            )
          else
            for (final medication in app.medications)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _MedicationScheduleCard(
                  medication: medication,
                  onTake: () => app.toggleMedication(medication.id, true),
                  onSkip: () => app.skipMedication(medication.id),
                  onUndo: () => app.toggleMedication(medication.id, false),
                  onDetails: () =>
                      _open(MedicationDetailPage(entry: medication)),
                ),
              ),
        ],
        if (_activeSection == 'Overview' ||
    _activeSection == 'Hydration') ...[
          const SizedBox(height: 12),
          SectionHeading(
            title: 'Hydration tracker',
            subtitle: 'Water entries recorded on this device today',
            actionText: 'Goal & alerts',
            onAction: () => _open(const HydrationSettingsPage()),
          ),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFE1F1FA),
                      child: Icon(
                        Icons.water_drop_rounded,
                        color: Color(0xFF2C9BC7),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${app.formatVolume(app.waterIntakeMl)} logged',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const Text(
                            'Personal tracking target; not a medical recommendation.',
                            style: TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Text('${(hydrationProgress * 100).round()}%'),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: hydrationProgress,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFE7F0EE),
                    color: const Color(0xFF2C9BC7),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${app.formatVolume(app.waterIntakeMl)} of '
                  '${app.formatVolume(hydrationGoalMl)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (
                      var index = 0;
                      index < _waterOptions.length;
                      index++
                    ) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => app.addWater(
                            _waterOptions[index].key,
                            containerLabel: _waterOptions[index].value,
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '+${app.formatVolume(_waterOptions[index].key)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _waterOptions[index].value,
                                style: const TextStyle(fontSize: 9),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (index < _waterOptions.length - 1)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customWaterController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Custom amount (${app.volumeUnit})',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => _logCustomWater(app),
                      child: const Text('Log water'),
                    ),
                  ],
                ),
                if (recentWater.isNotEmpty) ...[
                  const Divider(height: 22),
                  for (final entry in recentWater)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(
                        Icons.water_drop_outlined,
                        color: Color(0xFF2C9BC7),
                      ),
                      title: Text('+${app.formatVolume(entry.amountMl)}'),
                      subtitle: Text(
                        '${entry.containerLabel.isEmpty ? 'Water' : entry.containerLabel} · ${_timeLabel(entry.recordedAt)}',
                      ),
                      trailing: IconButton(
                        tooltip: 'Remove water entry',
                        onPressed: () => app.removeWaterEntry(entry.id),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _open(const HydrationPage()),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                    label: const Text('Open hydration tracker'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
                    HydrationWeekSummary(targetMl: hydrationGoalMl),
        ],

        if (_activeSection == 'First Aid') ...[
          const SizedBox(height: 18),
          SurfaceCard(
  child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE5E5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Color(0xFFE53945),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'First Aid',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Explore first-aid information covering injuries, '
                  'medical emergencies, environmental emergencies '
                  'and poisoning.',
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _open(const FirstAidHomePage()),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Explore First Aid'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _open(Widget page) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  String _timeLabel(DateTime value) {
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(value.toLocal()));
  }
}

class _MedicationScheduleCard extends StatelessWidget {
  const _MedicationScheduleCard({
    required this.medication,
    required this.onTake,
    required this.onSkip,
    required this.onUndo,
    required this.onDetails,
  });

  final MedicationEntry medication;
  final VoidCallback onTake;
  final VoidCallback onSkip;
  final VoidCallback onUndo;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final time = medication.reminderEnabled && medication.hasReminder
        ? TimeOfDay(
            hour: medication.reminderHour!,
            minute: medication.reminderMinute!,
          ).format(context)
        : null;
    final isPending = !medication.isCompleted && !medication.isSkipped;
    final subtitle = [
      if (medication.dosage.isNotEmpty)
        '${medication.dosage}${medication.form.isNotEmpty ? ' · ${medication.form}' : ''}',
      if (medication.frequency.isNotEmpty) medication.frequency,
      if (medication.times.isNotEmpty)
        'Schedule: ${medication.times.join(', ')}',
      medication.schedule,
      if (medication.instructions.isNotEmpty)
        'Instructions: ${medication.instructions}',
      if (time != null) 'Reminder at $time',
      if (medication.notes.trim().isNotEmpty) medication.notes,
    ].where((line) => line.trim().isNotEmpty).join('\n');

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: medication.isCompleted
                    ? const Color(0xFFE4F4E9)
                    : medication.isSkipped
                    ? const Color(0xFFF1F3F5)
                    : const Color(0xFFDDF3EE),
                child: Icon(
                  medication.isCompleted
                      ? Icons.check_rounded
                      : medication.isSkipped
                      ? Icons.skip_next_rounded
                      : Icons.medication_outlined,
                  color: const Color(0xFF0F766E),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medication.name,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Medication details',
                onPressed: onDetails,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          if (isPending) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: onSkip, child: const Text('Skip')),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: onTake,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Mark taken'),
                ),
              ],
            ),
          ] else
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onUndo,
                child: Text(
                  medication.isCompleted ? 'Undo taken' : 'Undo skip',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
