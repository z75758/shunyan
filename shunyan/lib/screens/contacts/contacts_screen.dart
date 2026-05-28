import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../models/contact.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contacts_provider.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final contactsProvider = context.watch<ContactsProvider>();
    final userId = authProvider.currentUser?.id;

    if (userId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        contactsProvider.loadContacts(userId);
        contactsProvider.loadIncomingRequests(userId);
      });
    }

    final contacts = contactsProvider.acceptedContacts;
    final requests = contactsProvider.incomingRequests;

    // Sort contacts alphabetically by contactId
    contacts.sort((a, b) => a.contactId.compareTo(b.contactId));

    return Column(
      children: [
        // Friend Requests
        if (requests.isNotEmpty) ...[
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: GestureDetector(
              onTap: () {
                // Show friend requests
              },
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
        // Add Contact Button
        Container(
          color: Colors.white,
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mossGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.person_add_alt,
                  color: AppColors.mossGreen, size: 20),
            ),
            title: const Text('添加联系人'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () => context.push('/contacts/add'),
          ),
        ),
        const Divider(height: 1),
        // Contacts List
        Expanded(
          child: ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.mossGreen,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(contact.alias ?? contact.contactId),
                onTap: () => context.push('/contacts/${contact.contactId}'),
              );
            },
          ),
        ),
      ],
    );
  }
}
