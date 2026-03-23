import '../models/app_user.dart';
import '../models/event.dart';
import '../models/group.dart';

class DemoData {
  const DemoData._();

  static const String currentUserId = 'u1';

  static final List<Group> groups = [
    const Group(
      id: 'g1',
      name: 'Пацаны',
      memberIds: ['u1', 'u2', 'u3', 'u4', 'u6'],
      createdBy: 'u1',
    ),
    const Group(
      id: 'g2',
      name: 'Подруги',
      memberIds: ['u2', 'u4', 'u5'],
      createdBy: 'u2',
    ),
    const Group(
      id: 'g3',
      name: 'Design Crew',
      memberIds: ['u1', 'u3', 'u5', 'u6'],
      createdBy: 'u5',
    ),
  ];

  static final List<AppUser> users = [
    AppUser(
      id: 'u1',
      name: 'Alex',
      phone: '+10000000001',
      pattern: const [1, 2, 3, 0],
      startDate: DateTime(2026, 3, 20),
      friendIds: const ['u2', 'u3', 'u4', 'u5'],
      groupIds: const ['g1', 'g3'],
      overrides: const {'2026-03-28': 0},
    ),
    AppUser(
      id: 'u2',
      name: 'Mia',
      phone: '+10000000002',
      pattern: const [1, 1, 2, 3, 0],
      startDate: DateTime(2026, 3, 21),
      friendIds: const ['u1', 'u4', 'u5'],
      groupIds: const ['g1', 'g2'],
    ),
    AppUser(
      id: 'u3',
      name: 'Noah',
      phone: '+10000000003',
      pattern: const [2, 3, 0, 1],
      startDate: DateTime(2026, 3, 18),
      friendIds: const ['u1', 'u6'],
      groupIds: const ['g1', 'g3'],
    ),
    AppUser(
      id: 'u4',
      name: 'Sofi',
      phone: '+10000000004',
      pattern: const [1, 2, 0, 3],
      startDate: DateTime(2026, 3, 19),
      friendIds: const ['u1', 'u2', 'u5'],
      groupIds: const ['g1', 'g2'],
    ),
    AppUser(
      id: 'u5',
      name: 'Lina',
      phone: '+10000000005',
      pattern: const [2, 3, 0, 1],
      startDate: DateTime(2026, 3, 22),
      friendIds: const ['u2', 'u4'],
      groupIds: const ['g2', 'g3'],
    ),
    AppUser(
      id: 'u6',
      name: 'Mark',
      phone: '+10000000006',
      pattern: const [3, 0, 1, 2],
      startDate: DateTime(2026, 3, 17),
      friendIds: const ['u1', 'u3'],
      groupIds: const ['g1', 'g3'],
    ),
  ];

  static final List<Event> upcomingEvents = [
    Event(
      id: 'e1',
      groupId: 'g1',
      date: DateTime(2026, 3, 26),
      participantIds: const ['u1', 'u2', 'u4'],
      messages: [
        EventMessage(
          senderId: 'u1',
          text: 'Let\'s lock this in.',
          sentAt: DateTime(2026, 3, 23, 10),
        ),
      ],
    ),
    Event(
      id: 'e2',
      groupId: 'g3',
      date: DateTime(2026, 3, 28),
      participantIds: const ['u1', 'u3', 'u5'],
      messages: [
        EventMessage(
          senderId: 'u5',
          text: 'Coffee + planning?',
          sentAt: DateTime(2026, 3, 23, 14, 30),
        ),
      ],
    ),
  ];
}
