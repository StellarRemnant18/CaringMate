import 'package:flutter/material.dart';

import '../core/app_state.dart';
import 'app_widgets.dart';

class HydrationWeekSummary extends StatelessWidget {
  const HydrationWeekSummary({super.key, required this.targetMl});

  final int targetMl;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final now = DateTime.now();
    final days = List<DateTime>.generate(
      7,
      (index) => DateTime(now.year, now.month, now.day - 6 + index),
    );
    final history = app.hydrationHistoryByDate;
    final totals = <int>[for (final day in days) history[_dateKey(day)] ?? 0];
    final scaleMaximumMl = totals.fold<int>(
      targetMl,
      (maximum, value) => value > maximum ? value : maximum,
    );
    final localizations = MaterialLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                size: 18,
                color: Color(0xFF2C9BC7),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Last 7 days',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                app.useImperialUnits
                    ? 'Logged water (fl oz)'
                    : 'Logged water (L)',
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var index = 0; index < days.length; index++)
                  Expanded(
                    child: _DayBar(
                      day: days[index],
                      totalMl: totals[index],
                      scaleMaximumMl: scaleMaximumMl,
                      localizations: localizations,
                      isToday: index == days.length - 1,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Only manually logged water is included. A blank day means no entries were saved.',
            style: TextStyle(
              fontSize: 10,
              height: 1.3,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.totalMl,
    required this.scaleMaximumMl,
    required this.localizations,
    required this.isToday,
  });

  final DateTime day;
  final int totalMl;
  final int scaleMaximumMl;
  final MaterialLocalizations localizations;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final height = totalMl == 0
        ? 0.0
        : (50 * totalMl / scaleMaximumMl).clamp(4.0, 50.0).toDouble();
    final color = Theme.of(context).colorScheme.primary;
    final weekdayLabel = localizations.narrowWeekdays[day.weekday % 7];
    final amountLabel = totalMl == 0 ? 'No entry' : app.formatVolume(totalMl);

    return Tooltip(
      message: '${localizations.formatMediumDate(day)}: $amountLabel',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              totalMl == 0
                  ? '—'
                  : app.useImperialUnits
                  ? app.formatVolumeAmount(totalMl)
                  : (totalMl / 1000).toStringAsFixed(1),
              style: TextStyle(
                fontSize: 9,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 50,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 16,
                  height: height,
                  decoration: BoxDecoration(
                    color: totalMl == 0
                        ? Colors.transparent
                        : color.withOpacity(isToday ? 1 : 0.58),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              weekdayLabel,
              style: TextStyle(
                fontSize: 10,
                color: isToday
                    ? color
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
