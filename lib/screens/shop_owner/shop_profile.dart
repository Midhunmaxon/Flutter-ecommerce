import 'package:flutter/material.dart';
import '../../models/user.dart' as user_model;
import '../../services/firebase_auth_service.dart';
import '../../core/theme_utils.dart';

class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({super.key});

  @override
  State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends State<ShopProfileScreen> {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      body: SafeArea(
        child: FutureBuilder<user_model.User?>(
          future: _authService.getCurrentUser(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AppLoadingSpinner();
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return const AppEmptyState(
                title: 'User Not Found',
                subtitle: 'Please log in again',
                icon: Icons.person_off_outlined,
              );
            }

            final user = snapshot.data!;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    borderColor: AppTheme.bgBorder,
                    backgroundColor: AppTheme.bgSurface,
                    padding: const EdgeInsets.all(AppTheme.paddingL),
                    child: Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppTheme.bgSoft,
                            border: Border.all(color: AppTheme.bgBorder),
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: const Icon(
                            Icons.store_rounded,
                            size: 40,
                            color: AppTheme.warmBlue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.deepNavy,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Shop Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.deepNavy,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.store_rounded,
                    label: 'Shop Name',
                    value: user.shopName,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    icon: Icons.location_on_rounded,
                    label: 'Address',
                    value: user.shopAddress,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    icon: Icons.phone_rounded,
                    label: 'Phone',
                    value: user.phoneNumber,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Account Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.deepNavy,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    icon: Icons.email_rounded,
                    label: 'Email',
                    value: user.email,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    icon: Icons.calendar_today_rounded,
                    label: 'Member Since',
                    value: _formatDate(user.createdAt),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Logout',
                    onPressed: () {
                      _authService.logout();
                    },
                    color: AppTheme.errorRed,
                  ),
                  const SizedBox(height: AppTheme.navBarHeight + 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return AppCard(
      borderColor: AppTheme.accentCyan,
      backgroundColor: Colors.white.withOpacity(0.03),
      padding: const EdgeInsets.all(AppTheme.paddingM),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accentCyan.withOpacity(0.1),
              borderRadius: AppTheme.radiusSmall,
            ),
            child: Icon(icon, color: AppTheme.accentCyan, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textLight,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
