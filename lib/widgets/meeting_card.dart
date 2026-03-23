import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/app_user.dart';
import 'avatar_stack.dart';

class MeetingCard extends StatelessWidget {
  const MeetingCard({
    required this.title,
    required this.dateLabel,
    required this.groupLabel,
    required this.participants,
    super.key,
  });

  final String title;
  final String dateLabel;
  final String groupLabel;
  final List<AppUser> participants;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.softPurple,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.event_rounded, color: AppTheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(dateLabel, style: textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(groupLabel, style: textTheme.bodyMedium?.copyWith(color: AppTheme.primary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AvatarStack(users: participants, size: 30),
        ],
      ),
    );
  }
}
