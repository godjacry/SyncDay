class EventMessage {
  const EventMessage({
    required this.senderId,
    required this.text,
    required this.sentAt,
  });

  final String senderId;
  final String text;
  final DateTime sentAt;

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'sentAt': sentAt.toIso8601String(),
    };
  }

  factory EventMessage.fromMap(Map<String, dynamic> map) {
    return EventMessage(
      senderId: map['senderId'] as String,
      text: map['text'] as String,
      sentAt: DateTime.parse(map['sentAt'] as String),
    );
  }
}

class Event {
  const Event({
    required this.id,
    required this.groupId,
    required this.date,
    required this.participantIds,
    required this.messages,
  });

  final String id;
  final String groupId;
  final DateTime date;
  final List<String> participantIds;
  final List<EventMessage> messages;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'date': date.toIso8601String(),
      'participants': participantIds,
      'messages': messages.map((message) => message.toMap()).toList(),
    };
  }

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'] as String,
      groupId: map['groupId'] as String,
      date: DateTime.parse(map['date'] as String),
      participantIds: List<String>.from(map['participants'] as List<dynamic>),
      messages: (map['messages'] as List<dynamic>)
          .map((message) => EventMessage.fromMap(message as Map<String, dynamic>))
          .toList(),
    );
  }
}
