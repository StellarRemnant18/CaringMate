import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';
import '../models/health_goal.dart';
import '../models/health_data.dart';
import '../services/health_connect_service.dart';

class AppController extends ChangeNotifier {
  static const String _themePreferenceKey = 'carelder_theme_mode';
  static const String _largeTextPreferenceKey = 'carelder_large_text';
  static const String _medicationsKey = 'carelder_medications';
  static const String _medicationHistoryKey = 'carelder_medication_history';
  static const String _notificationsKey = 'carelder_notifications';
  static const String _waterIntakeKey = 'carelder_water_intake';
  static const String _waterDateKey = 'carelder_water_date';
  static const String _waterEntriesKey = 'carelder_water_entries';
  static const String _waterHistoryKey = 'carelder_water_history';
  static const String _hydrationEnabledKey = 'carelder_hydration_enabled';
  static const String _hydrationIntervalKey = 'carelder_hydration_interval';
  static const String _hydrationStartHourKey = 'carelder_hydration_start';
  static const String _hydrationEndHourKey = 'carelder_hydration_end';
  static const String _hydrationGoalKey = 'carelder_hydration_goal_ml';
  static const String _imperialUnitsKey = 'carelder_imperial_units';
  static const String _reminderChimeKey = 'carelder_reminder_chime';
  static const String _diagnosticsEnabledKey = 'carelder_diagnostics_enabled';
  static const String _personalHealthDetailsKey =
      'carelder_personal_health_details';
  static const String _healthGoalsKey = 'carelder_health_goals';
  static const String _healthMilestonesKey = 'carelder_health_milestones';
  static const String _stressRatingsKey = 'carelder_stress_ratings';

  ThemeMode _themeMode = ThemeMode.system;
  bool _largeTextEnabled = false;
  int _waterIntakeMl = 0;
  final List<HydrationLogEntry> _hydrationEntries = [];
  final Map<String, int> _hydrationHistoryByDate = {};

  bool _hydrationRemindersEnabled = false;
  int _hydrationReminderIntervalMinutes = 60;
  int _hydrationStartHour = 8;
  int _hydrationEndHour = 20;
  int _hydrationGoalMl = 2000;
  bool _useImperialUnits = false;
  bool _reminderChimeEnabled = true;
  bool _diagnosticsEnabled = true;
  DateTime? _dateOfBirth;
  String? _bloodGroup;
  String _medicalNote = '';

  final List<MedicationEntry> _medications = [];
  final List<MedicationLogEntry> _medicationHistory = [];
  final List<AppNotification> _notifications = [];

  SharedPreferences? _preferences;

  // ---------------------------------------------------------------------------
  // Health Connect state
  // ---------------------------------------------------------------------------

  final HealthConnectService _healthConnectService = HealthConnectService();

  HealthData _healthData = const HealthData();
  final List<HealthGoal> _healthGoals = [];
  final List<HealthMilestone> _healthMilestones = [];
  final Map<String, int> _stressRatingsByDate = {};
  bool _isHealthDataLoading = false;
  String _healthConnectAvailability = 'unknown';
  String? _healthConnectError;

  ThemeMode get themeMode => _themeMode;
  bool get largeTextEnabled => _largeTextEnabled;
  int get waterIntakeMl => _waterIntakeMl;
  List<HydrationLogEntry> get hydrationEntries =>
      List<HydrationLogEntry>.unmodifiable(_hydrationEntries);
  Map<String, int> get hydrationHistoryByDate =>
      Map<String, int>.unmodifiable(_hydrationHistoryByDate);

  bool get hydrationRemindersEnabled => _hydrationRemindersEnabled;
  int get hydrationReminderIntervalMinutes => _hydrationReminderIntervalMinutes;
  int get hydrationStartHour => _hydrationStartHour;
  int get hydrationEndHour => _hydrationEndHour;
  int get hydrationGoalMl => _hydrationGoalMl;
  bool get useImperialUnits => _useImperialUnits;
  String get volumeUnit => _useImperialUnits ? 'fl oz' : 'ml';
  bool get reminderChimeEnabled => _reminderChimeEnabled;
  bool get diagnosticsEnabled => _diagnosticsEnabled;
  DateTime? get dateOfBirth => _dateOfBirth;
  String? get bloodGroup => _bloodGroup;
  String get medicalNote => _medicalNote;

  String formatVolume(int millilitres) {
    return '${formatVolumeAmount(millilitres)} $volumeUnit';
  }

  String formatVolumeAmount(int millilitres) {
    if (!_useImperialUnits) return millilitres.toString();
    return (millilitres / 29.5735).toStringAsFixed(1);
  }

  int parseVolume(String value) {
    final amount = double.tryParse(value.trim());
    if (amount == null || !amount.isFinite) {
      throw const FormatException('Enter a valid volume.');
    }
    return (_useImperialUnits ? amount * 29.5735 : amount).round();
  }

