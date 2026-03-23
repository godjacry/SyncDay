import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/demo_data.dart';
import '../../models/app_user.dart';
import '../../models/event.dart';
import '../../models/group.dart';
import '../../services/match_service.dart';
import '../../widgets/best_day_card.dart';
import '../../widgets/calendar_preview_card.dart';
import '../../widgets/group_filter_chips.dart';
import '../../widgets/meeting_card.dart';
import '../../widgets/premium_header.dart';
import '../calendar/calendar_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MatchService _matchService = const MatchService();
  String? _selectedGroupId;
  late List<AppUser> _users;

  List<Group> get _groups => DemoData.groups;
  List<Event> get _events => DemoData.upcomingEvents;

  @override
  void initState() {
    super.initState();
    _users = List<AppUser>.from(DemoData.users);
  }

  List<AppUser> _participantsForEvent(Event event) {
    return _users.where((user) => event.participantIds.contains(user.id)).toList();
  }

  String _groupName(String? groupId) {
    if (groupId == null) {
      return 'Все группы';
    }

    return _groups.firstWhere((group) => group.id == groupId).name;
  }

  String _eventDateLabel(DateTime date) {
    const months = ['янв', 'фев', 'мар', 'апр', 'май', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];
    return '${date.day} ${months[date.month - 1]} • 19:00';
  }

  @override
  Widget build(BuildContext context) {
    final scopedUsers = _matchService.usersForSelection(
      allUsers: _users,
      groups: _groups,
      selectedGroupId: _selectedGroupId,
    );
    final bestDay = _matchService.findBestDay(from: DateTime.now(), users: scopedUsers, days: 14);
    final previewMatches = _matchService.upcomingMatches(from: DateTime.now(), users: scopedUsers, days: 7);
    final filteredEvents = _selectedGroupId == null
        ? _events
        : _events.where((event) => event.groupId == _selectedGroupId).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Создание встречи будет следующим шагом.')),
          );
        },
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: Column(
        children: [
          PremiumHeader(
            title: 'SyncDay',
            subtitle: 'Найди лучший день и собери всех за пару секунд',
            trailing: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      [
                        Text('Твои группы', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 14),
                        GroupFilterChips(
                          groups: _groups,
                          selectedGroupId: _selectedGroupId,
                          onSelected: (groupId) {
                            setState(() {
                              _selectedGroupId = groupId;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          child: BestDayCard(
                            key: ValueKey<String?>(_selectedGroupId),
                            match: bestDay,
                            groupName: _groupName(_selectedGroupId),
                          ),
                        ),
                        const SizedBox(height: 20),
                        CalendarPreviewCard(
                          matches: previewMatches,
                          onOpen: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CalendarScreen(
                                  users: _users,
                                  groups: _groups,
                                  currentUserId: DemoData.currentUserId,
                                  initialGroupId: _selectedGroupId,
                                  onUsersChanged: (users) {
                                    setState(() {
                                      _users = users;
                                    });
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Ближайшие встречи',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: const Text('Все'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...filteredEvents.map(
                          (event) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: MeetingCard(
                              title: event.groupId == 'g1' ? 'Пятничный ужин' : 'Кофе и идеи',
                              dateLabel: _eventDateLabel(event.date),
                              groupLabel: _groupName(event.groupId),
                              participants: _participantsForEvent(event),
                            ),
                          ),
                        ),
                        if (filteredEvents.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Text(
                              'Для этой группы пока нет запланированных встреч. Нажми + чтобы предложить новую.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
