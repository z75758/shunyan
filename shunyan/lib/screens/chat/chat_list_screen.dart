import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/chat_group.dart';
import '../../models/conversation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/groups_provider.dart';
import '../../providers/chat_provider.dart';
import '../home/widgets/group_card.dart';
import '../home/widgets/group_context_menu.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        context.read<GroupsProvider>().loadGroups(userId);
        _started = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final groupsProvider = context.watch<GroupsProvider>();
    final chatProvider = context.watch<ChatProvider>();

    final groups = groupsProvider.groups;
    final conversations = chatProvider.conversations;

    return ListView(
      children: [
        // Group Cards Section
        if (groups.isNotEmpty) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildGroupGrid(context, groups),
          ),
        ],
        const SizedBox(height: 8),
        // Conversations Section
        if (conversations.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              '最近聊天',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ...conversations.map((conv) => _buildConversationTile(context, conv)),
        ],
        if (groups.isEmpty && conversations.isEmpty)
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chat_bubble_outline,
                      size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    '暂无聊天',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '点击右上角 + 创建聊天分组',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildGroupGrid(BuildContext context, List<ChatGroup> groups) {
    final displayGroups = groups.length > 6 ? groups.sublist(0, 6) : groups;
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 48) / 3; // 3 columns with padding
    final cardHeight = cardWidth * 0.85;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: displayGroups.map((group) {
        return SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: GroupCard(
            group: group,
            onTap: () {
              context.push('/group/${group.groupId}');
            },
            onLongPress: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                builder: (_) => GroupContextMenu(group: group),
              );
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildConversationTile(BuildContext context, Conversation conv) {
    final title = conv.type == ConversationType.group
        ? (conv.groupName ?? '群聊')
        : (conv.otherUserName ?? '用户');

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.mossGreen,
        backgroundImage: conv.otherUserAvatar != null
            ? NetworkImage(conv.otherUserAvatar!)
            : null,
        child: conv.otherUserAvatar == null
            ? Text(title[0].toUpperCase(),
                style: const TextStyle(color: Colors.white))
            : null,
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        conv.lastMessage ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (conv.lastMessageTime != null)
            Text(
              _formatTime(conv.lastMessageTime!),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          if (conv.unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: const BoxDecoration(
                color: AppColors.mossGreen,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${conv.unreadCount}',
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
        ],
      ),
      onTap: () {
        final id = conv.conversationId;
        final type = conv.type == ConversationType.group ? 'group' : 'direct';
        context.push('/chat/$id?type=$type&name=${Uri.encodeComponent(title)}');
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}分钟前';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}小时前';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    }
    return '${time.month}/${time.day}';
  }
}
