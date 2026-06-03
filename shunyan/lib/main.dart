import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'services/auth_service.dart';
import 'services/db_service.dart';
import 'services/storage_service.dart';
import 'providers/auth_provider.dart';
import 'providers/groups_provider.dart';
import 'providers/contacts_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/status_provider.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Global Flutter error handler
    FlutterError.onError = (details) {
      debugPrint('Flutter error: ${details.exception}');
    };

    // 生产环境直连 Supabase（通过 Cloudflare 网络）
    // 本地开发用 --dart-define=local=true
    const isLocal = bool.fromEnvironment('local', defaultValue: false);
    final supabaseUrl = 'https://mbleosbkslrooztywidk.supabase.co';

    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1ibGVvc2Jrc2xyb296dHl3aWRrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk5MDM1NzUsImV4cCI6MjA5NTQ3OTU3NX0.78BqWJDnEUhkyln6sWX9JqPz9QbRWuFxwN8GuJoZMuw',
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Supabase init error: $e');
    }

    final dbService = DbService();
    final authService = AuthService(dbService);
    final storageService = StorageService();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider(authService, dbService)),
          ChangeNotifierProvider(create: (_) => ChatProvider(dbService)),
          ChangeNotifierProvider(create: (_) => ContactsProvider(dbService)),
          ChangeNotifierProvider(create: (_) => GroupsProvider(dbService)),
          ChangeNotifierProvider(create: (_) => StatusProvider(dbService, storageService)),
        ],
        child: const App(),
      ),
    );
  }, (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
  });
}
