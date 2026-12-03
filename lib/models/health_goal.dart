import 'package:flutter/foundation.dart';

import 'health_data.dart';

enum HealthMetric {
  steps,
  heartRate,
  distance,
  activeCalories,
  sleep,
  mindfulness,
  stress,
  systolic,
  diastolic,
}

extension HealthMetricDetails on HealthMetric {
  String get label => switch (this) {
    HealthMetric.steps => 'Steps',
    HealthMetric.heartRate => 'Heart rate',
    HealthMetric.distance => 'Distance',
    HealthMetric.activeCalories => 'Active calories',
    HealthMetric.sleep => 'Sleep',
    HealthMetric.mindfulness => 'Mindfulness',
    HealthMetric.stress => 'Stress self-rating',
    HealthMetric.systolic => 'Systolic pressure',
    HealthMetric.diastolic => 'Diastolic pressure',
  };

  String get unit => switch (this) {
    HealthMetric.steps => 'steps',
    HealthMetric.heartRate => 'bpm',
    HealthMetric.distance => 'km',
    HealthMetric.activeCalories => 'kcal',
    HealthMetric.sleep || HealthMetric.mindfulness => 'hours',
    HealthMetric.stress => 'of 5',
    HealthMetric.systolic || HealthMetric.diastolic => 'mmHg',
  };

  GoalDirection get suggestedDirection => switch (this) {
    HealthMetric.heartRate ||
    HealthMetric.stress ||
    HealthMetric.systolic ||
    HealthMetric.diastolic => GoalDirection.atMost,
    _ => GoalDirection.atLeast,
  };

  double? dailyValue(DailyHealthData data, {int? stressRating}) =>
      switch (this) {
        HealthMetric.steps => data.steps?.toDouble(),
        HealthMetric.heartRate => data.heartRateBpm,
        HealthMetric.distance => data.distanceMeters == null
            ? null
            : data.distanceMeters! / 1000,
        HealthMetric.activeCalories => data.activeCaloriesKcal,
        HealthMetric.sleep => data.sleepMinutes == null
            ? null
            : data.sleepMinutes! / 60,
        HealthMetric.mindfulness => data.mindfulnessMinutes == null
            ? null
            : data.mindfulnessMinutes! / 60,
        HealthMetric.stress => stressRating?.toDouble(),
        HealthMetric.systolic => data.systolicMmHg,
        HealthMetric.diastolic => data.diastolicMmHg,
      };

  double? weeklyValue(
    List<DailyHealthData> days, {
    Map<String, int> stressRatings = const <String, int>{},
  }) {
    final values = <double>[];
    for (final day in days) {
      final dateKey =
          '${day.date.year.toString().padLeft(4, '0')}-'
          '${day.date.month.toString().padLeft(2, '0')}-'
          '${day.date.day.toString().padLeft(2, '0')}';
      final value = dailyValue(day, stressRating: stressRatings[dateKey]);
      if (value != null) values.add(value);
    }
    if (values.isEmpty) return null;

    return switch (this) {
      HealthMetric.heartRate ||
      HealthMetric.stress ||
      HealthMetric.systolic ||
      HealthMetric.diastolic => values.reduce((a, b) => a + b) / values.length,
      _ => values.reduce((a, b) => a + b),
    };
  }
}

enum GoalDirection { atLeast, atMost }

@immutable
class HealthGoal {
  const HealthGoal({
    required this.id,
    required this.metric,
    required this.target,
    required this.direction,
  });

  final String id;
  final HealthMetric metric;
  final double target;
  final GoalDirection direction;

  bool isMet(double? value) {
    if (value == null) return false;
    return direction == GoalDirection.atLeast
        ? value >= target
        : value <= target;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'metric': metric.name,
    'target': target,
    'direction': direction.name,
  };

  factory HealthGoal.fromJson(Map<String, dynamic> json) => HealthGoal(
    id: json['id'] as String,
    metric: HealthMetric.values.byName(json['metric'] as String),
    target: (json['target'] as num).toDouble(),
    direction: GoalDirection.values.byName(json['direction'] as String),
  );
}

@immutable
class HealthMilestone {
  const HealthMilestone({
    required this.id,
    required this.title,
    required this.metric,
    required this.target,
    required this.direction,
    this.achievedAt,
  });

  final String id;
  final String title;
  final HealthMetric metric;
  final double target;
  final GoalDirection direction;
  final DateTime? achievedAt;

  bool isMet(double? value) {
    if (value == null) return false;
    return direction == GoalDirection.atLeast
        ? value >= target
        : value <= target;
  }

  HealthMilestone copyWith({DateTime? achievedAt}) => HealthMilestone(
    id: id,
    title: title,
    metric: metric,
    target: target,
    direction: direction,
    achievedAt: achievedAt ?? this.achievedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'metric': metric.name,
    'target': target,
    'direction': direction.name,
    'achievedAt': achievedAt?.toIso8601String(),
  };

  factory HealthMilestone.fromJson(Map<String, dynamic> json) =>
      HealthMilestone(
        id: json['id'] as String,
        title: json['title'] as String,
        metric: HealthMetric.values.byName(json['metric'] as String),
        target: (json['target'] as num).toDouble(),
        direction: GoalDirection.values.byName(json['direction'] as String),
        achievedAt: DateTime.tryParse(json['achievedAt'] as String? ?? ''),
      );
}
