import 'package:flutter/material.dart';
import '../models/message.dart';
import '../models/conversation.dart';
import '../services/db_service.dart';

class ChatProvider extends ChangeNotifier {
  final DbService _db;
  List<Message> _messages = [];
  List<Conversation> _conversations = [];
  bool _isLoading = false;

  ChatProvider(this._db);

  List<Message> get messages => _messages;
  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;

  void loadConversations(String userId) {
    _db.conversationsStream(userId).listen((convs) { _conversations = convs; notifyListeners(); });
  }

  void loadMessages(String conversationId) {
    _db.messagesStream(conversationId).listen((msgs) { _messages = msgs; notifyListeners(); });
  }

  Future<void> sendTextMessage({required String conversationId, required String senderId, required String text, required List<String> participantIds, required ConversationType convType, String? groupName, String? otherUserName, String? otherUserAvatar}) async {
    final msg = Message(messageId: '', conversationId: conversationId, senderId: senderId, text: text, type: MessageType.text, timestamp: DateTime.now());
    await _db.sendMessage(msg);
    final now = DateTime.now();
    for (final uid in participantIds) {
      await _db.upsertConversation(uid, Conversation(
        conversationId: conversationId,
        groupId: convType == ConversationType.group ? conversationId : null,
        groupName: groupName,
        otherUserName: convType == ConversationType.direct ? otherUserName : null,
        otherUserAvatar: convType == ConversationType.direct ? otherUserAvatar : null,
        participantIds: participantIds, lastMessage: text, lastMessageTime: now,
        unreadCount: uid == senderId ? 0 : 1, type: convType,
      ));
    }
  }

  Future<void> sendImageMessage({required String conversationId, required String senderId, required String imageUrl, required List<String> participantIds, required ConversationType convType, String? groupName, String? otherUserName, String? otherUserAvatar}) async {
    final msg = Message(messageId: '', conversationId: conversationId, senderId: senderId, imageUrl: imageUrl, type: MessageType.image, timestamp: DateTime.now());
    await _db.sendMessage(msg);
  }

  Future<void> markAsRead(String userId, String conversationId) async => _db.clearUnreadCount(userId, conversationId);
  void clearMessages() { _messages = []; notifyListeners(); }
}
