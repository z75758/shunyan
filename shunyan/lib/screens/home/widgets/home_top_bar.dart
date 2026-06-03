import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../config/app_colors.dart';

class HomeTopBar extends StatelessWidget {
  final String username;
  final VoidCallback onBubbleTap;
  final int requestCount;

  const HomeTopBar({
    super.key,
    required this.username,
    required this.onBubbleTap,
    this.requestCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mossGreen,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBubbleTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                if (requestCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      child: Text(
                        requestCount > 99 ? '99+' : '$requestCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                username.isEmpty ? '瞬言' : '$username的聊天',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 22),
            ),
            color: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            offset: const Offset(0, 48),
            onSelected: (value) {
              switch (value) {
                case 'group':
                  context.push('/group/create');
                  break;
                case 'friend':
                  context.push('/contacts/add');
                  break;
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'group',
                child: Row(
                  children: [
                    Icon(Icons.create_new_folder,
                        color: AppColors.mossGreen, size: 20),
                    SizedBox(width: 12),
                    Text('添加聊天分组'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'friend',
                child: Row(
                  children: [
                    Icon(Icons.person_add,
                        color: AppColors.mossGreen, size: 20),
                    SizedBox(width: 12),
                    Text('添加好友'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
