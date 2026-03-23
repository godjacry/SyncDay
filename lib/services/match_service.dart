import '../models/app_user.dart';
import '../models/day_status.dart';
import '../models/group.dart';

class DayMatch {
  const DayMatch({
    required this.date,
    required this.availableUsers,
    required this.totalUsers,
    required this.statusesByUserId,
  });

  final DateTime date;
  final List<AppUser> availableUsers;
  final int totalUsers;
  final Map<String, DayStatus> statusesByUserId;

  int get availableCount => availableUsers.length;
  double get availabilityRate => totalUsers == 0 ? 0 : availableCount / totalUsers;
  bool get isSuggestedMeeting => availabilityRate >= 0.7;
}

class MatchService {
  const MatchService();

  List<AppUser> usersForSelection({
    required List<AppUser> allUsers,
    required List<Group> groups,
    String? selectedGroupId,
  }) {
    if (selectedGroupId == null) {
      return allUsers;
    }

    final matchedGroups = groups.where((item) => item.id == selectedGroupId);
    if (matchedGroups.isEmpty) {
      return allUsers;
    }

    final group = matchedGroups.first;
    return allUsers.where((user) => group.memberIds.contains(user.id)).toList();
  }

  DayStatus statusForUser({
    required AppUser user,
    required DateTime date,
  }) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return user.statusForDate(normalizedDate);
  }

  DayMatch evaluateDay({
    required DateTime date,
    required List<AppUser> users,
  }) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final statusesByUserId = {
      for (final user in users) user.id: statusForUser(user: user, date: normalizedDate),
    };
    final availableUsers = users.where((user) => statusesByUserId[user.id]?.isFree ?? false).toList();

    return DayMatch(
      date: normalizedDate,
      availableUsers: availableUsers,
      totalUsers: users.length,
      statusesByUserId: statusesByUserId,
    );
  }

  List<DayMatch> upcomingMatches({
    required DateTime from,
    required List<AppUser> users,
    int days = 7,
  }) {
    return List<DayMatch>.generate(days, (index) {
      final date = DateTime(from.year, from.month, from.day + index);
      return evaluateDay(date: date, users: users);
    });
  }

  DayMatch findBestDay({
    required DateTime from,
    required List<AppUser> users,
    int days = 7,
  }) {
    if (users.isEmpty) {
      return DayMatch(
        date: DateTime(from.year, from.month, from.day),
        availableUsers: const [],
        totalUsers: 0,
        statusesByUserId: const {},
      );
    }

    final matches = upcomingMatches(from: from, users: users, days: days);
    matches.sort((first, second) {
      final byAvailability = second.availableCount.compareTo(first.availableCount);
      if (byAvailability != 0) {
        return byAvailability;
      }

      return first.date.compareTo(second.date);
    });

    return matches.first;
  }
}
