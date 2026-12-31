import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../models/health_data.dart';
import '../models/health_goal.dart';
import '../widgets/app_widgets.dart';
import 'health_connect_settings_page.dart';

class HealthPage extends StatefulWidget {
  const HealthPage({super.key});

  @override
  State<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends State<HealthPage> {
  bool _isConnecting = false;
  bool _initialized = false;
  DateTime? _lastSyncTime;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;

    final app = AppScope.of(context);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final availability = await app.checkHealthConnectAvailability();

      if (!mounted) return;

      if (availability == 'available') {
        await app.refreshHealthData();

        if (!mounted) return;

        if (app.healthConnectError == null && app.healthData.hasAnyPermission) {
          setState(() {
            _lastSyncTime = DateTime.now();
          });
        }
      }
    });
  }

  Future<void> _syncHealthData(AppController app) async {
    if (_isConnecting || app.isHealthDataLoading) return;

    setState(() {
      _isConnecting = true;
    });

    try {
      if (!app.isHealthConnectAvailable) {
        final availability = await app.checkHealthConnectAvailability();

        if (!mounted) return;

        if (availability != 'available') {
          _showMessage(
            app.healthConnectError ??
                'Health Connect is unavailable or requires an update.',
          );
          return;
        }
      }

      if (!app.healthData.hasAnyPermission) {
        await app.requestHealthPermissions();
      } else {
        await app.refreshHealthData();
      }

      if (!mounted) return;

      if (app.healthConnectError != null) {
        _showMessage(app.healthConnectError!);
        return;
      }

      if (app.healthData.hasAnyPermission) {
        setState(() {
          _lastSyncTime = DateTime.now();
        });

        _showMessage(
          app.healthData.hasAnyHealthData
              ? 'Health data synchronized successfully.'
              : 'Sync completed. No health records were found.',
        );
      } else {
        _showMessage('No Health Connect permissions granted.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage('Health synchronization failed: $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _connectionStatus(AppController app) {
    if (_isConnecting || app.isHealthDataLoading) {
      return 'Syncing...';
    }

    if (app.healthConnectAvailability == 'update_required') {
      return 'Update required';
    }

    if (app.healthConnectAvailability == 'unavailable') {
      return 'Unavailable';
    }

    if (!app.isHealthConnectAvailable) {
      return 'Not checked';
    }

    final health = app.healthData;
    final permissions = [
      health.stepsPermissionGranted,
      health.heartRatePermissionGranted,
      health.distancePermissionGranted,
      health.caloriesPermissionGranted,
      health.sleepPermissionGranted,
      health.bloodPressurePermissionGranted,
      if (health.mindfulnessSupported) health.mindfulnessPermissionGranted,
    ];
    if (permissions.every((granted) => granted)) return 'Access allowed';
    if (permissions.any((granted) => granted)) return 'Partially allowed';

    return 'Permission needed';
  }

  String _formatSyncTime(DateTime time) {
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(time));
  }

  String _formatMetricValue(double? value) {
    if (value == null || !value.isFinite) return '—';
    if (value.abs() >= 100) return value.round().toString();
    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
  }

  String _formatDuration(int? minutes) {
    if (minutes == null) return '—';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (hours == 0) return '$remainingMinutes min';
    if (remainingMinutes == 0) return '$hours h';
    return '$hours h $remainingMinutes min';
  }

  Future<void> _addHealthGoal(AppController app) async {
    final formKey = GlobalKey<FormState>();
    final targetController = TextEditingController();
    var metric = HealthMetric.steps;
    var direction = metric.suggestedDirection;

    final goal = await showDialog<HealthGoal>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create a daily goal'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<HealthMetric>(
                  initialValue: metric,
                  decoration: const InputDecoration(labelText: 'Metric'),
                  items: HealthMetric.values
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setDialogState(() {
                      metric = value;
                      direction = value.suggestedDirection;
                    });
                  },
                ),
                TextFormField(
                  controller: targetController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Your target (${metric.unit})',
                  ),
                  validator: (value) {
                    final target = double.tryParse(value?.trim() ?? '');
                    if (target == null || !target.isFinite || target <= 0) {
                      return 'Enter a number greater than zero.';
                    }
                    return null;
                  },
                ),
                DropdownButtonFormField<GoalDirection>(
                  initialValue: direction,
                  decoration: const InputDecoration(labelText: 'Goal rule'),
                  items: const [
                    DropdownMenuItem(
                      value: GoalDirection.atLeast,
                      child: Text('Reach at least'),
                    ),
                    DropdownMenuItem(
                      value: GoalDirection.atMost,
                      child: Text('Stay at or below'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => direction = value);
                    }
                  },
                ),
                if (metric == HealthMetric.systolic ||
                    metric == HealthMetric.diastolic) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Choose your own blood pressure target. CaringMate does not provide medical thresholds.',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  context,
                  HealthGoal(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    metric: metric,
                    target: double.parse(targetController.text.trim()),
                    direction: direction,
                  ),
                );
              },
              child: const Text('Save goal'),
            ),
          ],
        ),
      ),
    );
    targetController.dispose();

    if (goal == null || !mounted) return;
    try {
      await app.saveHealthGoal(goal);
    } catch (error) {
      _showMessage('Goal could not be saved: $error');
    }
  }

  Future<void> _addMilestone(AppController app) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    var metric = HealthMetric.steps;
    var direction = metric.suggestedDirection;

    final milestone = await showDialog<HealthMilestone>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add a personal milestone'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Milestone name',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a name.'
                      : null,
                ),
                DropdownButtonFormField<HealthMetric>(
                  initialValue: metric,
                  decoration: const InputDecoration(labelText: 'Metric'),
                  items: HealthMetric.values
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setDialogState(() {
                      metric = value;
                      direction = value.suggestedDirection;
                    });
                  },
                ),
                TextFormField(
                  controller: targetController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Weekly target (${metric.unit})',
                  ),
                  validator: (value) {
                    final target = double.tryParse(value?.trim() ?? '');
                    if (target == null || !target.isFinite || target <= 0) {
                      return 'Enter a number greater than zero.';
                    }
                    return null;
                  },
                ),
                DropdownButtonFormField<GoalDirection>(
                  initialValue: direction,
                  decoration: const InputDecoration(
                    labelText: 'Milestone rule',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: GoalDirection.atLeast,
                      child: Text('Reach at least'),
                    ),
                    DropdownMenuItem(
                      value: GoalDirection.atMost,
                      child: Text('Stay at or below'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => direction = value);
                    }
                  },
                ),
                if (metric == HealthMetric.systolic ||
                    metric == HealthMetric.diastolic) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Choose your own blood pressure target. CaringMate does not provide medical thresholds.',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  context,
                  HealthMilestone(
                    id: '',
                    title: titleController.text.trim(),
                    metric: metric,
                    target: double.parse(targetController.text.trim()),
                    direction: direction,
                  ),
                );
              },
              child: const Text('Save milestone'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    targetController.dispose();

    if (milestone == null || !mounted) return;
    try {
      await app.addHealthMilestone(milestone);
    } catch (error) {
      _showMessage('Milestone could not be saved: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final health = app.healthData;

    final isSyncing = _isConnecting || app.isHealthDataLoading;

    return RefreshIndicator(
      onRefresh: () async {
        await app.refreshHealthData();

        if (!mounted) return;

        if (app.healthConnectError == null && app.healthData.hasAnyPermission) {
          setState(() {
            _lastSyncTime = DateTime.now();
          });
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
        children: [
          PageHeader(
            title: 'Personal Health',
            subtitle: 'Android Health Connect · vitals and movement',
            trailing: OutlinedButton.icon(
              onPressed: () => _showPermissions(context),
              icon: const Icon(Icons.tune_rounded, size: 16),
              label: const Text('Permissions'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
          ),

          const SizedBox(height: 18),

          const SectionHeading(
            title: 'Core measurements',
            subtitle:
                'Readings remain blank until a permitted source provides data',
          ),

          _HealthConnectionCard(
            status: _connectionStatus(app),
            isSyncing: isSyncing,
            lastSync: _lastSyncTime == null
                ? null
                : _formatSyncTime(_lastSyncTime!),
            error: app.healthConnectError,
            onSync: () => _syncHealthData(app),
            onPermissions: () => _showPermissions(context),
          ),

          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.08,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              HealthMetricCard(
                title: 'Steps today',
                value: health.hasStepsData ? health.steps.toString() : '—',
                unit: 'steps',
                icon: Icons.directions_walk_rounded,
                color: const Color(0xFFE49A36),
              ),
              HealthMetricCard(
                title: 'Heart rate',
                value: _formatMetricValue(health.heartRateBpm),
                unit: 'bpm',
                icon: Icons.favorite_rounded,
                color: const Color(0xFFE85D75),
              ),
              HealthMetricCard(
                title: 'Distance today',
                value: _formatMetricValue(
                  health.distanceMeters == null
                      ? null
                      : health.distanceMeters! / 1000,
                ),
                unit: 'km',
                icon: Icons.route_rounded,
                color: const Color(0xFF477ED4),
              ),
              HealthMetricCard(
                title: 'Active calories',
                value: _formatMetricValue(health.activeCaloriesKcal),
                unit: 'kcal',
                icon: Icons.local_fire_department_rounded,
                color: const Color(0xFFE87535),
              ),
              HealthMetricCard(
                title: 'Sleep',
                value: _formatDuration(health.sleepMinutes),
                unit: 'today',
                icon: Icons.bedtime_rounded,
                color: const Color(0xFF7558C8),
              ),
              HealthMetricCard(
                title: 'Mindfulness',
                value: _formatDuration(health.mindfulnessMinutes),
                unit: 'today',
                icon: Icons.self_improvement_rounded,
                color: const Color(0xFF269B83),
              ),
              HealthMetricCard(
                title: 'Blood pressure',
                value:
                    health.systolicMmHg == null || health.diastolicMmHg == null
                    ? '—'
                    : '${_formatMetricValue(health.systolicMmHg)}/'
                          '${_formatMetricValue(health.diastolicMmHg)}',
                unit: 'mmHg',
                icon: Icons.monitor_heart_rounded,
                color: const Color(0xFF477ED4),
              ),
            ],
          ),

          if (health.heartRateRecordedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Heart rate recorded: '
              '${_formatSyncTime(health.heartRateRecordedAt!)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],

          const SizedBox(height: 20),

          if (!health.hasAnyHealthData && !isSyncing) ...[
            const EmptyState(
              icon: Icons.insights_outlined,
              title: 'No synced measurements yet',
              message: 'Connect Android Health Connect and grant only the record types you want CaringMate to read. Unavailable measurements stay blank.',
            ),
            const SizedBox(height: 18),
          ],

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSyncing ? null : () => _syncHealthData(app),
              icon: isSyncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded),
              label: Text(
                isSyncing ? 'Syncing health data...' : 'Sync Health Data',
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),

          if (_lastSyncTime != null) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Last successful sync: ${_formatSyncTime(_lastSyncTime!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],

          if (isSyncing) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],

          if (app.healthConnectError != null) ...[
            const SizedBox(height: 10),
            Text(
              app.healthConnectError!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 18),

          const SectionHeading(
            title: 'Weekly progress',
            subtitle: 'One chart per measurement · last seven days',
          ),

          for (final metric in const [
            HealthMetric.steps,
            HealthMetric.heartRate,
            HealthMetric.distance,
            HealthMetric.activeCalories,
            HealthMetric.sleep,
            HealthMetric.mindfulness,
            HealthMetric.stress,
            HealthMetric.systolic,
          ]) ...[
            _WeeklyMetricChart(
              metric: metric,
              days: health.weeklyHistory,
              stressRatings: app.stressRatingsByDate,
            ),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 18),

          const SectionHeading(
            title: 'Daily stress check-in',
            subtitle: 'Your private self-rating; not read from Health Connect',
          ),

          _StressCheckIn(app: app, onError: (message) => _showMessage(message)),

          const SizedBox(height: 18),

          const SectionHeading(
            title: 'Goals and milestones',
            subtitle: 'Daily goals and personal weekly milestones',
          ),
          _HealthGoalsSection(
            app: app,
            formatMetricValue: _formatMetricValue,
            onAddGoal: () => _addHealthGoal(app),
            onAddMilestone: () => _addMilestone(app),
            onError: (message) => _showMessage(message),
          ),

          const SizedBox(height: 14),

          const Text(
            'Health information in CARELDER is intended to support '
            'personal record keeping. It is not a diagnosis or a '
            'substitute for qualified medical advice.',
            style: TextStyle(color: Colors.black54, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }

  Future<void> _showPermissions(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const HealthConnectSettingsPage(),
      ),
    );
  }
}

class _WeeklyMetricChart extends StatelessWidget {
  const _WeeklyMetricChart({
    required this.metric,
    required this.days,
    required this.stressRatings,
  });

  final HealthMetric metric;
  final List<DailyHealthData> days;
  final Map<String, int> stressRatings;

  static const _colors = <Color>[Color(0xFF477ED4), Color(0xFFE85D75)];

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  DailyHealthData? _dataForDate(DateTime date) {
    for (final day in days) {
      if (day.date.year == date.year &&
          day.date.month == date.month &&
          day.date.day == date.day) {
        return day;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final dates = List.generate(
      7,
      (index) => DateTime(today.year, today.month, today.day - 6 + index),
    );
    List<double?> valuesFor(HealthMetric selectedMetric) => [
      for (final date in dates)
        selectedMetric.dailyValue(
          _dataForDate(date) ?? DailyHealthData(date: date),
          stressRating: stressRatings[_dateKey(date)],
        ),
    ];

    final isBloodPressure = metric == HealthMetric.systolic;
    final series = <_ChartSeries>[
      _ChartSeries(
        label: isBloodPressure ? 'Systolic' : metric.label,
        values: valuesFor(metric),
        color: _colors[0],
      ),
      if (isBloodPressure)
        _ChartSeries(
          label: 'Diastolic',
          values: valuesFor(HealthMetric.diastolic),
          color: _colors[1],
        ),
    ];
    final hasValues = series.any((item) => item.values.any((v) => v != null));
    final unit = metric.unit;
    final title = isBloodPressure ? 'Blood pressure' : metric.label;
    final source = metric == HealthMetric.stress
        ? 'Self-rated in CaringMate · scale of 1–5'
        : 'Daily Health Connect readings · $unit';

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(source, style: Theme.of(context).textTheme.bodySmall),
          if (isBloodPressure) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              children: [
                for (var index = 0; index < series.length; index++)
                  _ChartLegend(
                    label: series[index].label,
                    color: series[index].color,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            height: 170,
            width: double.infinity,
            child: CustomPaint(
              painter: _WeeklyChartPainter(
                series: series,
                dates: dates,
                textColor: Theme.of(context).colorScheme.onSurfaceVariant,
                gridColor: Theme.of(context).dividerColor
                    .withValues(alpha: 0.5),
              ),
              child: hasValues
                  ? null
                  : Center(
                      child: Text(
                        'No readings for this week',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartSeries {
  const _ChartSeries({
    required this.label,
    required this.values,
    required this.color,
  });

  final String label;
  final List<double?> values;
  final Color color;
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _WeeklyChartPainter extends CustomPainter {
  const _WeeklyChartPainter({
    required this.series,
    required this.dates,
    required this.textColor,
    required this.gridColor,
  });

  final List<_ChartSeries> series;
  final List<DateTime> dates;
  final Color textColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0;
    const right = 8.0;
    const top = 14.0;
    const bottom = 25.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    final values = [
      for (final item in series)
        for (final value in item.values)
          if (value != null && value.isFinite) value,
    ];
    final minValue = values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.isEmpty
        ? 1.0
        : values.reduce((a, b) => a > b ? a : b);
    final spread = maxValue - minValue;
    final scaledPadding = maxValue.abs() * 0.08;
    final padding = spread == 0
        ? (scaledPadding < 1 ? 1.0 : scaledPadding)
        : spread * 0.12;
    final low = minValue - padding;
    final high = maxValue + padding;
    final range = high - low;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final labelStyle = TextStyle(color: textColor, fontSize: 9);
    for (var index = 0; index <= 3; index++) {
      final y = plot.top + plot.height * index / 3;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
    }

    final dateStyle = TextStyle(color: textColor, fontSize: 9);
    for (var index = 0; index < dates.length; index++) {
      final x = dates.length == 1
          ? plot.center.dx
          : plot.left + plot.width * index / (dates.length - 1);
      final label = const [
        'M',
        'T',
        'W',
        'T',
        'F',
        'S',
        'S',
      ][dates[index].weekday - 1];
      final text = TextPainter(
        text: TextSpan(text: label, style: dateStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(x - text.width / 2, plot.bottom + 5));
    }

    for (final item in series) {
      final linePaint = Paint()
        ..color = item.color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final dotPaint = Paint()..color = item.color;
      final path = Path();
      var hasPreviousPoint = false;
      for (var index = 0; index < item.values.length; index++) {
        final value = item.values[index];
        if (value == null || !value.isFinite) {
          hasPreviousPoint = false;
          continue;
        }
        final x = dates.length == 1
            ? plot.center.dx
            : plot.left + plot.width * index / (dates.length - 1);
        final y = plot.bottom - (value - low) / range * plot.height;
        final point = Offset(x, y);
        if (hasPreviousPoint) {
          path.lineTo(point.dx, point.dy);
        } else {
          path.moveTo(point.dx, point.dy);
        }
        canvas.drawCircle(point, 3.2, dotPaint);
        hasPreviousPoint = true;
      }
      canvas.drawPath(path, linePaint);
    }

    if (values.isNotEmpty) {
      final highLabel = TextPainter(
        text: TextSpan(text: _formatAxis(high), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: left - 3);
      highLabel.paint(canvas, Offset(0, plot.top - 5));
      final lowLabel = TextPainter(
        text: TextSpan(text: _formatAxis(low), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: left - 3);
      lowLabel.paint(canvas, Offset(0, plot.bottom - lowLabel.height + 5));
    }
  }

  String _formatAxis(double value) =>
      value.abs() >= 100 ? value.round().toString() : value.toStringAsFixed(1);

  @override
  bool shouldRepaint(covariant _WeeklyChartPainter oldDelegate) => true;
}

class _StressCheckIn extends StatelessWidget {
  const _StressCheckIn({required this.app, required this.onError});

  final AppController app;
  final ValueChanged<String> onError;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final currentRating = app.stressRatingForDate(today);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How stressed do you feel today?',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '1 = low · 5 = high. This is your own check-in, not a medical measurement.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (var rating = 1; rating <= 5; rating++)
                ChoiceChip(
                  label: Text('$rating'),
                  selected: currentRating == rating,
                  onSelected: (_) async {
                    try {
                      await app.setStressRating(today, rating);
                    } catch (error) {
                      onError('Stress rating could not be saved: $error');
                    }
                  },
                ),
            ],
          ),
          if (currentRating != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  try {
                    await app.removeStressRating(today);
                  } catch (error) {
                    onError('Stress rating could not be removed: $error');
                  }
                },
                child: const Text('Clear today’s rating'),
              ),
            ),
        ],
      ),
    );
  }
}

class _HealthGoalsSection extends StatelessWidget {
  const _HealthGoalsSection({
    required this.app,
    required this.formatMetricValue,
    required this.onAddGoal,
    required this.onAddMilestone,
    required this.onError,
  });

  final AppController app;
  final String Function(double?) formatMetricValue;
  final VoidCallback onAddGoal;
  final VoidCallback onAddMilestone;
  final ValueChanged<String> onError;

  DailyHealthData? _todayData() {
    final today = DateTime.now();
    for (final day in app.healthData.weeklyHistory) {
      if (day.date.year == today.year &&
          day.date.month == today.month &&
          day.date.day == today.day) {
        return day;
      }
    }
    return null;
  }

  String _targetDescription(
    double target,
    GoalDirection direction,
    String unit,
  ) {
    final phrase = direction == GoalDirection.atLeast ? 'at least' : 'at most';
    return '$phrase ${formatMetricValue(target)} $unit';
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayData = _todayData();
    return Column(
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daily goals',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: onAddGoal,
                    tooltip: 'Add a goal',
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
              if (app.healthGoals.isEmpty)
                const Text('Set personal daily targets for any metric.')
              else
                for (final goal in app.healthGoals)
                  Builder(
                    builder: (context) {
                      final value = todayData == null
                          ? null
                          : goal.metric.dailyValue(
                              todayData,
                              stressRating: app.stressRatingForDate(today),
                            );
                      final reached = goal.isMet(value);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(goal.metric.label),
                        subtitle: Text(
                          'Today: ${formatMetricValue(value)} ${goal.metric.unit} · '
                          'Target: ${_targetDescription(goal.target, goal.direction, goal.metric.unit)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (value != null)
                              Icon(
                                reached
                                    ? Icons.check_circle_rounded
                                    : Icons.hourglass_bottom_rounded,
                                color: reached
                                    ? const Color(0xFF21845B)
                                    : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                              ),
                            IconButton(
                              tooltip: 'Remove goal',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async {
                                try {
                                  await app.removeHealthGoal(goal.id);
                                } catch (error) {
                                  onError('Goal could not be removed: $error');
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Milestones and achievements',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: onAddMilestone,
                    tooltip: 'Add a milestone',
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
              if (app.healthMilestones.isEmpty)
                const Text(
                  'Create a weekly milestone. Daily goal achievements will appear here automatically.',
                )
              else
                for (final milestone in app.healthMilestones)
                  Builder(
                    builder: (context) {
                      final weeklyValue = milestone.metric.weeklyValue(
                        app.healthData.weeklyHistory,
                        stressRatings: app.stressRatingsByDate,
                      );
                      final achieved =
                          milestone.achievedAt != null ||
                          milestone.isMet(weeklyValue);
                      final target = _targetDescription(
                        milestone.target,
                        milestone.direction,
                        milestone.metric.unit,
                      );
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          achieved
                              ? Icons.emoji_events_rounded
                              : Icons.flag_outlined,
                          color: achieved
                              ? const Color(0xFFE49A36)
                              : Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(milestone.title),
                        subtitle: Text(
                          '$target · ${achieved ? 'Achieved' : 'In progress'}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove milestone',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () async {
                            try {
                              await app.removeHealthMilestone(milestone.id);
                            } catch (error) {
                              onError('Milestone could not be removed: $error');
                            }
                          },
                        ),
                      );
                    },
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HealthConnectionCard extends StatelessWidget {
  const _HealthConnectionCard({
    required this.status,
    required this.isSyncing,
    required this.lastSync,
    required this.error,
    required this.onSync,
    required this.onPermissions,
  });

  final String status;
  final bool isSyncing;
  final String? lastSync;
  final String? error;
  final VoidCallback onSync;
  final VoidCallback onPermissions;

  @override
  Widget build(BuildContext context) {
    final connected =
        status == 'Access allowed' || status == 'Partially allowed';
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFDDF3EE),
                child: Icon(
                  Icons.health_and_safety_rounded,
                  color: Color(0xFF0F766E),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Health Connect',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              StatusPill(label: status, positive: connected),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isSyncing
                ? 'Reading permitted Android Health Connect records…'
                : lastSync == null
                ? 'No successful sync recorded in this session.'
                : 'Last successful sync: $lastSync',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPermissions,
                  icon: const Icon(Icons.tune_rounded, size: 17),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Permissions', maxLines: 1),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: isSyncing ? null : onSync,
                  icon: const Icon(Icons.sync_rounded, size: 17),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Sync now', maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
