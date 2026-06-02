import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/setup_profile_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/chat/chat_list_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/contacts/contacts_screen.dart';
import '../screens/contacts/add_contact_screen.dart';
import '../screens/contacts/contact_detail_screen.dart';
import '../screens/contacts/qr_scan_screen.dart';
import '../screens/contacts/qr_code_screen.dart';
import '../screens/status/status_screen.dart';
import '../screens/status/create_status_screen.dart';
import '../screens/status/status_detail_screen.dart';
import '../screens/groups/create_group_name.dart';
import '../screens/groups/create_group_color.dart';
import '../screens/groups/create_group_members.dart';
import '../screens/groups/edit_group_screen.dart';
import '../screens/groups/group_detail_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/settings_screen.dart';

GoRouter appRouter(AuthProvider authProvider) {
  final authState = authProvider.isLoggedIn;

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final loggedIn = authProvider.isLoggedIn;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');
      final isSplash = state.matchedLocation == '/';

      if (isSplash) return null; // SplashScreen handles its own navigation
      if (!loggedIn && !isAuthRoute) return '/auth';
      if (loggedIn && isAuthRoute) return '/home/chat';
      if (loggedIn && authProvider.isNewUser &&
          state.matchedLocation != '/auth/setup-profile') {
        return '/auth/setup-profile';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: '/auth',
        builder: (_, __) => const LoginScreen(),
        routes: [
          GoRoute(
            path: 'setup-profile',
            builder: (_, state) {
              final account = state.uri.queryParameters['account'] ?? '';
              return SetupProfileScreen(account: account);
            },
          ),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => HomeScreen(child: child),
        routes: [
          GoRoute(
            path: '/home/chat',
            pageBuilder: (_, __) => const NoTransitionPage(
              child: ChatListScreen(),
            ),
          ),
          GoRoute(
            path: '/home/contacts',
            pageBuilder: (_, __) => const NoTransitionPage(
              child: ContactsScreen(),
            ),
          ),
          GoRoute(
            path: '/home/status',
            pageBuilder: (_, __) => const NoTransitionPage(
              child: StatusScreen(),
            ),
          ),
          GoRoute(
            path: '/home/me',
            pageBuilder: (_, __) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
          path: '/group/create', builder: (_, __) => const CreateGroupNameScreen()),
      GoRoute(
        path: '/group/create/color',
        builder: (_, state) {
          final name = state.uri.queryParameters['name'] ?? '';
          return CreateGroupColorScreen(groupName: name);
        },
      ),
      GoRoute(
        path: '/group/create/members',
        builder: (_, state) {
          final name = state.uri.queryParameters['name'] ?? '';
          final colorIndex =
              int.tryParse(state.uri.queryParameters['color'] ?? '0') ?? 0;
          return CreateGroupMembersScreen(
              groupName: name, colorIndex: colorIndex);
        },
      ),
      GoRoute(
        path: '/group/:groupId/edit',
        builder: (_, state) {
          final groupId = state.pathParameters['groupId']!;
          return EditGroupScreen(groupId: groupId);
        },
      ),
      GoRoute(
        path: '/group/:groupId',
        builder: (_, state) {
          final groupId = state.pathParameters['groupId']!;
          return GroupDetailScreen(groupId: groupId);
        },
      ),
      GoRoute(
        path: '/chat/:conversationId',
        builder: (_, state) {
          final conversationId = state.pathParameters['conversationId']!;
          final type = state.uri.queryParameters['type'] ?? 'direct';
          final name = state.uri.queryParameters['name'] ?? '';
          return ChatScreen(
            conversationId: conversationId,
            type: type,
            name: name,
          );
        },
      ),
      GoRoute(
          path: '/contacts/add', builder: (_, __) => const AddContactScreen()),
      GoRoute(
        path: '/contacts/:contactId',
        builder: (_, state) {
          final contactId = state.pathParameters['contactId']!;
          return ContactDetailScreen(contactId: contactId);
        },
      ),
      GoRoute(
          path: '/contacts/qr-scan', builder: (_, __) => const QrScanScreen()),
      GoRoute(
          path: '/contacts/my-qr', builder: (_, __) => const QrCodeScreen()),
      GoRoute(
          path: '/status/create',
          builder: (_, __) => const CreateStatusScreen()),
      GoRoute(
        path: '/status/:postId',
        builder: (_, state) {
          final postId = state.pathParameters['postId']!;
          return StatusDetailScreen(postId: postId);
        },
      ),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(
          path: '/profile/edit', builder: (_, __) => const EditProfileScreen()),
    ],
  );
}
