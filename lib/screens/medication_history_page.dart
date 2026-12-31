import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../widgets/app_widgets.dart';

class MedicationHistoryPage extends StatelessWidget {
  const MedicationHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final records = AppScope.of(context).medicationHistory;
    return Scaffold(
      appBar: AppBar(title: const Text('Medication history')),
      body: records.isEmpty
          ? ListView(
              padding: EdgeInsets.all(18),
              children: [
                EmptyState(
                  icon: Icons.history_rounded,
                  title: 'No medication activity yet',
                  message: 'Actions you record on medication reminders will appear here on this device.',
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                SectionHeading(
                  title: 'Recent medication activity',
                  subtitle: 'Based on actions you recorded in CaringMate',
                ),
                for (final record in records)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: SurfaceCard(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: switch (record.action) {
                            'marked complete' => const Color(0xFFE5F4E8),
                            'marked skipped' => const Color(0xFFFFF3DF),
                            _ => const Color(0xFFEAF0F5),
                          },
                          child: Icon(
                            switch (record.action) {
                              'marked complete' => Icons.check_rounded,
                              'marked skipped' => Icons.skip_next_rounded,
                              _ => Icons.undo_rounded,
                            },
                            color: switch (record.action) {
                              'marked complete' => const Color(0xFF28875C),
                              'marked skipped' => const Color(0xFFAA7622),
                              _ => Colors.blueGrey,
                            },
                          ),
                        ),
                        title: Text(
                          record.medicationName,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${_actionLabel(record.action)} · ${_formatDateTime(context, record.recordedAt)}',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

String _actionLabel(String action) => switch (action) {
  'marked complete' => 'Marked taken',
  'marked skipped' => 'Skipped',
  _ => 'Returned to pending',
};

String _formatDateTime(BuildContext context, DateTime value) {
  final local = value.toLocal();
  final date = MaterialLocalizations.of(context).formatShortDate(local);
  final time = MaterialLocalizations.of(context)
      .formatTimeOfDay(TimeOfDay.fromDateTime(local));
  return '$date · $time';
}
