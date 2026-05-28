class ChatGroup {
  final String groupId;
  final String name;
  final int colorIndex;
  final List<String> memberIds;
  final String createdBy;
  final DateTime createdAt;
  final String? lastMessage;
  final DateTime? lastMessageTime;

  ChatGroup({
    required this.groupId,
    required this.name,
    required this.colorIndex,
    required this.memberIds,
    required this.createdBy,
    required this.createdAt,
    this.lastMessage,
    this.lastMessageTime,
  });

  factory ChatGroup.fromMap(Map<String, dynamic> map, String groupId) {
    return ChatGroup(
      groupId: groupId,
      name: map['name'] as String,
      colorIndex: map['color_index'] as int,
      memberIds: List<String>.from(map['member_ids'] as List),
      createdBy: map['created_by'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      lastMessage: map['last_message'] as String?,
      lastMessageTime: map['last_message_time'] != null
          ? DateTime.parse(map['last_message_time'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'color_index': colorIndex,
      'member_ids': memberIds,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'last_message': lastMessage,
      'last_message_time': lastMessageTime?.toIso8601String(),
    };
  }

  ChatGroup copyWith({
    String? name,
    int? colorIndex,
    List<String>? memberIds,
    String? lastMessage,
    DateTime? lastMessageTime,
  }) {
    return ChatGroup(
      groupId: groupId,
      name: name ?? this.name,
      colorIndex: colorIndex ?? this.colorIndex,
      memberIds: memberIds ?? this.memberIds,
      createdBy: createdBy,
      createdAt: createdAt,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
    );
  }
}
