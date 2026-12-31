import '../core/app_state.dart';
import '../models/app_models.dart';
import 'local_notification_service.dart';

class ReminderScheduler {
  ReminderScheduler._();

  static final ReminderScheduler instance = ReminderScheduler._();

  final LocalNotificationService _notifications =
      LocalNotificationService.instance;

  static const int _hydrationIdBase = 1800000000;
  static const int _hydrationIdLimit = 1800000999;

  int _medicationNotificationId(String medicationId) {
    // Stable FNV-1a hash, restricted to positive 31-bit notification IDs.
    var hash = 0x811c9dc5;

    for (final codeUnit in medicationId.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }

    return (hash & 0x7fffffff) % 1700000000 + 1;
  }

  Future<void> scheduleMedication(
    MedicationEntry medication, {
    bool playSound = true,
  }) async {
    final notificationId = _medicationNotificationId(medication.id);

    if (!medication.reminderEnabled || !medication.hasReminder) {
      await _notifications.cancel(notificationId);
      return;
    }

    await _notifications.scheduleDaily(
      id: notificationId,
      title: 'Medication reminder',
      body:
          'Reminder for ${medication.name}. Check your medication instructions.',
      hour: medication.reminderHour!,
      minute: medication.reminderMinute!,
      isMedication: true,
      playSound: playSound,
    );
  }

  Future<void> cancelMedication(String medicationId) async {
    await _notifications.cancel(_medicationNotificationId(medicationId));
  }

  Future<void> synchronizeMedications(
    List<MedicationEntry> medications, {
    required bool playSound,
  }) async {
    for (final medication in medications) {
      await scheduleMedication(medication, playSound: playSound);
    }
  }

  Future<void> synchronizeHydration(AppController controller) async {
    await _notifications.initialize();

    // Cancel only this scheduler's reserved hydration notification IDs.
    final pending = await _notifications.pendingNotifications();

    for (final notification in pending) {
      if (notification.id >= _hydrationIdBase &&
          notification.id <= _hydrationIdLimit) {
        await _notifications.cancel(notification.id);
      }
    }

    if (!controller.hydrationRemindersEnabled) return;

    final interval = controller.hydrationReminderIntervalMinutes;
    final startHour = controller.hydrationStartHour;
    final endHour = controller.hydrationEndHour;

    var index = 0;

    for (
      var minuteOfDay = startHour * 60;
      minuteOfDay < endHour * 60;
      minuteOfDay += interval
    ) {
      if (index > _hydrationIdLimit - _hydrationIdBase) break;

      final hour = minuteOfDay ~/ 60;
      final minute = minuteOfDay % 60;

      await _notifications.scheduleDaily(
        id: _hydrationIdBase + index,
        title: 'Hydration reminder',
        body: 'If appropriate, take a moment to drink some water.',
        hour: hour,
        minute: minute,
        isMedication: false,
        playSound: controller.reminderChimeEnabled,
      );

      index++;
    }
  }

  Future<void> synchronizeAll(AppController controller) async {
    await _notifications.initialize();
    await synchronizeMedications(
      controller.medications,
      playSound: controller.reminderChimeEnabled,
    );
    await synchronizeHydration(controller);
  }
}
