import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../widgets/app_widgets.dart';
import '../widgets/hydration_reminder_settings.dart';

class HydrationSettingsPage extends StatefulWidget {
  const HydrationSettingsPage({super.key});

  @override
  State<HydrationSettingsPage> createState() => _HydrationSettingsPageState();
}

class _HydrationSettingsPageState extends State<HydrationSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  late final _targetController = TextEditingController(
    text: AppScope.of(context)
        .formatVolumeAmount(AppScope.of(context).hydrationGoalMl),
  );

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  void _saveTarget(AppController app) {
    if (!_formKey.currentState!.validate()) return;
    app.setHydrationGoalMl(app.parseVolume(_targetController.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Personal tracking target saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Hydration goal & reminders')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          const SectionHeading(
            title: 'Personal tracking target',
            subtitle: 'A value you choose for logging progress',
          ),
          SurfaceCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _targetController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Daily target',
                      suffixText: app.volumeUnit,
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      int amountMl;
                      try {
                        amountMl = app.parseVolume(value ?? '');
                      } on FormatException {
                        return 'Enter a valid volume';
                      }
                      if (amountMl < 250 || amountMl > 10000) {
                        return app.useImperialUnits
                            ? 'Enter a value from 8.5 to 338.1 fl oz'
                            : 'Enter a value from 250 to 10,000 ml';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'This is a personal display setting, not a medical recommendation. Follow guidance from your healthcare professional if you have been given one.',
                    style: TextStyle(fontSize: 11, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: () => _saveTarget(app),
                      child: const Text('Save target'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeading(
            title: 'Reminder schedule',
            subtitle: 'Optional notifications on this device',
          ),
          HydrationReminderSettings(controller: app),
        ],
      ),
    );
  }
}
