import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/contact.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contacts_provider.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final contactsProvider = context.watch<ContactsProvider>();

    final contacts = contactsProvider.acceptedContacts;
    final requests = contactsProvider.incomingRequests;

    contacts.sort((a, b) {
      final nameA = a.alias ?? contactsProvider.getUserName(a.contactId);
      final nameB = b.alias ?? contactsProvider.getUserName(b.contactId);
      return nameA.compareTo(nameB);
    });

    final grouped = _groupByLetter(contacts, contactsProvider);

    return Column(
      children: [
        // AppBar row
        Container(
          color: AppColors.mossGreen,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Expanded(
                child: Center(
                  child: Text(
                    '联系人',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => context.push('/contacts/add'),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ),
        // Friend requests
        if (requests.isNotEmpty) ...[
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: GestureDetector(
              onTap: () => _showFriendRequests(),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.mossGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.person_add,
                        color: AppColors.mossGreen, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '新的朋友 (${requests.length})',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
        ],
        // Contacts list with letter sections
        Expanded(
          child: ListView.builder(
            itemCount: grouped.entries.length,
            itemBuilder: (context, index) {
              final entry = grouped.entries.elementAt(index);
              return _ContactSection(
                letter: entry.key,
                contacts: entry.value,
              );
            },
          ),
        ),
      ],
    );
  }

  void _showFriendRequests() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final requestsProvider = context.watch<ContactsProvider>();
        final requests = requestsProvider.incomingRequests;
        final userId = context.read<AuthProvider>().currentUser?.id ?? '';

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
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('好友申请',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  if (requests.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Text('暂无好友申请',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: requests.length,
                        itemBuilder: (context, index) {
                          final req = requests[index];
                          final userName = context.read<ContactsProvider>().getUserName(req.fromUid);
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.mossGreen,
                              child: Text(userName[0].toUpperCase(),
                                  style: const TextStyle(color: Colors.white)),
                            ),
                            title: Text(userName),
                            subtitle: req.message != null
                                ? Text(req.message!)
                                : const Text('请求添加你为好友',
                                    style: TextStyle(fontSize: 13)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () async {
                                    await context.read<ContactsProvider>().acceptFriendRequest(
                                      req.requestId, req, userId,
                                    );
                                  },
                                  child: const Text('接受',
                                      style: TextStyle(color: AppColors.mossGreen)),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    await context.read<ContactsProvider>().rejectFriendRequest(
                                      req.requestId,
                                    );
                                  },
                                  child: const Text('拒绝',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                        },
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

  Map<String, List<Contact>> _groupByLetter(List<Contact> contacts, ContactsProvider provider) {
    final map = <String, List<Contact>>{};
    for (final contact in contacts) {
      final name = contact.alias ?? provider.getUserName(contact.contactId);
      final letter = name.isNotEmpty ? name[0].toUpperCase() : '#';
      if (!RegExp(r'[A-Z]').hasMatch(letter)) {
        map.putIfAbsent('#', () => []).add(contact);
      } else {
        map.putIfAbsent(letter, () => []).add(contact);
      }
    }
    return map;
  }
}

class _ContactSection extends StatelessWidget {
  final String letter;
  final List<Contact> contacts;

  const _ContactSection({required this.letter, required this.contacts});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          color: AppColors.background,
          child: Text(
            letter,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        ...contacts.map((contact) {
          final provider = context.read<ContactsProvider>();
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.mossGreen,
              child: Text(
                (contact.alias ?? provider.getUserName(contact.contactId))[0].toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(contact.alias ?? provider.getUserName(contact.contactId)),
            onTap: () => context.push('/contacts/${contact.contactId}'),
          );
        }),
      ],
    );
  }
}
