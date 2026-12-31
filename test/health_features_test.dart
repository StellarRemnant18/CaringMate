import 'package:carelder/core/app_state.dart';
import 'package:carelder/models/health_data.dart';
import 'package:carelder/models/health_goal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('Health Connect daily data round-trips with its method-channel key', () {
    final date = DateTime(2025, 4, 3);
    final original = HealthData(
      steps: 1200,
      stepsDataAvailable: true,
      weeklyHistory: [
        DailyHealthData(
          date: date,
          steps: 1200,
          distanceMeters: 850.5,
          activeCaloriesKcal: 42,
          sleepMinutes: 420,
          mindfulnessMinutes: 12,
          systolicMmHg: 118,
          diastolicMmHg: 76,
        ),
      ],
      stepsPermissionGranted: true,
      distancePermissionGranted: true,
    );

    final restored = HealthData.fromMap(original.toMap());

    expect(restored.steps, 1200);
    expect(restored.stepsDataAvailable, isTrue);
    expect(restored.weeklyHistory, hasLength(1));
    expect(restored.weeklyHistory.single.date, date);
    expect(restored.weeklyHistory.single.distanceMeters, 850.5);
    expect(restored.weeklyHistory.single.sleepMinutes, 420);
    expect(restored.weeklyHistory.single.systolicMmHg, 118);
    expect(restored.distancePermissionGranted, isTrue);
  });

  test('HealthData keeps numeric steps separate from steps permission', () {
    final health = HealthData.fromMap({
      'steps': 9000,
      'stepsDataAvailable': true,
      'stepsPermission': true,
      'heartRatePermission': false,
      'dailyBucketCount': 1,
      'hasAnyAggregatedData': true,
    });

    expect(health.steps, 9000);
    expect(health.stepsPermissionGranted, isTrue);
    expect(health.stepsDataAvailable, isTrue);
    expect(health.dailyBucketCount, 1);
    expect(health.hasAnyAggregatedData, isTrue);
  });

  test('daily stress ratings, goals, and milestones persist locally', () async {
    final controller = AppController();
    await controller.loadPreferences();
    final today = DateTime.now();

    await controller.setStressRating(today, 3);
    await controller.saveHealthGoal(
      const HealthGoal(
        id: 'walk-1',
        metric: HealthMetric.steps,
        target: 8000,
        direction: GoalDirection.atLeast,
      ),
    );
    await controller.addHealthMilestone(
      const HealthMilestone(
        id: '',
        title: 'Weekend walks',
        metric: HealthMetric.distance,
        target: 10,
        direction: GoalDirection.atLeast,
      ),
    );

    final restored = AppController();
    await restored.loadPreferences();

    expect(restored.stressRatingForDate(today), 3);
    expect(restored.healthGoals, hasLength(1));
    expect(restored.healthGoals.single.target, 8000);
    expect(restored.healthMilestones, hasLength(1));
    expect(restored.healthMilestones.single.title, 'Weekend walks');
  });

  test('sign-out clears private Health tracking preferences', () async {
    final controller = AppController();
    await controller.loadPreferences();
    final today = DateTime.now();
    await controller.setStressRating(today, 4);
    await controller.saveHealthGoal(
      const HealthGoal(
        id: 'steps-1',
        metric: HealthMetric.steps,
        target: 5000,
        direction: GoalDirection.atLeast,
      ),
    );

    await controller.clearSessionData();

    final restored = AppController();
    await restored.loadPreferences();
    expect(restored.stressRatingsByDate, isEmpty);
    expect(restored.healthGoals, isEmpty);
    expect(restored.healthMilestones, isEmpty);
  });

  test('reaching a daily goal records an automatic milestone', () async {
    const channel = MethodChannel('caringmate/health_connect');
    final today = DateTime.now();
    final dateKey =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'checkAvailability':
              return 'available';
            case 'getGrantedPermissions':
              return <String, bool>{
                'steps': true,
                'heartRate': false,
                'distance': false,
                'activeCalories': false,
                'sleep': false,
                'mindfulness': false,
                'mindfulnessSupported': false,
                'bloodPressure': false,
              };
            case 'readHealthData':
              return <String, dynamic>{
                'steps': 9000,
                'stepsDataAvailable': true,
                'dailyBucketCount': 1,
                'hasAnyAggregatedData': true,
                'dailyData': [
                  <String, dynamic>{'date': dateKey, 'steps': 9000},
                ],
              };
            default:
              fail('Unexpected Health Connect method: ${call.method}');
          }
        });

    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final controller = AppController();
    await controller.loadPreferences();
    await controller.setStressRating(today, 2);
    await controller.saveHealthGoal(
      const HealthGoal(
        id: 'walk-1',
        metric: HealthMetric.steps,
        target: 8000,
        direction: GoalDirection.atLeast,
      ),
    );
    await controller.saveHealthGoal(
      const HealthGoal(
        id: 'stress-1',
        metric: HealthMetric.stress,
        target: 3,
        direction: GoalDirection.atMost,
      ),
    );

    await controller.refreshHealthData();

    expect(
      controller.healthMilestones.map((item) => item.title),
      containsAll([
        'Daily Steps goal reached',
        'Daily Stress self-rating goal reached',
      ]),
    );
    expect(
      controller.healthMilestones.every((item) => item.achievedAt != null),
      isTrue,
    );
  });

  test('refreshHealthData parses steps, distance, heart rate, and blood pressure', () async {
    const channel = MethodChannel('caringmate/health_connect');
    final now = DateTime.now();
    final todayKey =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final yesterdayKey =
        '${yesterday.year.toString().padLeft(4, '0')}-'
        '${yesterday.month.toString().padLeft(2, '0')}-'
        '${yesterday.day.toString().padLeft(2, '0')}';

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'checkAvailability':
              return 'available';
            case 'getGrantedPermissions':
              return <String, bool>{
                'steps': true,
                'heartRate': true,
                'distance': true,
                'activeCalories': false,
                'sleep': false,
                'mindfulness': false,
                'mindfulnessSupported': false,
                'bloodPressure': true,
              };
            case 'readHealthData':
              return <String, dynamic>{
                'steps': 4321,
                'stepsDataAvailable': true,
                'heartRateBpm': 72,
                'heartRateTimeMillis': yesterday.millisecondsSinceEpoch,
                'distanceMeters': 3150.5,
                'systolicMmHg': 120.0,
                'diastolicMmHg': 80.0,
                'dailyBucketCount': 2,
                'hasAnyAggregatedData': true,
                'dailyData': [
                  <String, dynamic>{
                    'date': yesterdayKey,
                    'steps': 5100,
                    'heartRateBpm': 72,
                    'distanceMeters': 3800.0,
                  },
                  <String, dynamic>{
                    'date': todayKey,
                    'steps': 4321,
                    'distanceMeters': 3150.5,
                    'systolicMmHg': 120.0,
                    'diastolicMmHg': 80.0,
                  },
                ],
              };
            default:
              fail('Unexpected Health Connect method: ${call.method}');
          }
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final controller = AppController();
    await controller.loadPreferences();
    await controller.refreshHealthData();

    final health = controller.healthData;
    expect(health.steps, 4321);
    expect(health.hasStepsData, isTrue);
    expect(health.distanceMeters, 3150.5);
    expect(health.heartRateBpm, 72.0);
    expect(health.systolicMmHg, 120.0);
    expect(health.diastolicMmHg, 80.0);
    expect(health.weeklyHistory, hasLength(2));
    expect(health.weeklyHistory.first.steps, 5100);
    expect(health.weeklyHistory.last.distanceMeters, 3150.5);
    expect(health.hasAnyHealthData, isTrue);
  });

  test('refreshHealthData retains steps and distance when mindfulness is granted but null', () async {
    const channel = MethodChannel('caringmate/health_connect');
    final now = DateTime.now();
    final todayKey =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'checkAvailability':
              return 'available';
            case 'getGrantedPermissions':
              return <String, bool>{
                'steps': true,
                'heartRate': false,
                'distance': true,
                'activeCalories': false,
                'sleep': false,
                'mindfulness': true,
                'mindfulnessSupported': true,
                'bloodPressure': false,
              };
            case 'readHealthData':
              return <String, dynamic>{
                'steps': 2500,
                'stepsDataAvailable': true,
                'distanceMeters': 1800.0,
                'mindfulnessMinutes': null,
                'dailyBucketCount': 1,
                'hasAnyAggregatedData': true,
                'dailyData': [
                  <String, dynamic>{
                    'date': todayKey,
                    'steps': 2500,
                    'distanceMeters': 1800.0,
                    'mindfulnessMinutes': null,
                  },
                ],
              };
            default:
              fail('Unexpected Health Connect method: ${call.method}');
          }
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    final controller = AppController();
    await controller.loadPreferences();
    await controller.refreshHealthData();

    expect(controller.healthConnectError, isNull);
    expect(controller.healthData.mindfulnessPermissionGranted, isTrue);
    expect(controller.healthData.mindfulnessMinutes, isNull);
    expect(controller.healthData.steps, 2500);
    expect(controller.healthData.distanceMeters, 1800.0);
  });
}
