import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/barber_own_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, st) {
    debugPrint('Firebase.initializeApp failed: $e');
    debugPrint('$st');
  }
  runApp(const MyApp());
  // Initialize after first frame so it never blocks runApp.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    AppState.instance.initialize();
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: _RootScreen(),
    );
  }
}

class _RootScreen extends StatelessWidget {
  const _RootScreen();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        if (state.isInitializing) {
          return const Scaffold(
            backgroundColor: Color(0xFFFAFAF7),
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(Color(0xFF6B6B6B)),
              ),
            ),
          );
        }
        if (state.isLoggedIn) {
          return state.isBarber
              ? const BarberOwnProfileScreen()
              : const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
