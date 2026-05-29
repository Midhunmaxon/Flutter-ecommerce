import 'package:flutter/material.dart';
import '../core/theme_utils.dart';
import '../screens/admin_login_screen.dart';
import 'shop_owner_login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 251, 247, 241),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.paddingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Text(
                'Wholesale Hub',
                style: TextStyle(
                  color: AppTheme.deepNavy,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Choose your role to continue with a clean and elegant experience.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
              ),
              const SizedBox(height: 48),
              _RoleCard(
                title: 'Admin',
                subtitle: 'Manage wholesale inventory and orders',
                icon: Icons.admin_panel_settings_rounded,
                accentColor: AppTheme.warmBlue,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminLoginScreen())),
              ),
              const SizedBox(height: 20),
              _RoleCard(
                title: 'Shop Owner',
                subtitle: 'Browse products and place orders',
                icon: Icons.store_rounded,
                accentColor: AppTheme.sageGreen,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopOwnerLoginScreen())),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: const Color.fromARGB(255, 251, 247, 241),
      borderColor: AppTheme.bgBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: accentColor, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TextStyle(color: AppTheme.deepNavy, fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(subtitle, style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Continue', style: TextStyle(color: accentColor, fontWeight: FontWeight.w700)),
                  Icon(Icons.arrow_forward_rounded, color: accentColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
