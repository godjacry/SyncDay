class SyncDayFirestoreSchema {
  const SyncDayFirestoreSchema._();

  static const String users = 'users';
  static const String groups = 'groups';
  static const String events = 'events';
  static const String friendRequests = 'friend_requests';
  static const String overrides = 'overrides';

  static String overrideDocumentPath(String userId) => '$overrides/$userId';
}
