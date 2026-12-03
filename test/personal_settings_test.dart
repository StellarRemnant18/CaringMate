import 'package:carelder/core/app_state.dart';
import 'package:carelder/screens/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'personal details and preferences persist between controllers',
    () async {
      final controller = AppController();
      await controller.loadPreferences();
      await controller.setPersonalHealthDetails(
        dateOfBirth: DateTime(1988, 3, 14),
        bloodGroup: 'AB+',
        medicalNote: 'Penicillin allergy',
      );
      await controller.setUseImperialUnits(true);
      await controller.setReminderChimeEnabled(false);
      await controller.setDiagnosticsEnabled(false);

      final restored = AppController();
      await restored.loadPreferences();

      expect(restored.dateOfBirth, DateTime(1988, 3, 14));
      expect(restored.bloodGroup, 'AB+');
      expect(restored.medicalNote, 'Penicillin allergy');
      expect(restored.useImperialUnits, isTrue);
      expect(restored.reminderChimeEnabled, isFalse);
      expect(restored.diagnosticsEnabled, isFalse);
      expect(restored.formatVolume(250), '8.5 fl oz');
      expect(restored.parseVolume('8.5'), 251);
    },
  );

  test('sign-out removes locally stored personal health details', () async {
    final controller = AppController();
    await controller.loadPreferences();
    await controller.setPersonalHealthDetails(
      dateOfBirth: DateTime(1988, 3, 14),
      bloodGroup: 'AB+',
      medicalNote: 'Private note',
    );

    await controller.clearSessionData();

    final restored = AppController();
    await restored.loadPreferences();
    expect(restored.dateOfBirth, isNull);
    expect(restored.bloodGroup, isNull);
    expect(restored.medicalNote, isEmpty);
  });

  test('rejects invalid personal health details', () async {
    final controller = AppController();
    await controller.loadPreferences();

    await expectLater(
      controller.setPersonalHealthDetails(
        dateOfBirth: DateTime.now().add(const Duration(days: 1)),
        bloodGroup: 'Unknown',
        medicalNote: 'Note',
      ),
      throwsArgumentError,
    );
  });

  testWidgets('settings page lets the user choose volume units', (
    tester,
  ) async {
    final controller = AppController();
    await controller.loadPreferences();

    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(controller: controller, child: const SettingsPage()),
      ),
    );

    final imperialOption = find.text('US customary (fl oz)');
    await tester.ensureVisible(imperialOption);
    await tester.tap(imperialOption);
    await tester.pumpAndSettle();

    expect(controller.useImperialUnits, isTrue);
  });
}
