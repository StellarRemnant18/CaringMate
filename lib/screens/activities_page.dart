import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/activity_session.dart';
import '../services/activity_history_service.dart';
import '../widgets/app_widgets.dart';
import '../widgets/caring_mate_brand.dart';

class ActivitiesPage extends StatefulWidget {
  const ActivitiesPage({
    super.key,
    this.initialCategory,
    this.showHistory = false,
  });

  final ActivityCategory? initialCategory;
  final bool showHistory;

  @override
  State<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends State<ActivitiesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 4,
    vsync: this,
    initialIndex: widget.showHistory
        ? 3
        : switch (widget.initialCategory) {
            ActivityCategory.exercises => 0,
            ActivityCategory.yoga => 1,
            ActivityCategory.sports => 2,
            null => 0,
          },
  );
  final _historyService = ActivityHistoryService();
  final _activitySearchController = TextEditingController();
  List<ActivitySessionRecord> _history = const [];
  bool _loadingHistory = true;
  ActivityCategory? _historyFilter;
  String _activityQuery = '';

  @override
  void initState() {
    super.initState();
    ActivityHistoryService.revision.addListener(_refreshHistory);
    _loadHistory();
  }

  void _refreshHistory() {
    _loadHistory();
  }

  @override
  void dispose() {
    ActivityHistoryService.revision.removeListener(_refreshHistory);
    _activitySearchController.dispose();
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final records = await _historyService.load();
    if (!mounted) return;
    setState(() {
      _history = records;
      _loadingHistory = false;
    });
  }

  Future<void> _openActivity(ActivityDefinition activity) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ActivitySessionPage(activity: activity),
      ),
    );
    if (saved == true) _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activities'),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Exercise'),
            Tab(text: 'Yoga'),
            Tab(text: 'Sports'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _catalogue(ActivityCategory.exercises),
          _catalogue(ActivityCategory.yoga),
          _catalogue(ActivityCategory.sports),
          _historyView(),
        ],
      ),
    );
  }

  Widget _catalogue(ActivityCategory category) {
    final categoryActivities = caringMateActivities
        .where((activity) => activity.category == category)
        .toList();
    final query = _activityQuery.trim().toLowerCase();
    final activities = categoryActivities.where((activity) {
      if (query.isEmpty) return true;
      return activity.name.toLowerCase().contains(query) ||
          activity.description.toLowerCase().contains(query);
    }).toList();
    final title = switch (category) {
      ActivityCategory.exercises => 'Movement & exercise',
      ActivityCategory.yoga => 'Yoga & mindfulness',
      ActivityCategory.sports => 'Sports',
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
      children: [
        SectionHeading(
          title: title,
          subtitle: query.isEmpty
              ? '${categoryActivities.length} guided activity options'
              : '${activities.length} matching ${activities.length == 1 ? 'activity' : 'activities'}',
        ),
        TextField(
          controller: _activitySearchController,
          onChanged: (value) => setState(() => _activityQuery = value),
          decoration: InputDecoration(
            hintText: 'Search $title',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _activitySearchController.clear();
                      setState(() => _activityQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (activities.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No matching activities',
            message:
                'Try a different word or clear the search to view all $title options.',
          ),
        for (final activity in activities) ...[
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              onTap: () => _openActivity(activity),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 7,
              ),
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFDDF3EE),
                child: Icon(_activityIcon(activity.icon), color: brandBlue),
              ),
              title: Text(
                activity.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${activity.description}\nSuggested ${activity.recommendedMinutes} min · timer only',
                  maxLines: 3,
                  style: const TextStyle(height: 1.35),
                ),
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _historyView() {
    if (_loadingHistory) {
      return const Center(child: CircularProgressIndicator());
    }
    final filteredHistory = _historyFilter == null
        ? _history
        : _history
              .where((record) => record.category == _historyFilter)
              .toList();
    if (_history.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(18),
        children: [
          EmptyState(
            icon: Icons.history_rounded,
            title: 'No sessions recorded',
            message: 'Completed timed sessions will appear here. The app does not estimate steps, distance, or calories.',
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        SectionHeading(
          title: 'Activity history',
          subtitle:
              '${filteredHistory.length} saved session${filteredHistory.length == 1 ? '' : 's'}',
        ),
        Wrap(
          spacing: 7,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: _historyFilter == null,
              onSelected: (_) => setState(() => _historyFilter = null),
            ),
            for (final category in ActivityCategory.values)
              ChoiceChip(
                label: Text(switch (category) {
                  ActivityCategory.exercises => 'Exercise',
                  ActivityCategory.yoga => 'Yoga',
                  ActivityCategory.sports => 'Sports',
                }),
                selected: _historyFilter == category,
                onSelected: (_) => setState(() => _historyFilter = category),
              ),
          ],
        ),
        if (filteredHistory.isEmpty)
          const EmptyState(
            icon: Icons.filter_list_off_rounded,
            title: 'No sessions in this category',
            message: 'Choose another category or complete a timed session.',
          ),
        for (final record in filteredHistory)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SurfaceCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE7F4E9),
                  child: Icon(Icons.check_rounded, color: Color(0xFF28875C)),
                ),
                title: Text(
                  record.activityName,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  [
                    _formatDuration(record.durationSeconds),
                    if (record.perceivedEffort != null) record.perceivedEffort!,
                    _formatDate(record.completedAt),
                    if (record.notes.isNotEmpty) record.notes,
                  ].join(' · '),
                ),
                trailing: const Icon(Icons.timer_outlined),
              ),
            ),
          ),
      ],
    );
  }
}

