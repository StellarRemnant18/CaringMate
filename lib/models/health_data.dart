class DailyHealthData {
  const DailyHealthData({
    required this.date,
    this.steps,
    this.heartRateBpm,
    this.distanceMeters,
    this.activeCaloriesKcal,
    this.sleepMinutes,
    this.mindfulnessMinutes,
    this.systolicMmHg,
    this.diastolicMmHg,
  });

  final DateTime date;
  final int? steps;
  final double? heartRateBpm;
  final double? distanceMeters;
  final double? activeCaloriesKcal;
  final int? sleepMinutes;
  final int? mindfulnessMinutes;
  final double? systolicMmHg;
  final double? diastolicMmHg;

  Map<String, dynamic> toMap() => {
    'date': date.toIso8601String(),
    'steps': steps,
    'heartRateBpm': heartRateBpm,
    'distanceMeters': distanceMeters,
    'activeCaloriesKcal': activeCaloriesKcal,
    'sleepMinutes': sleepMinutes,
    'mindfulnessMinutes': mindfulnessMinutes,
    'systolicMmHg': systolicMmHg,
    'diastolicMmHg': diastolicMmHg,
  };

  factory DailyHealthData.fromMap(Map<String, dynamic> map) {
    final date = DateTime.tryParse(map['date'] as String? ?? '');
    if (date == null) {
      throw const FormatException('Daily health data has an invalid date.');
    }

    return DailyHealthData(
      date: DateTime(date.year, date.month, date.day),
      steps: (map['steps'] as num?)?.toInt(),
      heartRateBpm: (map['heartRateBpm'] as num?)?.toDouble(),
      distanceMeters: (map['distanceMeters'] as num?)?.toDouble(),
      activeCaloriesKcal: (map['activeCaloriesKcal'] as num?)?.toDouble(),
      sleepMinutes: (map['sleepMinutes'] as num?)?.toInt(),
      mindfulnessMinutes: (map['mindfulnessMinutes'] as num?)?.toInt(),
      systolicMmHg: (map['systolicMmHg'] as num?)?.toDouble(),
      diastolicMmHg: (map['diastolicMmHg'] as num?)?.toDouble(),
    );
  }
}

class HealthData {
  final int steps;
  final bool stepsDataAvailable;
  final double? heartRateBpm;
  final DateTime? heartRateRecordedAt;
  final double? distanceMeters;
  final double? activeCaloriesKcal;
  final int? sleepMinutes;
  final int? mindfulnessMinutes;
  final double? systolicMmHg;
  final double? diastolicMmHg;
  final List<DailyHealthData> weeklyHistory;
  final int dailyBucketCount;
  final bool hasAnyAggregatedData;
  final bool stepsPermissionGranted;
  final bool heartRatePermissionGranted;
  final bool distancePermissionGranted;
  final bool caloriesPermissionGranted;
  final bool sleepPermissionGranted;
  final bool mindfulnessPermissionGranted;
  final bool mindfulnessSupported;
  final bool bloodPressurePermissionGranted;

  const HealthData({
    this.steps = 0,
    this.stepsDataAvailable = false,
    this.heartRateBpm,
    this.heartRateRecordedAt,
    this.distanceMeters,
    this.activeCaloriesKcal,
    this.sleepMinutes,
    this.mindfulnessMinutes,
    this.systolicMmHg,
    this.diastolicMmHg,
    this.weeklyHistory = const <DailyHealthData>[],
    this.stepsPermissionGranted = false,
    this.heartRatePermissionGranted = false,
    this.distancePermissionGranted = false,
    this.caloriesPermissionGranted = false,
    this.sleepPermissionGranted = false,
    this.mindfulnessPermissionGranted = false,
    this.mindfulnessSupported = false,
    this.bloodPressurePermissionGranted = false,
    this.dailyBucketCount = 0,
    this.hasAnyAggregatedData = false,
  });

