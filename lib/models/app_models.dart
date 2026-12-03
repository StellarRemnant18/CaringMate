import 'package:flutter/foundation.dart';

@immutable
class MedicationEntry {
  const MedicationEntry({
    required this.id,
    required this.name,
    required this.schedule,
    this.dosage = '',
    this.form = '',
    this.frequency = '',
    this.times = const <String>[],
    this.instructions = '',
    this.purpose = '',
    this.remainingCount,
    this.notes = '',
    this.isCompleted = false,
    this.isSkipped = false,
    this.reminderHour,
    this.reminderMinute,
    this.reminderEnabled = false,
  });

  final String id;
  final String name;
  final String schedule;
  final String dosage;
  final String form;
  final String frequency;
  final List<String> times;
  final String instructions;
  final String purpose;
  final int? remainingCount;
  final String notes;
  final bool isCompleted;
  final bool isSkipped;
  final int? reminderHour;
  final int? reminderMinute;
  final bool reminderEnabled;

  bool get hasReminder =>
      reminderHour != null &&
      reminderMinute != null &&
      reminderHour! >= 0 &&
      reminderHour! <= 23 &&
      reminderMinute! >= 0 &&
      reminderMinute! <= 59;

  MedicationEntry copyWith({
    String? name,
    String? schedule,
    String? dosage,
    String? form,
    String? frequency,
    List<String>? times,
    String? instructions,
    String? purpose,
    int? remainingCount,
    String? notes,
    bool? isCompleted,
    bool? isSkipped,
    int? reminderHour,
    int? reminderMinute,
    bool? reminderEnabled,
    bool clearReminderTime = false,
  }) {
    return MedicationEntry(
      id: id,
      name: name ?? this.name,
      schedule: schedule ?? this.schedule,
      dosage: dosage ?? this.dosage,
      form: form ?? this.form,
      frequency: frequency ?? this.frequency,
      times: times ?? this.times,
      instructions: instructions ?? this.instructions,
      purpose: purpose ?? this.purpose,
      remainingCount: remainingCount ?? this.remainingCount,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      isSkipped: isSkipped ?? this.isSkipped,
      reminderHour: clearReminderTime
          ? null
          : reminderHour ?? this.reminderHour,
      reminderMinute: clearReminderTime
          ? null
          : reminderMinute ?? this.reminderMinute,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'schedule': schedule,
    'dosage': dosage,
    'form': form,
    'frequency': frequency,
    'times': times,
    'instructions': instructions,
    'purpose': purpose,
    'remainingCount': remainingCount,
    'notes': notes,
    'isCompleted': isCompleted,
    'isSkipped': isSkipped,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'reminderEnabled': reminderEnabled,
  };

  factory MedicationEntry.fromJson(Map<String, dynamic> json) {
    return MedicationEntry(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      schedule: json['schedule'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      form: json['form'] as String? ?? '',
      frequency: json['frequency'] as String? ?? '',
      times: (json['times'] as List<dynamic>? ?? const <dynamic>[])
          .map((value) => value.toString())
          .toList(),
      instructions: json['instructions'] as String? ?? '',
      purpose: json['purpose'] as String? ?? '',
      remainingCount: (json['remainingCount'] as num?)?.toInt(),
      notes: json['notes'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      isSkipped: json['isSkipped'] as bool? ?? false,
      reminderHour: (json['reminderHour'] as num?)?.toInt(),
      reminderMinute: (json['reminderMinute'] as num?)?.toInt(),
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
    );
  }
}

@immutable
class HydrationLogEntry {
  const HydrationLogEntry({
    required this.id,
    required this.amountMl,
    required this.recordedAt,
    this.containerLabel = '',
  });

  final String id;
  final int amountMl;
  final DateTime recordedAt;
  final String containerLabel;

  Map<String, dynamic> toJson() => {
    'id': id,
    'amountMl': amountMl,
    'recordedAt': recordedAt.toIso8601String(),
    'containerLabel': containerLabel,
  };

  factory HydrationLogEntry.fromJson(Map<String, dynamic> json) =>
      HydrationLogEntry(
        id: json['id'] as String,
        amountMl: (json['amountMl'] as num).toInt(),
        recordedAt: DateTime.parse(json['recordedAt'] as String),
        containerLabel: json['containerLabel'] as String? ?? '',
      );
}

@immutable
class MedicationLogEntry {
  const MedicationLogEntry({
    required this.id,
    required this.medicationId,
    required this.medicationName,
    required this.action,
    required this.recordedAt,
  });

  final String id;
  final String medicationId;
  final String medicationName;
  final String action;
  final DateTime recordedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'medicationId': medicationId,
    'medicationName': medicationName,
    'action': action,
    'recordedAt': recordedAt.toIso8601String(),
  };

  factory MedicationLogEntry.fromJson(Map<String, dynamic> json) =>
      MedicationLogEntry(
        id: json['id'] as String,
        medicationId: json['medicationId'] as String,
        medicationName: json['medicationName'] as String,
        action: json['action'] as String,
        recordedAt: DateTime.parse(json['recordedAt'] as String),
      );
}

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime receivedAt;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      receivedAt: receivedAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'receivedAt': receivedAt.toIso8601String(),
    'isRead': isRead,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      receivedAt:
          DateTime.tryParse(json['receivedAt'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