class ActivitySessionPage extends StatefulWidget {
  const ActivitySessionPage({super.key, required this.activity});
  final ActivityDefinition activity;

  @override
  State<ActivitySessionPage> createState() => _ActivitySessionPageState();
}

class _ActivitySessionPageState extends State<ActivitySessionPage> {
  final Stopwatch _stopwatch = Stopwatch();
  final ActivityHistoryService _historyService = ActivityHistoryService();
  Timer? _ticker;
  bool _running = false;
  bool _saving = false;

  @override
  void dispose() {
    _ticker?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _startOrResume() {
    _stopwatch.start();
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    setState(() => _running = true);
  }

  void _pause() {
    _stopwatch.stop();
    _ticker?.cancel();
    _ticker = null;
    setState(() => _running = false);
  }

  Future<void> _finish() async {
    if (_saving) return;
    _stopwatch.stop();
    _ticker?.cancel();
    _ticker = null;
    final seconds = _stopwatch.elapsed.inSeconds;
    if (seconds == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Start the timer before finishing a session.'),
        ),
      );
      return;
    }
    setState(() => _running = false);

    final feedback = await showDialog<_SessionFeedback>(
      context: context,
      builder: (_) => const _SessionFeedbackDialog(),
    );
    if (feedback == null || !mounted) return;

