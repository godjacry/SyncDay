import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/day_status.dart';
import 'animated_tap_scale.dart';

class CalendarDayTile extends StatelessWidget {
  const CalendarDayTile({
    required this.date,
    required this.isCurrentMonth,
    required this.isSelected,
    required this.status,
    required this.hasOverride,
    required this.availableCount,
    required this.totalCount,
    required this.onTap,
    super.key,
  });

  final DateTime date;
  final bool isCurrentMonth;
  final bool isSelected;
  final DayStatus status;
  final bool hasOverride;
  final int availableCount;
  final int totalCount;
  final VoidCallback onTap;

  Color get _backgroundColor => isCurrentMonth ? AppTheme.statusColor(status) : Colors.white;
  Color get _accentColor => AppTheme.statusAccent(status);
  Color get _textColor => isCurrentMonth ? AppTheme.textPrimary : AppTheme.textSecondary.withValues(alpha: 0.55);

  @override
  Widget build(BuildContext context) {
    return AnimatedTapScale(
      onTap: onTap,
      scaleDown: 0.93,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.white,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected ? AppTheme.softShadow : const [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${date.day}',
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (hasOverride)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_rounded, size: 12, color: AppTheme.primary),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                status.emoji,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const Spacer(),
            if (isCurrentMonth)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Column(
                  key: ValueKey('${date.day}-${status.code}-$hasOverride-$availableCount'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$availableCount/$totalCount свободны',
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      status.sheetLabel,
                      style: TextStyle(
                        color: _accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
