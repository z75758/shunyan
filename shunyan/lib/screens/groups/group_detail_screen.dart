import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/conversation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/groups_provider.dart';

class GroupDetailScreen extends StatelessWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    final groupsProvider = context.watch<GroupsProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final authProvider = context.watch<AuthProvider>();
    final userId = authProvider.currentUser?.id ?? '';

    final group = groupsProvider.getGroupById(groupId);

    if (userId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        chatProvider.loadConversations(userId);
      });
    }

    final conversations = chatProvider.conversations
        .where((c) => c.groupId == groupId)
        .toList();

    final bgColor = group != null &&
            group.colorIndex >= 0 &&
            group.colorIndex < AppColors.macaronColors.length
        ? AppColors.macaronColors[group.colorIndex]
        : AppColors.mossGreen;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(group?.name ?? '分组'),
      ),
      body: Column(
        children: [
          // Group header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            color: bgColor,
            child: Column(
              children: [
                Text(
                  group?.name ?? '',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (group?.memberIds != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${group!.memberIds.length} 位成员',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Conversations list
          Expanded(
            child: conversations.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 48, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text('暂无聊天',
                            style: TextStyle(
                                color: Colors.grey.shade400, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('点击右上角 + 发起聊天',
                            style: TextStyle(
                                color: Colors.grey.shade400, fontSize: 13)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: conversations.length,
                    itemBuilder: (context, index) {
                      final conv = conversations[index];
                      return _buildConversationTile(context, conv);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.mossGreen,
        onPressed: () => _startChat(context, userId),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildConversationTile(BuildContext context, Conversation conv) {
    final title = conv.type == ConversationType.group
        ? (conv.groupName ?? '群聊')
        : (conv.otherUserName ?? '用户');

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.mossGreen,
        child: Text(
          title[0].toUpperCase(),
          style: const TextStyle(color: Colors.white),
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        conv.lastMessage ?? '暂无消息',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: conv.unreadCount > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: const BoxDecoration(
                color: AppColors.mossGreen,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${conv.unreadCount}',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            )
          : null,
      onTap: () {
        final type =
            conv.type == ConversationType.group ? 'group' : 'direct';
        context.push(
          '/chat/${conv.conversationId}?type=$type&name=${Uri.encodeComponent(title)}',
        );
      },
    );
  }

  void _startChat(BuildContext context, String userId) {
    final groupsProvider = context.read<GroupsProvider>();
    final group = groupsProvider.getGroupById(groupId);
    if (group == null || group.memberIds.isEmpty) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              const Text('发起聊天',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              // Start group chat with all members
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.mossGreen,
                  child: Icon(Icons.group, color: Colors.white, size: 20),
                ),
                title: const Text('群聊'),
                subtitle: Text('${group.memberIds.length} 位成员'),
                onTap: () {
                  Navigator.pop(ctx);
                  final convId = groupId;
                  context.push(
                    '/chat/$convId?type=group&name=${Uri.encodeComponent(group.name)}',
                  );
                },
              ),
              const Divider(),
              // Individual chats with each member
              ...group.memberIds
                  .where((id) => id != userId)
                  .map((memberId) {
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.mossGreen,
                    child: Icon(Icons.person, color: Colors.white, size: 20),
                  ),
                  title: Text(memberId),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final sorted = [userId, memberId]..sort();
                    final convId = '${sorted[0]}_${sorted[1]}';
                    context.push(
                      '/chat/$convId?type=direct&name=$memberId',
                    );
                  },
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