  factory HealthData.fromMap(Map<String, dynamic> map) {
    final rawSteps = map['steps'];
    final rawHeartRate = map['heartRateBpm'];
    final rawHeartRateTime = map['heartRateTimeMillis'];
    final rawHistory = map['dailyData'] ?? map['weeklyHistory'];
    final rawStepsAvailable = map['stepsDataAvailable'];

    final parsedSteps = rawSteps is num ? rawSteps.toInt() : 0;
    final history = <DailyHealthData>[];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is! Map) continue;
        try {
          history.add(DailyHealthData.fromMap(Map<String, dynamic>.from(item)));
        } on FormatException {
          continue;
        }
      }
    }
    history.sort((a, b) => a.date.compareTo(b.date));

    return HealthData(
      steps: parsedSteps < 0 ? 0 : parsedSteps,
      stepsDataAvailable: rawStepsAvailable is bool
          ? rawStepsAvailable
          : rawSteps is num && parsedSteps >= 0,
      heartRateBpm: rawHeartRate is num ? rawHeartRate.toDouble() : null,
      heartRateRecordedAt: rawHeartRateTime is num
          ? DateTime.fromMillisecondsSinceEpoch(rawHeartRateTime.toInt())
          : null,
      distanceMeters: (map['distanceMeters'] as num?)?.toDouble(),
      activeCaloriesKcal: (map['activeCaloriesKcal'] as num?)?.toDouble(),
      sleepMinutes: (map['sleepMinutes'] as num?)?.toInt(),
      mindfulnessMinutes: (map['mindfulnessMinutes'] as num?)?.toInt(),
      systolicMmHg: (map['systolicMmHg'] as num?)?.toDouble(),
      diastolicMmHg: (map['diastolicMmHg'] as num?)?.toDouble(),
      weeklyHistory: history,
      stepsPermissionGranted: map['stepsPermission'] as bool? ?? false,
      heartRatePermissionGranted: map['heartRatePermission'] as bool? ?? false,
      distancePermissionGranted: map['distancePermission'] as bool? ?? false,
      caloriesPermissionGranted: map['caloriesPermission'] as bool? ?? false,
      sleepPermissionGranted: map['sleepPermission'] as bool? ?? false,
      mindfulnessPermissionGranted:
          map['mindfulnessPermission'] as bool? ?? false,
      mindfulnessSupported: map['mindfulnessSupported'] as bool? ?? false,
      bloodPressurePermissionGranted:
          map['bloodPressurePermission'] as bool? ?? false,
      dailyBucketCount: (map['dailyBucketCount'] as num?)?.toInt() ?? 0,
      hasAnyAggregatedData: map['hasAnyAggregatedData'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'steps': steps,
      'stepsDataAvailable': stepsDataAvailable,
      'heartRateBpm': heartRateBpm,
      'heartRateTimeMillis': heartRateRecordedAt?.millisecondsSinceEpoch,
      'distanceMeters': distanceMeters,
      'activeCaloriesKcal': activeCaloriesKcal,
      'sleepMinutes': sleepMinutes,
      'mindfulnessMinutes': mindfulnessMinutes,
      'systolicMmHg': systolicMmHg,
      'diastolicMmHg': diastolicMmHg,
      'dailyData': weeklyHistory.map((entry) => entry.toMap()).toList(),
      'stepsPermission': stepsPermissionGranted,
      'heartRatePermission': heartRatePermissionGranted,
      'distancePermission': distancePermissionGranted,
      'caloriesPermission': caloriesPermissionGranted,
      'sleepPermission': sleepPermissionGranted,
      'mindfulnessPermission': mindfulnessPermissionGranted,
      'mindfulnessSupported': mindfulnessSupported,
      'bloodPressurePermission': bloodPressurePermissionGranted,
      'dailyBucketCount': dailyBucketCount,
      'hasAnyAggregatedData': hasAnyAggregatedData,
    };
  }

  bool get hasAnyPermission =>
      stepsPermissionGranted ||
      heartRatePermissionGranted ||
      distancePermissionGranted ||
      caloriesPermissionGranted ||
      sleepPermissionGranted ||
      mindfulnessPermissionGranted ||
      bloodPressurePermissionGranted;

  bool get hasStepsData => stepsDataAvailable;

  bool get hasHeartRateData => heartRateBpm != null;

  bool get hasAnyHealthData =>
      hasStepsData ||
      hasHeartRateData ||
      distanceMeters != null ||
      activeCaloriesKcal != null ||
      sleepMinutes != null ||
      mindfulnessMinutes != null ||
      systolicMmHg != null ||
      diastolicMmHg != null ||
      weeklyHistory.any(
        (day) =>
            day.steps != null ||
            day.heartRateBpm != null ||
            day.distanceMeters != null ||
            day.activeCaloriesKcal != null ||
            day.sleepMinutes != null ||
            day.mindfulnessMinutes != null ||
            day.systolicMmHg != null ||
            day.diastolicMmHg != null,
      );
}
