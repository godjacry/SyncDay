import 'day_status.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.pattern,
    required this.startDate,
    required this.friendIds,
    required this.groupIds,
    this.overrides = const {},
    this.fcmToken,
  });

  final String id;
  final String name;
  final String phone;
  final List<int> pattern;
  final DateTime startDate;
  final List<String> friendIds;
  final List<String> groupIds;
  final Map<String, int> overrides;
  final String? fcmToken;

  String dateKey(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final month = normalizedDate.month.toString().padLeft(2, '0');
    final day = normalizedDate.day.toString().padLeft(2, '0');
    return '${normalizedDate.year}-$month-$day';
  }

  bool hasOverrideOn(DateTime date) => overrides.containsKey(dateKey(date));

  DayStatus statusForDate(DateTime date) {
    final key = dateKey(date);
    final overrideCode = overrides[key];
    if (overrideCode != null) {
      return DayStatus.fromCode(overrideCode);
    }

    if (pattern.isEmpty) {
      return DayStatus.off;
    }

    final normalizedStartDate = DateTime(startDate.year, startDate.month, startDate.day);
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final dayOffset = normalizedDate.difference(normalizedStartDate).inDays;
    final normalizedOffset = dayOffset % pattern.length;
    final index = normalizedOffset < 0 ? normalizedOffset + pattern.length : normalizedOffset;
    return DayStatus.fromCode(pattern[index]);
  }

  bool isFreeOn(DateTime date) => statusForDate(date).isFree;

  AppUser copyWith({
    String? id,
    String? name,
    String? phone,
    List<int>? pattern,
    DateTime? startDate,
    List<String>? friendIds,
    List<String>? groupIds,
    Map<String, int>? overrides,
    String? fcmToken,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      pattern: pattern ?? this.pattern,
      startDate: startDate ?? this.startDate,
      friendIds: friendIds ?? this.friendIds,
      groupIds: groupIds ?? this.groupIds,
      overrides: overrides ?? this.overrides,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  AppUser withOverride({
    required DateTime date,
    required DayStatus status,
  }) {
    final updatedOverrides = Map<String, int>.from(overrides)..[dateKey(date)] = status.code;
    return copyWith(overrides: updatedOverrides);
  }

  AppUser clearOverride(DateTime date) {
    final updatedOverrides = Map<String, int>.from(overrides)..remove(dateKey(date));
    return copyWith(overrides: updatedOverrides);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'pattern': pattern,
      'startDate': startDate.toIso8601String(),
      'friends': friendIds,
      'groups': groupIds,
      'overrides': overrides,
      'fcmToken': fcmToken,
    };
  }

  /// Firestore structure for `/overrides/{userId}` where each field key is
  /// an ISO date like `2026-03-28` and the value is the shift code.
  Map<String, dynamic> toOverridesDocument() {
    return Map<String, dynamic>.from(overrides);
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      pattern: List<int>.from(map['pattern'] as List<dynamic>),
      startDate: DateTime.parse(map['startDate'] as String),
      friendIds: List<String>.from(map['friends'] as List<dynamic>),
      groupIds: List<String>.from(map['groups'] as List<dynamic>),
      overrides: map['overrides'] == null
          ? const {}
          : Map<String, int>.from((map['overrides'] as Map<dynamic, dynamic>).map(
              (key, value) => MapEntry(key as String, value as int),
            )),
      fcmToken: map['fcmToken'] as String?,
    );
  }
}
