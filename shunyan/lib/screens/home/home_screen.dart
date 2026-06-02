import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contacts_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import 'widgets/home_top_bar.dart';

class HomeScreen extends StatelessWidget {
  final Widget child;
  const HomeScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final username = authProvider.appUser?.username ?? '';

    final location = GoRouterState.of(context).matchedLocation;
    int currentIndex;
    if (location.startsWith('/home/contacts')) {
      currentIndex = 1;
    } else if (location.startsWith('/home/status')) {
      currentIndex = 2;
    } else if (location.startsWith('/home/me')) {
      currentIndex = 3;
    } else {
      currentIndex = 0;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (currentIndex == 0)
              HomeTopBar(
                username: username,
                onBubbleTap: () => _showUngroupedChats(context),
              ),
            Expanded(child: child),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentIndex,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home/chat');
              break;
            case 1:
              context.go('/home/contacts');
              break;
            case 2:
              context.go('/home/status');
              break;
            case 3:
              context.go('/home/me');
              break;
          }
        },
      ),
    );
  }

  void _showUngroupedChats(BuildContext context) {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      context.read<ContactsProvider>().loadIncomingRequests(userId);
    }
    final requests = context.read<ContactsProvider>().incomingRequests;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SafeArea(
              child: Column(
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
                  const SizedBox(height: 16),
                  const Text(
                    '未分组的聊天',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  if (requests.isNotEmpty) ...[
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.mossGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_add,
                              color: AppColors.mossGreen, size: 20),
                          const SizedBox(width: 8),
                          Text('${requests.length} 条好友申请',
                              style: const TextStyle(color: AppColors.mossGreen)),
                        ],
                      ),
                    ),
                    const Divider(height: 24),
                  ],
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              const SizedBox(height: 40),
                              Icon(Icons.chat_bubble_outline,
                                  size: 48, color: Colors.grey.shade300),
                              const SizedBox(height: 12),
                              Text(
                                '暂无未分组的聊天',
                                style: TextStyle(color: Colors.grey.shade400),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
