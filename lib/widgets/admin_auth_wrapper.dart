import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screens/admin_login_screen.dart';
import '../screens/admin_screen.dart';

class AdminAuthWrapper extends StatelessWidget {
  const AdminAuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return StreamBuilder(
      stream: authService.currentAppUserStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          final user = snapshot.data!;
          if (user.role.toString() == 'UserRole.admin') {
            return const AdminScreen();
          }
        }

        return const AdminLoginScreen();
      },
    );
  }
}
