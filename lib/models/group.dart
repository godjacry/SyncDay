class Group {
  const Group({
    required this.id,
    required this.name,
    required this.memberIds,
    required this.createdBy,
  });

  final String id;
  final String name;
  final List<String> memberIds;
  final String createdBy;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'members': memberIds,
      'createdBy': createdBy,
    };
  }

  factory Group.fromMap(Map<String, dynamic> map) {
    return Group(
      id: map['id'] as String,
      name: map['name'] as String,
      memberIds: List<String>.from(map['members'] as List<dynamic>),
      createdBy: map['createdBy'] as String,
    );
  }
}
