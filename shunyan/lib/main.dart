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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: 'https://mbleosbkslrooztywidk.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1ibGVvc2Jrc2xyb296dHl3aWRrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk5MDM1NzUsImV4cCI6MjA5NTQ3OTU3NX0.78BqWJDnEUhkyln6sWX9JqPz9QbRWuFxwN8GuJoZMuw',
    );
  } catch (e) {
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text('Supabase 初始化失败:\n$e',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16)),
          ),
        ),
      ),
    ));
    return;
  }

  runApp(const ShunYanApp());
}

class ShunYanApp extends StatelessWidget {
  const ShunYanApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final dbService = DbService();
    final storageService = StorageService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService, dbService),
        ),
        ChangeNotifierProvider(
          create: (_) => GroupsProvider(dbService),
        ),
        ChangeNotifierProvider(
          create: (_) => ContactsProvider(dbService),
        ),
        ChangeNotifierProvider(
          create: (_) => ChatProvider(dbService),
        ),
        ChangeNotifierProvider(
          create: (_) => StatusProvider(dbService, storageService),
        ),
      ],
      child: const App(),
    );
  }
}
