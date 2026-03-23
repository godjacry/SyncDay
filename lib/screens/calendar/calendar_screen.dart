import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/firestore_schema.dart';
import '../../models/app_user.dart';
import '../../models/day_status.dart';
import '../../models/group.dart';
import '../../services/match_service.dart';
import '../../widgets/best_day_card.dart';
import '../../widgets/calendar_day_tile.dart';
import '../../widgets/calendar_legend.dart';
import '../../widgets/group_filter_chips.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    required this.users,
    required this.groups,
    required this.currentUserId,
    required this.onUsersChanged,
    this.initialGroupId,
    super.key,
  });

  final List<AppUser> users;
  final List<Group> groups;
  final String currentUserId;
  final ValueChanged<List<AppUser>> onUsersChanged;
  final String? initialGroupId;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final MatchService _matchService = const MatchService();
  late DateTime _visibleMonth;
  late String? _selectedGroupId;
  late List<AppUser> _users;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedGroupId = widget.initialGroupId;
    _users = List<AppUser>.from(widget.users);
  }

  List<AppUser> get _scopedUsers => _matchService.usersForSelection(
        allUsers: _users,
        groups: widget.groups,
        selectedGroupId: _selectedGroupId,
      );

  AppUser get _currentUser => _users.firstWhere((user) => user.id == widget.currentUserId);

  List<DateTime> _daysForCalendar(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final firstVisibleDay = firstDay.subtract(Duration(days: firstDay.weekday - 1));
    return List<DateTime>.generate(42, (index) {
      return DateTime(firstVisibleDay.year, firstVisibleDay.month, firstVisibleDay.day + index);
    });
  }

  String _monthLabel(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _groupName(String? groupId) {
    if (groupId == null) {
      return 'Все группы';
    }

    return widget.groups.firstWhere((group) => group.id == groupId).name;
  }

  void _replaceCurrentUser(AppUser updatedUser) {
    final updatedUsers = _users
        .map((user) => user.id == updatedUser.id ? updatedUser : user)
        .toList(growable: false);

    setState(() {
      _users = updatedUsers;
    });
    widget.onUsersChanged(updatedUsers);
  }

  Future<void> _showDayBottomSheet(DateTime date) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, bottomSheetSetState) {
            Future<void> applyOverride(DayStatus status) async {
              final updatedUser = _currentUser.withOverride(date: date, status: status);
              _replaceCurrentUser(updatedUser);
              bottomSheetSetState(() {});
            }

            Future<void> clearOverride() async {
              final updatedUser = _currentUser.clearOverride(date);
              _replaceCurrentUser(updatedUser);
              bottomSheetSetState(() {});
            }

            final refreshedCurrentUser = _currentUser;
            final refreshedDayMatch = _matchService.evaluateDay(date: date, users: _scopedUsers);
            final refreshedStatus = refreshedCurrentUser.statusForDate(date);
            final refreshedHasOverride = refreshedCurrentUser.hasOverrideOn(date);
            final refreshedGroupStats = widget.groups
                .map((group) {
                  final users = _matchService.usersForSelection(
                    allUsers: _users,
                    groups: widget.groups,
                    selectedGroupId: group.id,
                  );
                  final match = _matchService.evaluateDay(date: date, users: users);
                  return (group: group, match: match);
                })
                .toList();

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 46,
                          height: 5,
                          decoration: BoxDecoration(
                            color: AppTheme.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Дата ${date.day}.${date.month}.${date.year}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Firestore overrides: ${SyncDayFirestoreSchema.overrideDocumentPath(widget.currentUserId)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.statusColor(refreshedStatus),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Text(refreshedStatus.emoji, style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    refreshedStatus.label,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    refreshedHasOverride
                                        ? 'Ручное изменение активно'
                                        : 'Статус получен из графика pattern',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: AppTheme.textPrimary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            if (refreshedHasOverride)
                              TextButton(
                                onPressed: clearOverride,
                                child: const Text('Сбросить'),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('Кто свободен', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      if (refreshedDayMatch.availableUsers.isEmpty)
                        Text(
                          'В этот день никто не свободен.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: refreshedDayMatch.availableUsers
                              .map(
                                (user) => Chip(
                                  label: Text(user.name),
                                  avatar: const Icon(Icons.person_rounded, size: 16),
                                  side: const BorderSide(color: AppTheme.border),
                                ),
                              )
                              .toList(),
                        ),
                      const SizedBox(height: 18),
                      Text('Группы', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      ...refreshedGroupStats.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.group.name,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                              Text(
                                '${item.match.availableCount}/${item.match.totalUsers}',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: AppTheme.primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('Изменить день', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: DayStatus.values
                            .map(
                              (status) => _StatusActionChip(
                                status: status,
                                selected: refreshedStatus == status,
                                onTap: () => applyOverride(status),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scopedUsers = _scopedUsers;
    final days = _daysForCalendar(_visibleMonth);
    final bestDay = _matchService.findBestDay(from: DateTime.now(), users: scopedUsers, days: 30);

    return Scaffold(
      body: Column(
        children: [
          PremiumTopBar(
            title: 'Календарь',
            subtitle: 'Поймай лучший день для встречи',
            onBack: () => Navigator.of(context).pop(_users),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GroupFilterChips(
                    groups: widget.groups,
                    selectedGroupId: _selectedGroupId,
                    onSelected: (groupId) {
                      setState(() {
                        _selectedGroupId = groupId;
                        _selectedDate = null;
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  BestDayCard(match: bestDay, groupName: _groupName(_selectedGroupId)),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(20),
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
                            _RoundIconButton(
                              icon: Icons.chevron_left_rounded,
                              onTap: () {
                                setState(() {
                                  _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
                                });
                              },
                            ),
                            Expanded(
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: Text(
                                    _monthLabel(_visibleMonth),
                                    key: ValueKey('${_visibleMonth.year}-${_visibleMonth.month}'),
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ),
                              ),
                            ),
                            _RoundIconButton(
                              icon: Icons.chevron_right_rounded,
                              onTap: () {
                                setState(() {
                                  _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const CalendarLegend(),
                        const SizedBox(height: 18),
                        Row(
                          children: const ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс']
                              .map(
                                (day) => Expanded(
                                  child: Center(
                                    child: Text(
                                      day,
                                      style: TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: days.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.9,
                          ),
                          itemBuilder: (context, index) {
                            final date = days[index];
                            final match = _matchService.evaluateDay(date: date, users: scopedUsers);
                            final currentUserStatus = _currentUser.statusForDate(date);
                            final hasOverride = _currentUser.hasOverrideOn(date);
                            final isSelected = _selectedDate != null &&
                                _selectedDate!.year == date.year &&
                                _selectedDate!.month == date.month &&
                                _selectedDate!.day == date.day;

                            return CalendarDayTile(
                              date: date,
                              isCurrentMonth: date.month == _visibleMonth.month,
                              isSelected: isSelected,
                              status: currentUserStatus,
                              hasOverride: hasOverride,
                              availableCount: match.availableCount,
                              totalCount: match.totalUsers,
                              onTap: () {
                                setState(() {
                                  _selectedDate = date;
                                });
                                _showDayBottomSheet(date);
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumTopBar extends StatelessWidget {
  const PremiumTopBar({
    required this.title,
    required this.subtitle,
    required this.onBack,
    super.key,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            _RoundIconButton(icon: Icons.arrow_back_ios_new_rounded, onTap: onBack, light: true),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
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

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.light = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: light ? Colors.white.withValues(alpha: 0.18) : AppTheme.background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: light ? Colors.white : AppTheme.textPrimary),
        ),
      ),
    );
  }
}

class _StatusActionChip extends StatelessWidget {
  const _StatusActionChip({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final DayStatus status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.statusColor(status),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppTheme.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status.emoji),
            const SizedBox(width: 8),
            Text(
              status.sheetLabel,
              style: TextStyle(
                color: AppTheme.statusAccent(status),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
