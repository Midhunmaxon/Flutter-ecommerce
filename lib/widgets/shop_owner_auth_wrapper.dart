import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screens/shop_owner_login_screen.dart';
import '../screens/shop_owner_marketplace_screen.dart';

class ShopOwnerAuthWrapper extends StatelessWidget {
  const ShopOwnerAuthWrapper({super.key});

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
          if (user.role.toString() == 'UserRole.shopOwner') {
            return const ShopOwnerMarketplaceScreen();
          }
        }

        return const ShopOwnerLoginScreen();
      },
    );
  }
}
