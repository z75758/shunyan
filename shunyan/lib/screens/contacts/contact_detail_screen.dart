import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contacts_provider.dart';
import '../../services/db_service.dart';

class ContactDetailScreen extends StatelessWidget {
  final String contactId;
  const ContactDetailScreen({super.key, required this.contactId});

  @override
  Widget build(BuildContext context) {
    final userName = context.watch<ContactsProvider>().getUserName(contactId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('联系人详情')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),
            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.mossGreen,
              child: Text(userName[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 24)),
            ),
            const SizedBox(height: 16),
            Text(userName,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 32),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ActionButton(
                    icon: Icons.chat_bubble_outline,
                    label: '发消息',
                    onTap: () {
                      final currentUid = context.read<AuthProvider>().currentUser?.id;
                      if (currentUid == null) return;
                      final convId = DbService.directConversationId(currentUid, contactId);
                      context.push('/chat/$convId?type=direct&name=${Uri.encodeComponent(userName)}');
                    },
                  ),
                  _ActionButton(
                    icon: Icons.delete_outline,
                    label: '删除',
                    color: Colors.red,
                    onTap: () async {
                      final currentUid = context.read<AuthProvider>().currentUser?.id;
                      if (currentUid == null) return;
                      await context.read<ContactsProvider>().removeContact(currentUid, contactId);
                      if (context.mounted) context.pop();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color ?? AppColors.mossGreen, size: 28),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: color ?? AppColors.textPrimary, fontSize: 13)),
        ],
      ),
    );
  }
}
