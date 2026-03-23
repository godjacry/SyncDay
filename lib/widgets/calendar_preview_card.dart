import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/match_service.dart';

class CalendarPreviewCard extends StatelessWidget {
  const CalendarPreviewCard({
    required this.matches,
    required this.onOpen,
    super.key,
  });

  final List<DayMatch> matches;
  final VoidCallback onOpen;

  String _weekday(int weekday) {
    const names = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return names[weekday - 1];
  }

  Color _cellColor(DayMatch match) {
    if (match.availabilityRate >= 0.7) {
      return AppTheme.softPurple;
    }
    if (match.availabilityRate >= 0.35) {
      return AppTheme.softGreen;
    }
    return AppTheme.softOrange;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Превью календаря', style: textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Следующие 7 дней подсвечены по шансам собрать всех.',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: onOpen,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Открыть'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: matches
                .map(
                  (match) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _cellColor(match),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            Text(_weekday(match.date.weekday), style: textTheme.bodyMedium),
                            const SizedBox(height: 6),
                            Text(
                              '${match.date.day}',
                              style: textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
