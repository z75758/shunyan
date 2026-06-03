import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contacts_provider.dart';
import '../../providers/groups_provider.dart';
import '../../models/user.dart';

class CreateGroupMembersScreen extends StatefulWidget {
  final String groupName;
  final int colorIndex;
  const CreateGroupMembersScreen({
    super.key,
    required this.groupName,
    required this.colorIndex,
  });

  @override
  State<CreateGroupMembersScreen> createState() => _CreateGroupMembersScreenState();
}

class _CreateGroupMembersScreenState extends State<CreateGroupMembersScreen> {
  final _searchController = TextEditingController();
  final _selectedIds = <String>{};
  List<AppUser> _searchResults = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    final results = await context.read<ContactsProvider>().searchUsers(query.trim());
    if (mounted) {
      setState(() => _searchResults = results);
    }
  }

  Widget _buildContactList(List contacts) {
    final isSearching = _searchController.text.isNotEmpty;
    if (isSearching) {
      return ListView(
        children: _searchResults.map((user) {
          final isSelected = _selectedIds.contains(user.uid);
          return CheckboxListTile(
            value: isSelected,
            onChanged: (val) {
              setState(() {
                if (val == true) {
                  _selectedIds.add(user.uid);
                } else {
                  _selectedIds.remove(user.uid);
                }
              });
            },
            title: Text(user.username),
            subtitle: Text('账号: ${user.account}'),
            activeColor: AppColors.mossGreen,
          );
        }).toList(),
      );
    }
    // Show all contacts when not searching
    final contactsProvider = context.read<ContactsProvider>();
    return ListView(
      children: contacts.map((contact) {
        final name = contactsProvider.getUserName(contact.contactId);
        final isSelected = _selectedIds.contains(contact.contactId);
        return CheckboxListTile(
          value: isSelected,
          onChanged: (val) {
            setState(() {
              if (val == true) {
                _selectedIds.add(contact.contactId);
              } else {
                _selectedIds.remove(contact.contactId);
              }
            });
          },
          title: Text(name),
          activeColor: AppColors.mossGreen,
        );
      }).toList(),
    );
  }

  Future<void> _createGroup() async {
    final authProvider = context.read<AuthProvider>();
    final groupsProvider = context.read<GroupsProvider>();
    final userId = authProvider.currentUser?.id;
    if (userId == null) return;

    await groupsProvider.createGroup(
      name: widget.groupName,
      colorIndex: widget.colorIndex,
      createdBy: userId,
      memberIds: _selectedIds.toList(),
    );

    if (mounted) {
      context.go('/home/chat');
    }
  }

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<ContactsProvider>().acceptedContacts;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('选择联系人'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Text(
              '第 3 步：添加成员',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: '搜索联系人',
                  prefixIcon: Icon(Icons.search, color: AppColors.mossGreen),
                ),
                onChanged: _search,
              ),
            ),
            const SizedBox(height: 8),
            if (_selectedIds.isNotEmpty)
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _selectedIds.map((id) {
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.mossGreen.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('已选', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => setState(() => _selectedIds.remove(id)),
                            child: const Icon(Icons.close, size: 16),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            Expanded(
              child: _buildContactList(contacts),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createGroup,
                  child: const Text('完成创建'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
