import 'package:flutter/material.dart';
import '../core/theme_utils.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class ShopOwnerProfileScreen extends StatefulWidget {
  const ShopOwnerProfileScreen({super.key});

  @override
  State<ShopOwnerProfileScreen> createState() => _ShopOwnerProfileScreenState();
}

class _ShopOwnerProfileScreenState extends State<ShopOwnerProfileScreen> {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _authService.currentAppUserStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = snapshot.data;
        if (user == null) {
          return const Center(child: Text('User not found'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                backgroundColor: AppTheme.bgSurface,
                borderColor: AppTheme.bgBorder,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          color: AppTheme.warmBlue.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(Icons.store_rounded, size: 40, color: AppTheme.warmBlue),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.displayName, style: TextStyle(color: AppTheme.deepNavy, fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 6),
                            Text(user.email, style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Shop Information', style: TextStyle(color: AppTheme.deepNavy, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              _buildInfoCard(icon: Icons.store_outlined, label: 'Shop Name', value: user.shopName ?? 'Not provided'),
              const SizedBox(height: 12),
              _buildInfoCard(icon: Icons.location_on_outlined, label: 'Address', value: user.shopAddress ?? 'Not provided'),
              const SizedBox(height: 12),
              _buildInfoCard(icon: Icons.phone_outlined, label: 'Phone', value: user.phoneNumber ?? 'Not provided'),
              const SizedBox(height: 24),
              Text('Account Information', style: TextStyle(color: AppTheme.deepNavy, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              _buildInfoCard(icon: Icons.email_outlined, label: 'Email', value: user.email),
              const SizedBox(height: 12),
              _buildInfoCard(icon: Icons.calendar_today_outlined, label: 'Member Since', value: _formatDate(user.createdAt)),
              const SizedBox(height: 12),
              _buildInfoCard(icon: Icons.check_circle_outlined, label: 'Status', value: user.isActive ? 'Active' : 'Inactive', valueColor: user.isActive ? AppTheme.sageGreen : AppTheme.errorRed),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await _authService.signOut();
                    if (mounted) {
                      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorRed,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard({required IconData icon, required String label, required String value, Color? valueColor}) {
    return AppCard(
      backgroundColor: AppTheme.bgSurface,
      borderColor: AppTheme.bgBorder,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.warmBlue.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.warmBlue, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  Text(value, style: TextStyle(color: valueColor ?? AppTheme.deepNavy, fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
