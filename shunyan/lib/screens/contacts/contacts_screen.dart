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

    contacts.sort((a, b) => (a.alias ?? a.contactId).compareTo(a.alias ?? b.contactId));

    final grouped = _groupByLetter(contacts);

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
              onTap: () {},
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

  Map<String, List<Contact>> _groupByLetter(List<Contact> contacts) {
    final map = <String, List<Contact>>{};
    for (final contact in contacts) {
      final name = contact.alias ?? contact.contactId;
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
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.mossGreen,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(contact.alias ?? contact.contactId),
            onTap: () => context.push('/contacts/${contact.contactId}'),
          );
        }),
      ],
    );
  }
}
