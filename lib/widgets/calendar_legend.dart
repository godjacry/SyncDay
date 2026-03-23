import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/day_status.dart';

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: const [
        _LegendChip(status: DayStatus.day),
        _LegendChip(status: DayStatus.night),
        _LegendChip(status: DayStatus.recovery),
        _LegendChip(status: DayStatus.off),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.status});

  final DayStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(status.emoji),
          const SizedBox(width: 8),
          Text(
            status.label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.statusAccent(status),
            ),
          ),
        ],
      ),
    );
  }
}
