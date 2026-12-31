import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../models/app_models.dart';
import '../services/local_notification_service.dart';
import '../services/reminder_scheduler.dart';
import '../widgets/app_widgets.dart';
import 'medication_history_page.dart';
import 'medication_detail_page.dart';

class MedicationPage extends StatelessWidget {
  const MedicationPage({super.key});

  Future<void> _showMedicationForm(
    BuildContext context, {
    MedicationEntry? initialEntry,
  }) => openMedicationForm(context, initialEntry: initialEntry);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final entries = app.medications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medication manager'),
        actions: [
          IconButton(
            tooltip: 'Medication history',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const MedicationHistoryPage()),
            ),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMedicationForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add reminder'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Your reminder list',
            style: TextStyle(
              fontSize: 20,
              color: Color(0xFF102A43),
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Medication entries are saved on this device. Optional daily '
            'notifications can be scheduled for a selected time.',
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty)
            const EmptyState(
              icon: Icons.medication_outlined,
              title: 'No reminders yet',
              message: 'Add a reminder to see it in this list.',
            )
          else
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  child: Column(
                    children: [
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: entry.isCompleted,
                        onChanged: (value) =>
                            app.toggleMedication(entry.id, value ?? false),
                        title: Text(
                          entry.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        secondary: IconButton(
                          tooltip: 'Medication details',
                          onPressed: () => _openDetails(context, entry),
                          icon: const Icon(Icons.info_outline_rounded),
                        ),
                        subtitle: Text(
                          [
                            entry.schedule,
                            if (entry.isSkipped) 'Skipped today',
                            if (entry.dosage.isNotEmpty)
                              'Dosage: ${entry.dosage}${entry.form.isNotEmpty ? ' · ${entry.form}' : ''}',
                            if (entry.frequency.isNotEmpty)
                              'Frequency: ${entry.frequency}',
                            if (entry.times.isNotEmpty)
                              'Schedule: ${entry.times.join(', ')}',
                            if (entry.instructions.isNotEmpty)
                              'Instructions: ${entry.instructions}',
                            if (entry.reminderEnabled &&
                                entry.reminderHour != null &&
                                entry.reminderMinute != null)
                              'Daily notification: ${TimeOfDay(hour: entry.reminderHour!, minute: entry.reminderMinute!).format(context)}',
                            if (entry.notes.isNotEmpty) entry.notes,
                          ].join('\n'),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (!entry.isCompleted && !entry.isSkipped)
                            TextButton(
                              onPressed: () => app.skipMedication(entry.id),
                              child: const Text('Skip today'),
                            ),
                          if (entry.isSkipped)
                            TextButton(
                              onPressed: () => app.toggleMedication(entry.id, false),
                              child: const Text('Undo skip'),
                            ),
                          TextButton.icon(
                            onPressed: () => _showMedicationForm(
                              context,
                              initialEntry: entry,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Edit'),
                          ),
                          TextButton.icon(
                            onPressed: () => _confirmDelete(context, entry),
                            icon: const Icon(Icons.delete_outline, size: 17),
                            label: const Text('Remove'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 14),
          const Text(
            'Use reminders only to organise instructions already provided by '
            'a qualified healthcare professional. CARELDER does not '
            'recommend medicines or doses.',
            style: TextStyle(color: Colors.black54, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MedicationEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove reminder?'),
        content: Text('Remove "${entry.name}" from your reminder list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ReminderScheduler.instance.cancelMedication(entry.id);
      AppScope.of(context).removeMedication(entry.id);
    }
  }

  Future<void> _openDetails(BuildContext context, MedicationEntry entry) async {
    final shouldEdit = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => MedicationDetailPage(entry: entry),
      ),
    );
    if (shouldEdit == true && context.mounted) {
      await _showMedicationForm(context, initialEntry: entry);
    }
  }
}

Future<void> openMedicationForm(
  BuildContext context, {
  MedicationEntry? initialEntry,
}) async {
  final entry = await Navigator.push<MedicationEntry>(
    context,
    MaterialPageRoute<MedicationEntry>(
      builder: (_) => MedicationFormPage(initialEntry: initialEntry),
    ),
  );

  if (entry == null || !context.mounted) return;

  final app = AppScope.of(context);
  if (initialEntry == null) {
    app.addMedication(entry);
  } else {
    app.updateMedication(entry);
  }

  var reminderScheduled = false;

  if (entry.reminderEnabled) {
    final permissionGranted =
        await LocalNotificationService.instance.requestPermission();

    if (permissionGranted) {
      await ReminderScheduler.instance.scheduleMedication(
        entry,
        playSound: app.reminderChimeEnabled,
      );
      reminderScheduled = true;
    }
  } else {
    await ReminderScheduler.instance.cancelMedication(entry.id);
  }

  if (!context.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        reminderScheduled
            ? 'Medication reminder saved and scheduled.'
            : entry.reminderEnabled
                ? 'Medication saved. Notification permission was not granted, so its alert may not appear.'
                : 'Medication reminder saved.',
      ),
    ),
  );
}

class MedicationFormPage extends StatefulWidget {
  const MedicationFormPage({super.key, this.initialEntry});

  final MedicationEntry? initialEntry;

  @override
  State<MedicationFormPage> createState() => _MedicationFormPageState();
}

class _MedicationFormPageState extends State<MedicationFormPage> {
  final _formKey = GlobalKey<FormState>();
  static const _forms = <String>[
    'Tablet',
    'Capsule',
    'Liquid',
    'Drops',
    'Inhaler',
    'Other',
  ];
  static const _frequencies = <String>[
    'Once daily',
    'Twice daily',
    'Three times daily',
    'Weekly',
    'As needed',
    'Other schedule',
  ];
  late final _nameController = TextEditingController(
    text: widget.initialEntry?.name ?? '',
  );
  late final _dosageController = TextEditingController(
    text: widget.initialEntry?.dosage ?? '',
  );
  late final _timesController = TextEditingController(
    text: widget.initialEntry?.times.join(', ') ?? '',
  );
  late final _scheduleController = TextEditingController(
    text: widget.initialEntry?.schedule ?? '',
  );
  late final _instructionsController = TextEditingController(
    text: widget.initialEntry?.instructions ?? '',
  );
  late final _purposeController = TextEditingController(
    text: widget.initialEntry?.purpose ?? '',
  );
  late final _remainingController = TextEditingController(
    text: widget.initialEntry?.remainingCount?.toString() ?? '',
  );
  late final _notesController = TextEditingController(
    text: widget.initialEntry?.notes ?? '',
  );

  late String? _form = widget.initialEntry?.form.isNotEmpty == true
      ? widget.initialEntry!.form
      : null;
  late String? _frequency = widget.initialEntry?.frequency.isNotEmpty == true
      ? widget.initialEntry!.frequency
      : null;
  bool _reminderEnabled = false;
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    final entry = widget.initialEntry;
    _reminderEnabled = entry?.reminderEnabled ?? false;
    if (entry?.reminderHour != null && entry?.reminderMinute != null) {
      _reminderTime = TimeOfDay(
        hour: entry!.reminderHour!,
        minute: entry.reminderMinute!,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _timesController.dispose();
    _scheduleController.dispose();
    _instructionsController.dispose();
    _purposeController.dispose();
    _remainingController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseReminderTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? TimeOfDay.now(),
      helpText: 'Select daily reminder time',
    );

    if (selected != null && mounted) {
      setState(() {
        _reminderTime = selected;
        _reminderEnabled = true;
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (_reminderEnabled && _reminderTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a time for the daily notification.'),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      MedicationEntry(
        id: widget.initialEntry?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        schedule: _scheduleController.text.trim(),
        dosage: _dosageController.text.trim(),
        form: _form ?? '',
        frequency: _frequency ?? '',
        times: _timesController.text
            .split(',')
            .map((time) => time.trim())
            .where((time) => time.isNotEmpty)
            .toList(),
        instructions: _instructionsController.text.trim(),
        purpose: _purposeController.text.trim(),
        remainingCount: int.tryParse(_remainingController.text.trim()),
        notes: _notesController.text.trim(),
        isCompleted: widget.initialEntry?.isCompleted ?? false,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        reminderEnabled: _reminderEnabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialEntry == null ? 'Add medication' : 'Edit medication'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter details from instructions you already have. CaringMate does not recommend medicines or doses.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Reminder name'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a name';
                  }
                  if (value.trim().length > 60) {
                    return 'Use 60 characters or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dosageController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Dosage (as prescribed)',
                        hintText: 'For example, 1 tablet',
                      ),
                      validator: (value) => value != null && value.length > 50
                          ? 'Use 50 characters or less'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _remainingController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Supply left',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return null;
                        final count = int.tryParse(value.trim());
                        if (count == null || count < 0 || count > 100000) {
                          return 'Enter a valid count';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _form,
                decoration: const InputDecoration(
                  labelText: 'Medication form',
                  hintText: 'Select if known',
                ),
                items: _forms
                    .map((form) => DropdownMenuItem(value: form, child: Text(form)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _form = value);
                },
                validator: (value) => value == null ? 'Select a form' : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _frequency,
                decoration: const InputDecoration(
                  labelText: 'Frequency',
                  hintText: 'Choose as prescribed',
                ),
                items: _frequencies
                    .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _frequency = value);
                },
                validator: (value) => value == null ? 'Select a frequency' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _timesController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Schedule times (optional)',
                  hintText: 'For reference, e.g. morning, evening',
                ),
                validator: (value) => value != null && value.length > 120
                    ? 'Use 120 characters or less'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _scheduleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Schedule notes (optional)',
                  hintText: 'Enter the schedule from your care instructions',
                ),
                validator: (value) => value != null && value.trim().length > 120
                    ? 'Use 120 characters or less'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _instructionsController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Intake instructions (optional)',
                  hintText: 'Enter instructions you already have',
                ),
                validator: (value) => value != null && value.length > 200
                    ? 'Use 200 characters or less'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _purposeController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Purpose (optional)',
                ),
                validator: (value) => value != null && value.length > 100
                    ? 'Use 100 characters or less'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
                validator: (value) {
                  if (value != null && value.length > 200) {
                    return 'Use 200 characters or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Daily notification'),
                subtitle: const Text(
                  'Receive an optional phone notification at a selected time.',
                ),
                value: _reminderEnabled,
                onChanged: (enabled) {
                  setState(() {
                    _reminderEnabled = enabled;
                  });

                  if (enabled && _reminderTime == null) {
                    _chooseReminderTime();
                  }
                },
              ),
              if (_reminderEnabled)
                OutlinedButton.icon(
                  onPressed: _chooseReminderTime,
                  icon: const Icon(Icons.access_time),
                  label: Text(
                    _reminderTime == null
                        ? 'Choose notification time'
                        : 'Daily at ${_reminderTime!.format(context)}',
                  ),
                ),
              const SizedBox(height: 10),
              const Text(
                'Notifications repeat daily. They are reminders only and '
                'do not determine medication type, dosage, or medical timing. Only the selected notification time is scheduled.',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: Row(
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  child: Text(
                    widget.initialEntry == null
                        ? 'Save medication & reminder'
                        : 'Update medication',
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
