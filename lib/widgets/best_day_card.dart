import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/match_service.dart';
import 'avatar_stack.dart';

class BestDayCard extends StatelessWidget {
  const BestDayCard({
    required this.match,
    required this.groupName,
    super.key,
  });

  final DayMatch match;
  final String groupName;

  String _dateLabel(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitle = match.availableCount == match.totalUsers && match.totalUsers > 0
        ? 'Все свободны — идеальный день для встречи'
        : '${match.availableCount} из ${match.totalUsers} друзей свободны';

    return Hero(
      tag: 'best-day-card',
      child: Material(
        color: Colors.transparent,
        child: Container(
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
                  Container(
                    width: 50,
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text('💜', style: TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Лучший день', style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(groupName, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.softPurple,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${(match.availabilityRate * 100).round()}%',
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                _dateLabel(match.date),
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(subtitle, style: textTheme.bodyLarge),
              const SizedBox(height: 18),
              Row(
                children: [
                  AvatarStack(users: match.availableUsers),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      match.availableUsers.isEmpty
                          ? 'Пока без совпадений в выбранной группе'
                          : match.availableUsers.map((user) => user.name).join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(color: AppTheme.textPrimary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