    setState(() => _saving = true);
    try {
      await _historyService.save(
        ActivitySessionRecord(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          activityId: widget.activity.id,
          activityName: widget.activity.name,
          category: widget.activity.category,
          durationSeconds: seconds,
          completedAt: DateTime.now(),
          perceivedEffort: feedback.effort,
          notes: feedback.notes,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Session could not be saved: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = _stopwatch.elapsed;
    final durationLabel = _formatDuration(elapsed.inSeconds);
    final target = Duration(minutes: widget.activity.recommendedMinutes);
    final progress = math.min(
      1.0,
      elapsed.inMilliseconds / target.inMilliseconds,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Activity session')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 18),
          ActivitySessionIllustration(
            category: widget.activity.category,
            isRunning: _running,
          ),
          const SizedBox(height: 18),
          const SizedBox(height: 18),
          Text(
            widget.activity.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            widget.activity.description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 30),
          SurfaceCard(
            child: Column(
              children: [
                Text(
                  durationLabel,
                  style: const TextStyle(
                    fontFeatures: [],
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _running
                      ? 'Session in progress'
                      : elapsed.inSeconds == 0
                      ? 'Ready when you are'
                      : 'Session paused',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 8),
                Text(
                  'Suggested duration: ${widget.activity.recommendedMinutes} minutes',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (!_running)
            FilledButton.icon(
              onPressed: _saving ? null : _startOrResume,
              icon: Icon(
                elapsed.inSeconds == 0
                    ? Icons.play_arrow_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(
                elapsed.inSeconds == 0 ? 'Start session' : 'Resume session',
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: _pause,
              icon: const Icon(Icons.pause_rounded),
              label: const Text('Pause'),
            ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: _saving ? null : _finish,
            icon: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.stop_rounded),
            label: Text(_saving ? 'Saving…' : 'Finish and save'),
          ),
          const SizedBox(height: 22),
          const Text(
            'This session records elapsed time only. Steps, distance, GPS, and calories are not measured here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _SessionFeedback {
  const _SessionFeedback({required this.effort, required this.notes});

  final String effort;
  final String notes;
}

class _SessionFeedbackDialog extends StatefulWidget {
  const _SessionFeedbackDialog();

  @override
  State<_SessionFeedbackDialog> createState() => _SessionFeedbackDialogState();
}

class _SessionFeedbackDialogState extends State<_SessionFeedbackDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String? _effort;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const choices = <String>['Light', 'Moderate', 'Focused'];
    return AlertDialog(
      title: const Text('Finish session'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add optional feedback to your local activity history.',
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _effort,
                decoration: const InputDecoration(
                  labelText: 'How did the session feel?',
                ),
                items: choices
                    .map(
                      (choice) =>
                          DropdownMenuItem(value: choice, child: Text(choice)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _effort = value),
                validator: (value) =>
                    value == null ? 'Choose an effort level' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                maxLength: 300,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Keep session paused'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _SessionFeedback(
                effort: _effort!,
                notes: _notesController.text.trim(),
              ),
            );
          },
          child: const Text('Save session'),
        ),
      ],
    );
  }
}

IconData _activityIcon(String icon) => switch (icon) {
  'directions_walk' => Icons.directions_walk_rounded,
  'directions_run' || 'sprint' => Icons.directions_run_rounded,
  'monitor_heart' => Icons.monitor_heart_outlined,
  'accessibility_new' || 'accessibility' => Icons.accessibility_new_rounded,
  'fitness_center' => Icons.fitness_center_rounded,
  'pedal_bike' || 'directions_bike' => Icons.directions_bike_rounded,
  'repeat' => Icons.repeat_rounded,
  'self_improvement' || 'spa' => Icons.self_improvement_rounded,
  'wb_sunny' => Icons.wb_sunny_rounded,
  'air' => Icons.air_rounded,
  'favorite_border' => Icons.favorite_border_rounded,
  'sports_volleyball' => Icons.sports_volleyball_rounded,
  'pool' => Icons.pool_rounded,
  'sports_soccer' => Icons.sports_soccer_rounded,
  'sports_basketball' => Icons.sports_basketball_rounded,
  'sports_cricket' => Icons.sports_cricket_rounded,
  'sports_tennis' => Icons.sports_tennis_rounded,
  _ => Icons.sports_gymnastics_rounded,
};

String _formatDuration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final remainingSeconds = seconds % 60;
  final two = (int value) => value.toString().padLeft(2, '0');
  return hours > 0
      ? '${two(hours)}:${two(minutes)}:${two(remainingSeconds)}'
      : '${two(minutes)}:${two(remainingSeconds)}';
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final time =
      '${hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')} ${local.hour < 12 ? 'AM' : 'PM'}';
  return '${local.day}/${local.month}/${local.year} · $time';
}
