import 'package:flutter/material.dart';
import '../../services/firebase_auth_service.dart';
import '../../screens/admin/admin_products.dart';
import '../../screens/admin/add_edit_product.dart';
import '../../services/firebase_product_service.dart';
import '../../screens/admin/admin_orders.dart';
import '../../core/theme_utils.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  final AuthService _authService = AuthService();
  final ProductService _productService = ProductService();

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const AdminProductsScreen(),
      const AdminOrdersScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      extendBody: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AddEditProductDialog(
                    onSave: (product) {
                      _productService.addProduct(product);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
              label: const Text('Add Product'),
              icon: const Icon(Icons.add),
              backgroundColor: AppTheme.warmBlue,
              elevation: 6,
            )
          : null,
      appBar: AppBar(
        backgroundColor: AppTheme.bgSoft,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Admin Dashboard',
          style: TextStyle(
            color: AppTheme.deepNavy,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: AppTheme.deepNavy),
            onPressed: () async => await _authService.logout(),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _screens[_selectedIndex],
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
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildAdminNavItem(
                index: 0,
                icon: Icons.inventory_2_outlined,
                label: 'Products',
                color: AppTheme.warmBlue,
              ),
              _buildAdminNavItem(
                index: 1,
                icon: Icons.receipt_long_outlined,
                label: 'Orders',
                color: AppTheme.sageGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminNavItem({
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
