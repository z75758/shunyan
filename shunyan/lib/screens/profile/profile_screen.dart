import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.appUser;

    return ListView(
      children: [
        const SizedBox(height: 32),
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.mossGreen,
                backgroundImage: user?.avatarUrl != null
                    ? NetworkImage(user!.avatarUrl!)
                    : null,
                child: user?.avatarUrl == null
                    ? const Icon(Icons.person, color: Colors.white, size: 40)
                    : null,
              ),
              const SizedBox(height: 12),
              Text(user?.username ?? '未设置',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w600)),
              if (user?.account != null) ...[
                const SizedBox(height: 4),
                Text('账号: ${user!.account}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textSecondary)),
              ],
              if (user?.bio != null && user!.bio!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(user.bio!,
                    style: const TextStyle(color: AppColors.textSecondary)),
              ],
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => context.push('/profile/edit'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.mossGreen,
                  side: const BorderSide(color: AppColors.mossGreen),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('编辑资料'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _SettingsTile(
                icon: Icons.settings,
                title: '设置',
                onTap: () => context.push('/settings'),
              ),
              const Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.info_outline,
                title: '关于',
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _SettingsTile(
            icon: Icons.logout,
            title: '退出登录',
            color: Colors.red,
            onTap: () async {
              await authProvider.signOut();
              if (context.mounted) context.go('/auth');
            },
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? color;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.mossGreen, size: 22),
      title: Text(title, style: TextStyle(color: color ?? AppColors.textPrimary)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
