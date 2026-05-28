import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../models/message.dart';
import '../../models/conversation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import 'widgets/message_bubble.dart';
import 'widgets/chat_input_bar.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String type; // 'direct' or 'group'
  final String name;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.type,
    required this.name,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();
  final _messageController = TextEditingController();
  String? _otherUserId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatProvider = context.read<ChatProvider>();
      chatProvider.loadMessages(widget.conversationId);

      // Mark as read
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        chatProvider.markAsRead(userId, widget.conversationId);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final userId = authProvider.currentUser?.id;
    if (userId == null) return;
    final username = authProvider.appUser?.username ?? '';

    final isGroup = widget.type == 'group';
    final convType = isGroup ? ConversationType.group : ConversationType.direct;

    // Build participant list
    final participants = _getParticipants(userId);

    chatProvider.sendTextMessage(
      conversationId: widget.conversationId,
      senderId: userId,
      text: text,
      participantIds: participants,
      convType: convType,
      groupName: isGroup ? widget.name : null,
      otherUserName: isGroup ? null : username,
    );

    _messageController.clear();
    _scrollToBottom();
  }

  List<String> _getParticipants(String userId) {
    // For direct chat, conversationId is sorted pair
    if (widget.type == 'direct') {
      final parts = widget.conversationId.split('_');
      return parts;
    }
    // For group, get from provider
    // Simplified: just include self
    return [userId];
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final currentUserId = authProvider.currentUser?.id ?? '';
    final messages = chatProvider.messages;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.name),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Text('暂无消息',
                        style: TextStyle(color: AppColors.textSecondary)),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isMine = message.senderId == currentUserId;
                      return MessageBubble(
                        message: message,
                        isMine: isMine,
                      );
                    },
                  ),
          ),
          ChatInputBar(
            controller: _messageController,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }
}
