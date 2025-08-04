import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, auth, child) {
        if (auth.isAuthenticated) {
          // User is signed in
          return const DashboardScreen();
        } else {
          // User is not signed in
          return const LoginScreen();
        }
      },
    );
  }
} 