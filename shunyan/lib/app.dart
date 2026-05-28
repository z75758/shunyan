import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/app_theme.dart';
import 'config/app_routes.dart';
import 'providers/auth_provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '瞬言',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter(context.watch<AuthProvider>()),
    );
  }
}
