enum ConversationType { direct, group }

class Conversation {
  final String conversationId;
  final String? groupId;
  final String? groupName;
  final String? otherUserName;
  final String? otherUserAvatar;
  final List<String> participantIds;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final ConversationType type;

  Conversation({
    required this.conversationId,
    this.groupId,
    this.groupName,
    this.otherUserName,
    this.otherUserAvatar,
    required this.participantIds,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    required this.type,
  });

  factory Conversation.fromMap(Map<String, dynamic> map) {
    return Conversation(
      conversationId: map['conversation_id'] as String,
      groupId: map['group_id'] as String?,
      groupName: map['group_name'] as String?,
      otherUserName: map['other_user_name'] as String?,
      otherUserAvatar: map['other_user_avatar'] as String?,
      participantIds: List<String>.from(map['participant_ids'] as List),
      lastMessage: map['last_message'] as String?,
      lastMessageTime: map['last_message_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['last_message_time'] as int)
          : null,
      unreadCount: map['unread_count'] as int? ?? 0,
      type: ConversationType.values.firstWhere(
        (e) => e.name == (map['type'] as String),
        orElse: () => ConversationType.direct,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'conversation_id': conversationId,
      'group_id': groupId,
      'group_name': groupName,
      'other_user_name': otherUserName,
      'other_user_avatar': otherUserAvatar,
      'participant_ids': participantIds,
      'last_message': lastMessage,
      'last_message_time': lastMessageTime?.millisecondsSinceEpoch,
      'unread_count': unreadCount,
      'type': type.name,
    };
  }
}
