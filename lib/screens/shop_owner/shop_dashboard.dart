import 'package:flutter/material.dart';
import '../../services/firebase_auth_service.dart';
import '../../screens/shop_owner/shop_marketplace.dart';
import '../../screens/shop_owner/shop_orders.dart';
import '../../screens/shop_owner/shop_profile.dart';
import '../../core/theme_utils.dart';

class ShopDashboard extends StatefulWidget {
  const ShopDashboard({super.key});

  @override
  State<ShopDashboard> createState() => _ShopDashboardState();
}

class _ShopDashboardState extends State<ShopDashboard> {
  int _selectedIndex = 0;
  final AuthService _authService = AuthService();

  // Lazy load screens to prevent buffering
  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return const ShopMarketplaceScreen();
      case 1:
        return const ShopOrdersScreen();
      case 2:
        return const ShopProfileScreen();
      default:
        return const ShopMarketplaceScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: AppTheme.bgSoft,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Wholesale Hub',
          style: TextStyle(
            color: AppTheme.deepNavy,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      body: _buildCurrentScreen(),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.bgSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.bgBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.shopping_bag_outlined,
                label: 'Marketplace',
                color: AppTheme.warmBlue,
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.receipt_long_outlined,
                label: 'Orders',
                color: AppTheme.sageGreen,
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                color: AppTheme.softPeach,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final isActive = _selectedIndex == index;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedIndex = index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: isActive
                        ? LinearGradient(
                            colors: [
                              color.withOpacity(0.3),
                              color.withOpacity(0.1),
                            ],
                          )
                        : LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.transparent,
                            ],
                          ),
                    border: Border.all(
                      color: isActive ? color.withOpacity(0.5) : Colors.transparent,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isActive ? color : Colors.cyan.shade200.withOpacity(0.6),
                    size: 24,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isActive ? color : Colors.cyan.shade200.withOpacity(0.6),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