  List<MedicationEntry> get medications =>
      List<MedicationEntry>.unmodifiable(_medications);
  List<MedicationLogEntry> get medicationHistory =>
      List<MedicationLogEntry>.unmodifiable(_medicationHistory);

  List<AppNotification> get notifications =>
      List<AppNotification>.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((item) => !item.isRead).length;

  HealthData get healthData => _healthData;
  List<HealthGoal> get healthGoals =>
      List<HealthGoal>.unmodifiable(_healthGoals);
  List<HealthMilestone> get healthMilestones =>
      List<HealthMilestone>.unmodifiable(_healthMilestones);
  Map<String, int> get stressRatingsByDate =>
      Map<String, int>.unmodifiable(_stressRatingsByDate);
  bool get isHealthDataLoading => _isHealthDataLoading;
  String get healthConnectAvailability => _healthConnectAvailability;
  String? get healthConnectError => _healthConnectError;

  bool get isHealthConnectAvailable =>
      _healthConnectAvailability == 'available';

  Future<void> loadPreferences() async {
    _preferences = await SharedPreferences.getInstance();

    final savedTheme = _preferences!.getString(_themePreferenceKey);
    _largeTextEnabled = _preferences!.getBool(_largeTextPreferenceKey) ?? false;

    _themeMode = switch (savedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    _loadMedications();
    _loadMedicationHistory();
    _loadNotifications();
    await _loadWaterIntake();
    _loadHydrationSettings();
    _loadPersonalHealthDetails();
    _loadHealthGoals();
    _loadHealthMilestones();
    _loadStressRatings();
  }

  // ---------------------------------------------------------------------------
  // Health Connect
  // ---------------------------------------------------------------------------

  /// Checks whether Health Connect is available on this device.
  Future<String> checkHealthConnectAvailability() async {
    try {
      final status = await _healthConnectService.checkAvailability();

      _healthConnectAvailability = status;
      _healthConnectError = null;

      if (status != 'available') {
        _healthData = const HealthData();
      }

      notifyListeners();
      return status;
    } catch (error) {
      _healthConnectAvailability = 'unknown';
      _healthConnectError =
          'Could not check Health Connect availability: $error';

      notifyListeners();
      return 'unknown';
    }
  }

  /// Requests Health Connect permissions.
  ///
  /// Requests access to supported Health Connect record types.
  /// The actual granted permissions are checked again after the request.
  Future<Map<String, bool>> requestHealthPermissions() async {
    try {
      final availability = await checkHealthConnectAvailability();

      if (availability != 'available') {
        _healthConnectError =
            'Health Connect is unavailable or requires an update.';

        notifyListeners();
        return {};
      }

      final requestedPermissions = await _healthConnectService
          .requestPermissions();

      // Do not rely only on the permission-request result.
      // Check the permissions currently granted by Health Connect.
      await refreshHealthData();

      return requestedPermissions;
    } catch (error) {
      _healthData = HealthData(
        stepsPermissionGranted: _healthData.stepsPermissionGranted,
        heartRatePermissionGranted: _healthData.heartRatePermissionGranted,
        distancePermissionGranted: _healthData.distancePermissionGranted,
        caloriesPermissionGranted: _healthData.caloriesPermissionGranted,
        sleepPermissionGranted: _healthData.sleepPermissionGranted,
        mindfulnessPermissionGranted: _healthData.mindfulnessPermissionGranted,
        mindfulnessSupported: _healthData.mindfulnessSupported,
        bloodPressurePermissionGranted:
            _healthData.bloodPressurePermissionGranted,
      );

      _healthConnectError = 'Health permissions could not be requested: $error';

      notifyListeners();
      return {};
    }
  }

  /// Refreshes health data using whichever permissions are currently granted.
  ///
  /// Each record type is independent. Grant only the types needed by the user.
  Future<void> refreshHealthData({
    DateTime? startTime,
    DateTime? endTime,
  }) async {
    if (_isHealthDataLoading) return;

    Map<String, bool>? grantedPermissions;

    _isHealthDataLoading = true;
    _healthConnectError = null;
    notifyListeners();

    try {
      // Always check current availability before reading records.
      final availability = await _healthConnectService.checkAvailability();

      _healthConnectAvailability = availability;

      if (availability != 'available') {
        _healthData = const HealthData();
        _healthConnectError =
            'Health Connect is unavailable or requires an update.';
        return;
      }

      // Check current permissions instead of assuming they remain granted.
      final permissions = await _healthConnectService.getGrantedPermissions();
      grantedPermissions = permissions;

      // No permissions: clear readings and retain the actual permission state.
      final hasGrantedPermission = const [
        'steps',
        'heartRate',
        'distance',
        'activeCalories',
        'sleep',
        'mindfulness',
        'bloodPressure',
      ].any((key) => permissions[key] ?? false);
      if (!hasGrantedPermission) {
        _healthData = HealthData(
          stepsPermissionGranted: permissions['steps'] ?? false,
          heartRatePermissionGranted: permissions['heartRate'] ?? false,
          distancePermissionGranted: permissions['distance'] ?? false,
          caloriesPermissionGranted: permissions['activeCalories'] ?? false,
          sleepPermissionGranted: permissions['sleep'] ?? false,
          mindfulnessPermissionGranted: permissions['mindfulness'] ?? false,
          mindfulnessSupported: permissions['mindfulnessSupported'] ?? false,
          bloodPressurePermissionGranted: permissions['bloodPressure'] ?? false,
        );
        return;
      }

      // Read records whenever at least one permission is granted.
      final now = DateTime.now();
      final rangeStart =
          startTime ?? DateTime(now.year, now.month, now.day - 6);
      final rangeEnd = endTime ?? now;
      final rawData = await _healthConnectService.readHealthData(
        startTime: rangeStart,
        endTime: rangeEnd,
      );

      // Use the permissions checked directly from Health Connect.
      final combinedData = <String, dynamic>{
        ...rawData,
        'stepsPermission': permissions['steps'] ?? false,
        'heartRatePermission': permissions['heartRate'] ?? false,
        'distancePermission': permissions['distance'] ?? false,
        'caloriesPermission': permissions['activeCalories'] ?? false,
        'sleepPermission': permissions['sleep'] ?? false,
        'mindfulnessPermission': permissions['mindfulness'] ?? false,
        'mindfulnessSupported': permissions['mindfulnessSupported'] ?? false,
        'bloodPressurePermission': permissions['bloodPressure'] ?? false,
      };

      debugPrint(
        '[HealthConnect] Read diagnostics: '
        'range=$rangeStart..$rangeEnd, '
        'stepsPermission=${combinedData['stepsPermission']}, '
        'heartRatePermission=${combinedData['heartRatePermission']}, '
        'distancePermission=${combinedData['distancePermission']}, '
        'sleepPermission=${combinedData['sleepPermission']}, '
        'dailyBuckets=${combinedData['dailyBucketCount']}, '
        'hasAggregatedData=${combinedData['hasAnyAggregatedData']}, '
        'stepsDataAvailable=${combinedData['stepsDataAvailable']}, '
        'steps=${combinedData['steps']}, '
        'distanceMeters=${combinedData['distanceMeters']}, '
        'heartRateBpm=${combinedData['heartRateBpm']}',
      );

      _healthData = HealthData.fromMap(combinedData);
      await _recordAchievedMilestones();
    } catch (error) {
      // Clear old readings so the UI cannot display stale health data.
      // Preserve the latest permission information if it was retrieved.
      _healthData = HealthData(
        stepsPermissionGranted:
            grantedPermissions?['steps'] ?? _healthData.stepsPermissionGranted,
        heartRatePermissionGranted:
            grantedPermissions?['heartRate'] ??
            _healthData.heartRatePermissionGranted,
        distancePermissionGranted:
            grantedPermissions?['distance'] ??
            _healthData.distancePermissionGranted,
        caloriesPermissionGranted:
            grantedPermissions?['activeCalories'] ??
            _healthData.caloriesPermissionGranted,
        sleepPermissionGranted:
            grantedPermissions?['sleep'] ?? _healthData.sleepPermissionGranted,
        mindfulnessPermissionGranted:
            grantedPermissions?['mindfulness'] ??
            _healthData.mindfulnessPermissionGranted,
        mindfulnessSupported:
            grantedPermissions?['mindfulnessSupported'] ??
            _healthData.mindfulnessSupported,
        bloodPressurePermissionGranted:
            grantedPermissions?['bloodPressure'] ??
            _healthData.bloodPressurePermissionGranted,
      );

      if (error is PlatformException) {
        _healthConnectError =
            'Health Connect error: ${error.code}\n'
            'Message: ${error.message ?? 'No message'}\n'
            'Details: ${error.details ?? 'No additional details'}';

        debugPrint('[HealthConnect] Error code: ${error.code}');
        debugPrint('[HealthConnect] Error message: ${error.message}');
        debugPrint('[HealthConnect] Error details: ${error.details}');
      } else {
        _healthConnectError = 'Health data could not be retrieved: $error';
        debugPrint('[HealthConnect] Error: $error');
      }
    } finally {
      _isHealthDataLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Medication, notification, hydration and theme functionality
  // ---------------------------------------------------------------------------

  void _loadMedications() {
    _medications.clear();

    try {
      final raw = _preferences?.getString(_medicationsKey);
      if (raw == null) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      for (final item in decoded) {
        if (item is Map) {
          try {
            _medications.add(
              MedicationEntry.fromJson(Map<String, dynamic>.from(item)),
            );
          } catch (error) {
            debugPrint('Skipping invalid medication record: $error');
          }
        }
      }
    } catch (error) {
      debugPrint('Medication data could not be loaded: $error');
    }
  }

  void _loadMedicationHistory() {
    _medicationHistory.clear();
    try {
      final raw = _preferences?.getString(_medicationHistoryKey);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      for (final item in decoded) {
        if (item is! Map) continue;
        try {
          _medicationHistory.add(
            MedicationLogEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        } catch (error) {
          debugPrint('Skipping invalid medication history record: $error');
        }
      }
      _medicationHistory.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    } catch (error) {
      debugPrint('Medication history could not be loaded: $error');
    }
  }

  void _loadNotifications() {
    _notifications.clear();

    try {
      final raw = _preferences?.getString(_notificationsKey);
      if (raw == null) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      for (final item in decoded) {
        if (item is Map) {
          try {
            _notifications.add(
              AppNotification.fromJson(Map<String, dynamic>.from(item)),
            );
          } catch (error) {
            debugPrint('Skipping invalid notification record: $error');
          }
        }
      }
    } catch (error) {
      debugPrint('Notification data could not be loaded: $error');
    }
  }

  Future<void> _loadWaterIntake() async {
    _hydrationHistoryByDate.clear();
    try {
      final rawHistory = _preferences?.getString(_waterHistoryKey);
      final decodedHistory = rawHistory == null ? null : jsonDecode(rawHistory);
      if (decodedHistory is Map) {
        for (final entry in decodedHistory.entries) {
          final total = (entry.value as num?)?.toInt() ?? 0;
          if (entry.key is String && total > 0) {
            _hydrationHistoryByDate[entry.key as String] = total;
          }
        }
      }
      _trimHydrationHistory();
    } catch (error) {
      debugPrint('Hydration history could not be loaded: $error');
    }

    final today = _dateKey(DateTime.now());
    final savedDate = _preferences?.getString(_waterDateKey);

    if (savedDate != today) {
      if (savedDate != null) {
        _setHydrationDayTotal(
          savedDate,
          _preferences?.getInt(_waterIntakeKey) ?? 0,
        );
      }
      _waterIntakeMl = 0;
      _hydrationEntries.clear();
      await _preferences?.setInt(_waterIntakeKey, 0);
      await _preferences?.setString(_waterDateKey, today);
      await _preferences?.setString(_waterEntriesKey, '[]');
      await _saveHydrationHistory();
      return;
    }

    _waterIntakeMl = _preferences?.getInt(_waterIntakeKey) ?? 0;

    if (_waterIntakeMl < 0) {
      _waterIntakeMl = 0;
    }
    _setHydrationDayTotal(today, _waterIntakeMl);
    await _saveHydrationHistory();

    _hydrationEntries.clear();
    try {
      final rawEntries = _preferences?.getString(_waterEntriesKey);
      if (rawEntries == null) return;
      final decodedEntries = jsonDecode(rawEntries);
      if (decodedEntries is! List) return;
      for (final item in decodedEntries) {
        if (item is! Map) continue;
        try {
          _hydrationEntries.add(
            HydrationLogEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        } catch (error) {
          debugPrint('Skipping invalid hydration log: $error');
        }
      }
      _hydrationEntries.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    } catch (error) {
      debugPrint('Hydration log could not be loaded: $error');
    }
  }

  void _loadHydrationSettings() {
    _hydrationGoalMl = _preferences?.getInt(_hydrationGoalKey) ?? 2000;
    if (_hydrationGoalMl < 250 || _hydrationGoalMl > 10000) {
      _hydrationGoalMl = 2000;
    }

    _hydrationRemindersEnabled =
        _preferences?.getBool(_hydrationEnabledKey) ?? false;

    _hydrationReminderIntervalMinutes =
        _preferences?.getInt(_hydrationIntervalKey) ?? 60;

    _hydrationStartHour = _preferences?.getInt(_hydrationStartHourKey) ?? 8;

    _hydrationEndHour = _preferences?.getInt(_hydrationEndHourKey) ?? 20;

    if (_hydrationReminderIntervalMinutes < 15 ||
        _hydrationReminderIntervalMinutes > 240) {
      _hydrationReminderIntervalMinutes = 60;
    }

    if (_hydrationStartHour < 0 ||
        _hydrationStartHour > 23 ||
        _hydrationEndHour < 1 ||
        _hydrationEndHour > 24 ||
        _hydrationStartHour >= _hydrationEndHour) {
      _hydrationStartHour = 8;
      _hydrationEndHour = 20;
    }

    _useImperialUnits = _preferences?.getBool(_imperialUnitsKey) ?? false;
    _reminderChimeEnabled = _preferences?.getBool(_reminderChimeKey) ?? true;
    _diagnosticsEnabled = _preferences?.getBool(_diagnosticsEnabledKey) ?? true;
  }

  static const List<String> _bloodGroups = <String>[
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  void _loadPersonalHealthDetails() {
    _dateOfBirth = null;
    _bloodGroup = null;
    _medicalNote = '';

    try {
      final raw = _preferences?.getString(_personalHealthDetailsKey);
      if (raw == null) return;

      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final details = Map<String, dynamic>.from(decoded);
      final date = DateTime.tryParse(details['dateOfBirth'] as String? ?? '');
      final bloodGroup = details['bloodGroup'] as String?;
      final medicalNote = details['medicalNote'] as String? ?? '';

      if (date != null &&
          !date.isBefore(DateTime(1900)) &&
          !date.isAfter(DateTime.now())) {
        _dateOfBirth = DateTime(date.year, date.month, date.day);
      }
      if (_bloodGroups.contains(bloodGroup)) _bloodGroup = bloodGroup;
      if (medicalNote.length <= 500) _medicalNote = medicalNote;
    } catch (error) {
      debugPrint('Personal health details could not be loaded: $error');
    }
  }

  List<Map<String, dynamic>> _readStoredRecords(String key) {
    try {
      final raw = _preferences?.getString(key);
      if (raw == null) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    } catch (error) {
      debugPrint('Local health records could not be loaded ($key): $error');
      return const [];
    }
  }

  void _loadHealthGoals() {
    _healthGoals.clear();
    for (final record in _readStoredRecords(_healthGoalsKey)) {
      try {
        _healthGoals.add(HealthGoal.fromJson(record));
      } catch (error) {
        debugPrint('Skipping invalid health goal: $error');
      }
    }
  }

  void _loadHealthMilestones() {
    _healthMilestones.clear();
    for (final record in _readStoredRecords(_healthMilestonesKey)) {
      try {
        _healthMilestones.add(HealthMilestone.fromJson(record));
      } catch (error) {
        debugPrint('Skipping invalid health milestone: $error');
      }
    }
  }

  void _loadStressRatings() {
    _stressRatingsByDate.clear();
    try {
      final raw = _preferences?.getString(_stressRatingsKey);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      for (final entry in decoded.entries) {
        final date = DateTime.tryParse(entry.key.toString());
        final rating = (entry.value as num?)?.toInt();
        if (date != null && rating != null && rating >= 1 && rating <= 5) {
          _stressRatingsByDate[_dateKey(date)] = rating;
        }
      }
    } catch (error) {
      debugPrint('Stress self-ratings could not be loaded: $error');
    }
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  void _setHydrationDayTotal(String date, int totalMl) {
    if (totalMl > 0) {
      _hydrationHistoryByDate[date] = totalMl;
    } else {
      _hydrationHistoryByDate.remove(date);
    }
    _trimHydrationHistory();
  }

  void _trimHydrationHistory() {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    _hydrationHistoryByDate.removeWhere((date, _) {
      try {
        return DateTime.parse(date).isBefore(cutoff);
      } on FormatException {
        return true;
      }
    });
  }

  Future<void> _saveHydrationHistory() async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();
      await preferences.setString(
        _waterHistoryKey,
        jsonEncode(_hydrationHistoryByDate),
      );
    } catch (error) {
      debugPrint('Hydration history could not be saved: $error');
    }
  }

  void setThemeMode(ThemeMode value) {
    if (_themeMode == value) return;

    _themeMode = value;
    notifyListeners();
    _saveThemeMode(value);
  }

  void setLargeTextEnabled(bool enabled) {
    if (_largeTextEnabled == enabled) return;
    _largeTextEnabled = enabled;
    notifyListeners();
    _saveLargeTextPreference(enabled);
  }

  Future<void> setUseImperialUnits(bool enabled) async {
    if (_useImperialUnits == enabled) return;
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_imperialUnitsKey, enabled);
    if (!saved) throw StateError('Unit preference could not be saved.');
    _useImperialUnits = enabled;
    notifyListeners();
  }

  Future<void> setReminderChimeEnabled(bool enabled) async {
    if (_reminderChimeEnabled == enabled) return;
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_reminderChimeKey, enabled);
    if (!saved) {
      throw StateError('Reminder sound preference could not be saved.');
    }
    _reminderChimeEnabled = enabled;
    notifyListeners();
  }

  Future<void> setDiagnosticsEnabled(bool enabled) async {
    if (_diagnosticsEnabled == enabled) return;
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_diagnosticsEnabledKey, enabled);
    if (!saved) throw StateError('Diagnostics preference could not be saved.');
    _diagnosticsEnabled = enabled;
    notifyListeners();
  }

  Future<void> setPersonalHealthDetails({
    required DateTime? dateOfBirth,
    required String? bloodGroup,
    required String medicalNote,
  }) async {
    final normalizedNote = medicalNote.trim();
    if (dateOfBirth != null &&
        (dateOfBirth.isBefore(DateTime(1900)) ||
            dateOfBirth.isAfter(DateTime.now()))) {
      throw ArgumentError.value(
        dateOfBirth,
        'dateOfBirth',
        'Must be between 1900 and today.',
      );
    }
    if (bloodGroup != null && !_bloodGroups.contains(bloodGroup)) {
      throw ArgumentError.value(
        bloodGroup,
        'bloodGroup',
        'Unsupported blood group.',
      );
    }
    if (normalizedNote.length > 500) {
      throw ArgumentError.value(
        medicalNote,
        'medicalNote',
        'Must be 500 characters or fewer.',
      );
    }

    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _personalHealthDetailsKey,
      jsonEncode({
        'dateOfBirth': dateOfBirth == null
            ? null
            : DateTime(
                dateOfBirth.year,
                dateOfBirth.month,
                dateOfBirth.day,
              ).toIso8601String(),
        'bloodGroup': bloodGroup,
        'medicalNote': normalizedNote,
      }),
    );
    if (!saved) {
      throw StateError('Personal health details could not be saved.');
    }

    _dateOfBirth = dateOfBirth == null
        ? null
        : DateTime(dateOfBirth.year, dateOfBirth.month, dateOfBirth.day);
    _bloodGroup = bloodGroup;
    _medicalNote = normalizedNote;
    notifyListeners();
  }

  int? stressRatingForDate(DateTime date) =>
      _stressRatingsByDate[_dateKey(date)];

  Future<void> setStressRating(DateTime date, int rating) async {
    if (rating < 1 || rating > 5) {
      throw ArgumentError.value(rating, 'rating', 'Must be from 1 to 5.');
    }
    _stressRatingsByDate[_dateKey(date)] = rating;
    await _saveStressRatings();
    notifyListeners();
    await _recordAchievedMilestones();
  }

  Future<void> removeStressRating(DateTime date) async {
    if (_stressRatingsByDate.remove(_dateKey(date)) == null) return;
    await _saveStressRatings();
    notifyListeners();
  }

  Future<void> saveHealthGoal(HealthGoal goal) async {
    if (!goal.target.isFinite || goal.target <= 0) {
      throw ArgumentError.value(goal.target, 'target', 'Must be positive.');
    }
    final index = _healthGoals.indexWhere((item) => item.id == goal.id);
    if (index < 0) {
      _healthGoals.add(goal);
    } else {
      _healthGoals[index] = goal;
    }
    await _saveHealthGoals();
    notifyListeners();
    await _recordAchievedMilestones();
  }

  Future<void> removeHealthGoal(String id) async {
    if (!_healthGoals.any((item) => item.id == id)) return;
    _healthGoals.removeWhere((item) => item.id == id);
    await _saveHealthGoals();
    notifyListeners();
  }

  Future<void> addHealthMilestone(HealthMilestone milestone) async {
    if (milestone.title.trim().isEmpty || milestone.title.trim().length > 60) {
      throw ArgumentError.value(
        milestone.title,
        'title',
        'Must be between 1 and 60 characters.',
      );
    }
    if (!milestone.target.isFinite || milestone.target <= 0) {
      throw ArgumentError.value(
        milestone.target,
        'target',
        'Must be positive.',
      );
    }
    if (_healthMilestones.length >= 100) {
      throw StateError('Remove a milestone before adding another.');
    }
    _healthMilestones.add(
      HealthMilestone(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: milestone.title.trim(),
        metric: milestone.metric,
        target: milestone.target,
        direction: milestone.direction,
      ),
    );
    await _saveHealthMilestones();
    notifyListeners();
    await _recordAchievedMilestones();
  }

  Future<void> removeHealthMilestone(String id) async {
    if (!_healthMilestones.any((item) => item.id == id)) return;
    _healthMilestones.removeWhere((item) => item.id == id);
    await _saveHealthMilestones();
    notifyListeners();
  }

  Future<void> _recordAchievedMilestones() async {
    var changed = false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DailyHealthData? todayData;
    for (final day in _healthData.weeklyHistory) {
      if (day.date.year == today.year &&
          day.date.month == today.month &&
          day.date.day == today.day) {
        todayData = day;
        break;
      }
    }
    todayData ??= DailyHealthData(date: today);

    for (var index = 0; index < _healthMilestones.length; index++) {
      final milestone = _healthMilestones[index];
      if (milestone.achievedAt != null) continue;
      final value = milestone.metric.weeklyValue(
        _healthData.weeklyHistory,
        stressRatings: _stressRatingsByDate,
      );
      if (milestone.isMet(value)) {
        _healthMilestones[index] = milestone.copyWith(
          achievedAt: DateTime.now(),
        );
        changed = true;
      }
    }

    for (final goal in _healthGoals) {
      final id = 'goal-${goal.id}';
      if (_healthMilestones.any((item) => item.id == id)) continue;
      final value = goal.metric.dailyValue(
        todayData,
        stressRating: _stressRatingsByDate[_dateKey(today)],
      );
      if (!goal.isMet(value)) continue;
      _healthMilestones.add(
        HealthMilestone(
          id: id,
          title: 'Daily ${goal.metric.label} goal reached',
          metric: goal.metric,
          target: goal.target,
          direction: goal.direction,
          achievedAt: now,
        ),
      );
      changed = true;
    }

    if (!changed) return;
    await _saveHealthMilestones();
    notifyListeners();
  }

  Future<void> _saveHealthGoals() async {
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _healthGoalsKey,
      jsonEncode(_healthGoals.map((goal) => goal.toJson()).toList()),
    );
    if (!saved) throw StateError('Health goals could not be saved.');
  }

