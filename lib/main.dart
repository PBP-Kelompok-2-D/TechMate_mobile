import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/routes/menu.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/auth_state.dart';

void main() {
  runApp(TechMateApp(apiClient: ApiClient()));
}

class TechMateApp extends StatelessWidget {
  const TechMateApp({required this.apiClient, super.key});

  final ApiClient apiClient;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider<AuthState>(
          create: (_) => AuthState(apiClient),
        ),
      ],
      child: MaterialApp(
        title: 'TechMate',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF001920),
            primary: const Color(0xFF0B1C2D),
            secondary: const Color(0xFF1F3B56),
          ),
          scaffoldBackgroundColor: const Color(0xFF001920),
          useMaterial3: true,
        ),
        home: MyHomePage(),
      ),
    );
  }
}