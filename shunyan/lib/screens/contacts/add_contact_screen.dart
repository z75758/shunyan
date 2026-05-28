import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contacts_provider.dart';
import '../../models/user.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _searchController = TextEditingController();
  AppUser? _foundUser;
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);

    // Try by phone first
    AppUser? user;
    if (query.startsWith('+') || RegExp(r'^\d+$').hasMatch(query)) {
      final phone = query.startsWith('+') ? query : '+86$query';
      user = await context.read<ContactsProvider>().findUserByPhone(phone);
    }
    // Then by username
    if (user == null) {
      final results = await context.read<ContactsProvider>().searchUsers(query);
      if (results.isNotEmpty) user = results.first;
    }

    if (mounted) {
      setState(() {
        _foundUser = user;
        _isSearching = false;
      });
    }
  }

  Future<void> _addFriend() async {
    if (_foundUser == null) return;
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id;
    if (userId == null) return;

    await context.read<ContactsProvider>().sendFriendRequest(
          fromUid: userId,
          toUid: _foundUser!.uid,
          message: '你好，我想加你为好友',
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('好友请求已发送')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('添加联系人'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Search bar
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: '输入手机号或用户名搜索',
                        prefixIcon:
                            Icon(Icons.search, color: AppColors.mossGreen),
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSearching ? null : _search,
                    child: const Text('搜索'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Quick actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _QuickAction(
                    icon: Icons.qr_code_scanner,
                    label: '扫一扫',
                    onTap: () => context.push('/contacts/qr-scan'),
                  ),
                  _QuickAction(
                    icon: Icons.qr_code,
                    label: '我的二维码',
                    onTap: () => context.push('/contacts/my-qr'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Search results
              if (_isSearching)
                const CircularProgressIndicator(color: AppColors.mossGreen)
              else if (_foundUser != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppColors.mossGreen,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _foundUser!.username,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _addFriend,
                        child: const Text('添加'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.mossGreen, size: 32),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
