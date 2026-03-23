import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/group.dart';
import 'animated_tap_scale.dart';

class GroupFilterChips extends StatelessWidget {
  const GroupFilterChips({
    required this.groups,
    required this.selectedGroupId,
    required this.onSelected,
    super.key,
  });

  final List<Group> groups;
  final String? selectedGroupId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final chipItems = <({String? id, String label})>[
      (id: null, label: 'Все группы'),
      ...groups.map((group) => (id: group.id, label: group.name)),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chipItems
            .map(
              (chip) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _AnimatedChip(
                  label: chip.label,
                  selected: selectedGroupId == chip.id,
                  onTap: () => onSelected(chip.id),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _AnimatedChip extends StatelessWidget {
  const _AnimatedChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedTapScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: selected ? AppTheme.primaryGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? Colors.transparent : AppTheme.border),
          boxShadow: selected ? AppTheme.softShadow : const [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
