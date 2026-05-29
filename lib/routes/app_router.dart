import 'package:flutter/material.dart';
import '../services/firebase_auth_service.dart';
import '../screens/auth/role_selection_screen.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/shop_owner/shop_dashboard.dart';
import '../core/constants.dart';
import '../models/user.dart' as user_model;

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<user_model.User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Error state
        if (snapshot.hasError) {
          print('Auth error: ${snapshot.error}');
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Connection Error'),
                  const SizedBox(height: 8),
                  Text(snapshot.error.toString(), textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }

        final user = snapshot.data;

        // No user logged in
        if (user == null) {
          return const RoleSelectionScreen();
        }

        // Admin user
        if (user.role == AppConstants.adminRole) {
          return const AdminDashboard();
        }

        // Shop owner user
        if (user.role == AppConstants.shopOwnerRole) {
          return const ShopDashboard();
        }

        // Fallback if role doesn't match
        return const RoleSelectionScreen();
      },
    );
  }
}