  Future<void> _saveHealthMilestones() async {
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _healthMilestonesKey,
      jsonEncode(_healthMilestones.map((item) => item.toJson()).toList()),
    );
    if (!saved) throw StateError('Health milestones could not be saved.');
  }

  Future<void> _saveStressRatings() async {
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _stressRatingsKey,
      jsonEncode(_stressRatingsByDate),
    );
    if (!saved) throw StateError('Stress self-rating could not be saved.');
  }

  Future<void> _saveLargeTextPreference(bool enabled) async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();
      await preferences.setBool(_largeTextPreferenceKey, enabled);
    } catch (error) {
      debugPrint('Text size preference could not be saved: $error');
    }
  }

  Future<void> _saveThemeMode(ThemeMode value) async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();

      final valueToSave = switch (value) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

      await preferences.setString(_themePreferenceKey, valueToSave);
    } catch (error) {
      debugPrint('Theme preference could not be saved: $error');
    }
  }

  void addWater(int millilitres, {String containerLabel = 'Water'}) {
    if (millilitres <= 0) return;

    _waterIntakeMl += millilitres;
    _hydrationEntries.insert(
      0,
      HydrationLogEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        amountMl: millilitres,
        recordedAt: DateTime.now(),
        containerLabel: containerLabel,
      ),
    );
    notifyListeners();
    _saveWaterIntake();
  }

  void setHydrationGoalMl(int millilitres) {
    if (millilitres < 250 || millilitres > 10000) return;
    if (_hydrationGoalMl == millilitres) return;
    _hydrationGoalMl = millilitres;
    notifyListeners();
    _saveHydrationGoal();
  }

  Future<void> _saveHydrationGoal() async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();
      await preferences.setInt(_hydrationGoalKey, _hydrationGoalMl);
    } catch (error) {
      debugPrint('Hydration display target could not be saved: $error');
    }
  }

  void removeWaterEntry(String id) {
    final index = _hydrationEntries.indexWhere((entry) => entry.id == id);
    if (index < 0) return;
    final removed = _hydrationEntries.removeAt(index);
    _waterIntakeMl = (_waterIntakeMl - removed.amountMl)
        .clamp(0, 1 << 30)
        .toInt();
    notifyListeners();
    _saveWaterIntake();
  }

  void resetWater() {
    if (_waterIntakeMl == 0 && _hydrationEntries.isEmpty) return;

    _waterIntakeMl = 0;
    _hydrationEntries.clear();
    notifyListeners();
    _saveWaterIntake();
  }

  Future<void> _saveWaterIntake() async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();
      _setHydrationDayTotal(_dateKey(DateTime.now()), _waterIntakeMl);

      await preferences.setInt(_waterIntakeKey, _waterIntakeMl);

      await preferences.setString(_waterDateKey, _dateKey(DateTime.now()));
      await preferences.setString(
        _waterEntriesKey,
        jsonEncode(_hydrationEntries.map((entry) => entry.toJson()).toList()),
      );
      await preferences.setString(
        _waterHistoryKey,
        jsonEncode(_hydrationHistoryByDate),
      );
    } catch (error) {
      debugPrint('Water intake could not be saved: $error');
    }
  }

  void setHydrationReminderSettings({
    required bool enabled,
    required int intervalMinutes,
    required int startHour,
    required int endHour,
  }) {
    if (intervalMinutes < 15 ||
        intervalMinutes > 240 ||
        startHour < 0 ||
        startHour > 23 ||
        endHour < 1 ||
        endHour > 24 ||
        startHour >= endHour) {
      throw ArgumentError('Invalid hydration reminder settings.');
    }

    _hydrationRemindersEnabled = enabled;
    _hydrationReminderIntervalMinutes = intervalMinutes;
    _hydrationStartHour = startHour;
    _hydrationEndHour = endHour;

    notifyListeners();
    _saveHydrationSettings();
  }

  Future<void> _saveHydrationSettings() async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();

      await preferences.setBool(
        _hydrationEnabledKey,
        _hydrationRemindersEnabled,
      );

      await preferences.setInt(
        _hydrationIntervalKey,
        _hydrationReminderIntervalMinutes,
      );

      await preferences.setInt(_hydrationStartHourKey, _hydrationStartHour);

      await preferences.setInt(_hydrationEndHourKey, _hydrationEndHour);
    } catch (error) {
      debugPrint('Hydration settings could not be saved: $error');
    }
  }

  void addMedication(MedicationEntry entry) {
    _medications.insert(0, entry);
    notifyListeners();
    _saveMedications();
  }

  void updateMedication(MedicationEntry entry) {
    final index = _medications.indexWhere((item) => item.id == entry.id);
    if (index < 0) return;
    _medications[index] = entry;
    notifyListeners();
    _saveMedications();
  }

  void toggleMedication(String id, bool completed) {
    final index = _medications.indexWhere((item) => item.id == id);

    if (index < 0) return;

    final medication = _medications[index];
    if (medication.isCompleted == completed && !medication.isSkipped) return;
    _medications[index] = medication.copyWith(
      isCompleted: completed,
      isSkipped: false,
    );
    _medicationHistory.insert(
      0,
      MedicationLogEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        medicationId: medication.id,
        medicationName: medication.name,
        action: completed ? 'marked complete' : 'returned to pending',
        recordedAt: DateTime.now(),
      ),
    );
    if (_medicationHistory.length > 500) {
      _medicationHistory.removeRange(500, _medicationHistory.length);
    }

    notifyListeners();
    _saveMedications();
    _saveMedicationHistory();
  }

  void skipMedication(String id) {
    final index = _medications.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final medication = _medications[index];
    if (medication.isCompleted || medication.isSkipped) return;

    _medications[index] = medication.copyWith(
      isCompleted: false,
      isSkipped: true,
    );
    _medicationHistory.insert(
      0,
      MedicationLogEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        medicationId: medication.id,
        medicationName: medication.name,
        action: 'marked skipped',
        recordedAt: DateTime.now(),
      ),
    );
    if (_medicationHistory.length > 500) {
      _medicationHistory.removeRange(500, _medicationHistory.length);
    }
    notifyListeners();
    _saveMedications();
    _saveMedicationHistory();
  }

  void removeMedication(String id) {
    final previousLength = _medications.length;

    _medications.removeWhere((item) => item.id == id);

    if (_medications.length == previousLength) return;

    notifyListeners();
    _saveMedications();
  }

  Future<void> _saveMedications() async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();

      await preferences.setString(
        _medicationsKey,
        jsonEncode(_medications.map((item) => item.toJson()).toList()),
      );
    } catch (error) {
      debugPrint('Medication records could not be saved: $error');
    }
  }

  Future<void> _saveMedicationHistory() async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();
      await preferences.setString(
        _medicationHistoryKey,
        jsonEncode(_medicationHistory.map((entry) => entry.toJson()).toList()),
      );
    } catch (error) {
      debugPrint('Medication history could not be saved: $error');
    }
  }

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);

    if (_notifications.length > 100) {
      _notifications.removeRange(100, _notifications.length);
    }

    notifyListeners();
    _saveNotifications();
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);

    if (index < 0 || _notifications[index].isRead) return;

    _notifications[index] = _notifications[index].copyWith(isRead: true);

    notifyListeners();
    _saveNotifications();
  }

  void markAllNotificationsRead() {
    if (_notifications.every((item) => item.isRead)) return;

    for (var index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }

    notifyListeners();
    _saveNotifications();
  }

  void clearNotifications() {
    if (_notifications.isEmpty) return;

    _notifications.clear();
    notifyListeners();
    _saveNotifications();
  }

  Future<void> _saveNotifications() async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();

      await preferences.setString(
        _notificationsKey,
        jsonEncode(_notifications.map((item) => item.toJson()).toList()),
      );
    } catch (error) {
      debugPrint('Notifications could not be saved: $error');
    }
  }

  Future<void> clearSessionData() async {
    if (_waterIntakeMl == 0 &&
        _hydrationEntries.isEmpty &&
        _hydrationHistoryByDate.isEmpty &&
        _medications.isEmpty &&
        _medicationHistory.isEmpty &&
        _notifications.isEmpty &&
        _dateOfBirth == null &&
        _bloodGroup == null &&
        _medicalNote.isEmpty &&
        _healthGoals.isEmpty &&
        _healthMilestones.isEmpty &&
        _stressRatingsByDate.isEmpty &&
        !_healthData.hasAnyHealthData &&
        !_healthData.hasAnyPermission) {
      return;
    }

    final preferences = _preferences;
    if (preferences != null) {
      for (final key in [
        _personalHealthDetailsKey,
        _healthGoalsKey,
        _healthMilestonesKey,
        _stressRatingsKey,
      ]) {
        final removed = await preferences.remove(key);
        if (!removed && preferences.containsKey(key)) {
          throw StateError('Personal health data could not be cleared.');
        }
      }
    }

    _waterIntakeMl = 0;
    _hydrationEntries.clear();
    _hydrationHistoryByDate.clear();
    _medications.clear();
    _medicationHistory.clear();
    _notifications.clear();
    _dateOfBirth = null;
    _bloodGroup = null;
    _medicalNote = '';
    _healthGoals.clear();
    _healthMilestones.clear();
    _stressRatingsByDate.clear();
    _healthData = const HealthData();

    notifyListeners();
    _saveWaterIntake();
    _saveHydrationHistory();
    _saveMedications();
    _saveMedicationHistory();
    _saveNotifications();
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();

    assert(scope != null, 'AppScope is missing above this context.');

    return scope!.notifier!;
  }
}
