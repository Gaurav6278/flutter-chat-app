import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';

/// The entry point of the Flutter application.
///
/// We wrap the entire app in [ChangeNotifierProvider] to ensure that
/// state changes (like login/logout or new messages) are broadcasted
/// to all screens instantly.
void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => AppState(), child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Workspace Chat',

      // THEME ARCHITECTURE:
      // We use a custom Slate Dark theme to match modern developer tools.
      // Material 3 is enabled to take advantage of updated UI components.
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate-950
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1), // Indigo
          secondary: Color(0xFF8B5CF6), // Violet
          surface: Color(0xFF1E293B), // Slate-800
          onSurface: Colors.white,
        ),
        dividerColor: const Color(0xFF334155),
      ),

      // REACTIVE ROUTING:
      // Instead of manual navigation strings, we use a Consumer.
      // This "watches" the AppState; as soon as currentUser becomes null,
      // the app instantly flips back to the LoginScreen.
      home: Consumer<AppState>(
        builder: (context, state, child) {
          return state.currentUser == null
              ? const LoginScreen()
              : const HomeScreen();
        },
      ),
    );
  }
}
