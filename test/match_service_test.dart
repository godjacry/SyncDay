import 'package:flutter_test/flutter_test.dart';
import 'package:sync_day/models/app_user.dart';
import 'package:sync_day/models/day_status.dart';
import 'package:sync_day/services/match_service.dart';

void main() {
  test('findBestDay treats off and recovery as free days', () {
    final service = const MatchService();
    final users = [
      AppUser(
        id: 'u1',
        name: 'Alex',
        phone: '+1',
        pattern: const [1, 2, 3, 0],
        startDate: DateTime(2026, 3, 20),
        friendIds: const [],
        groupIds: const [],
      ),
      AppUser(
        id: 'u2',
        name: 'Mia',
        phone: '+2',
        pattern: const [2, 3, 0, 1],
        startDate: DateTime(2026, 3, 20),
        friendIds: const [],
        groupIds: const [],
      ),
    ];

    final result = service.findBestDay(
      from: DateTime(2026, 3, 20),
      users: users,
      days: 4,
    );

    expect(result.date, DateTime(2026, 3, 22));
    expect(result.availableCount, 2);
    expect(result.isSuggestedMeeting, isTrue);
  });

  test('override takes precedence over pattern when resolving day status', () {
    final service = const MatchService();
    final user = AppUser(
      id: 'u1',
      name: 'Alex',
      phone: '+1',
      pattern: const [1, 2, 3, 0],
      startDate: DateTime(2026, 3, 20),
      friendIds: const [],
      groupIds: const [],
      overrides: const {'2026-03-20': 0},
    );

    final match = service.evaluateDay(
      date: DateTime(2026, 3, 20),
      users: [user],
    );

    expect(match.availableCount, 1);
    expect(match.statusesByUserId[user.id], DayStatus.off);
  });
}
