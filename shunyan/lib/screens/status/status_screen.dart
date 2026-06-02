import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contacts_provider.dart';
import '../../providers/status_provider.dart';
import '../../models/status_post.dart';

class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final contactsProvider = context.watch<ContactsProvider>();
    final statusProvider = context.watch<StatusProvider>();
    final userId = authProvider.currentUser?.id;

    if (userId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        contactsProvider.loadContacts(userId);
        final contactIds = contactsProvider.acceptedContacts
            .map((c) => c.contactId)
            .toList();
        statusProvider.loadPosts([userId, ...contactIds]);
      });
    }

    final posts = statusProvider.posts;

    return Column(
      children: [
        // Header with create button
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text(
                '状态',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => context.push('/status/create'),
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('发布'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.mossGreen,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: posts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle_outlined,
                          size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('暂无状态更新',
                          style: TextStyle(
                              color: Colors.grey.shade400, fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return _StatusCard(post: post);
                  },
                ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  final StatusPost post;
  const _StatusCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.mossGreen,
                child: Icon(Icons.person, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Text(context.read<StatusProvider>().getUserName(post.authorId),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
          if (post.text != null) ...[
            const SizedBox(height: 10),
            Text(post.text!, style: const TextStyle(fontSize: 15)),
          ],
          if (post.imageUrls.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: post.imageUrls.map((url) {
                  return Container(
                    width: 200,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Icon(Icons.image,
                          size: 48, color: Colors.grey.shade300),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  final userId = context.read<AuthProvider>().currentUser?.id;
                  if (userId != null) {
                    context.read<StatusProvider>().toggleLike(post.postId, userId);
                  }
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 18,
                      color: post.likedBy.isNotEmpty
                          ? AppColors.mossGreen
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text('${post.likedBy.length}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              GestureDetector(
                onTap: () => context.push('/status/${post.postId}'),
                child: const Row(
                  children: [
                    Icon(Icons.comment_outlined,
                        size: 18, color: AppColors.textSecondary),
                    SizedBox(width: 4),
                    Text('评论', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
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
