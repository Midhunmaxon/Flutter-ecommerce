import 'package:flutter/material.dart';
import '../core/theme_utils.dart';
import '../services/product_service.dart';
import '../models/product.dart';
import 'shop_owner_orders_screen.dart';
import 'shop_owner_profile_screen.dart';
import 'product_detail.dart';

class ShopOwnerMarketplaceScreen extends StatefulWidget {
  const ShopOwnerMarketplaceScreen({super.key});

  @override
  State<ShopOwnerMarketplaceScreen> createState() => _ShopOwnerMarketplaceScreenState();
}

class _ShopOwnerMarketplaceScreenState extends State<ShopOwnerMarketplaceScreen> {
  final ProductService _productService = ProductService();
  int _selectedIndex = 0;
  String _selectedCategory = 'All';
  final List<String> categories = ['All', 'Apparel', 'Footwear', 'Accessories'];

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      _buildMarketplaceScreen(),
      const ShopOwnerOrdersScreen(),
      const ShopOwnerProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      appBar: AppBar(
        title: const Text('Marketplace'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppTheme.bgSoft,
        foregroundColor: AppTheme.deepNavy,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgSurface,
          border: Border(top: BorderSide(color: AppTheme.bgBorder)),
        ),
        child: NavigationBar(
          backgroundColor: AppTheme.bgSurface,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.shopping_bag_rounded), label: 'Shop'),
            NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'Orders'),
            NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketplaceScreen() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wholesale Marketplace',
            style: TextStyle(
              color: AppTheme.deepNavy,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Browse products, check details and place orders quickly.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = category == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.warmBlue : AppTheme.bgSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.bgBorder),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: selected ? Colors.white : AppTheme.deepNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _productService.getProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final products = snapshot.data ?? [];
                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_bag_outlined, size: 64, color: AppTheme.textMuted),
                        const SizedBox(height: 16),
                        Text('No products available', style: TextStyle(color: AppTheme.deepNavy, fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text('Please check back later.', style: TextStyle(color: AppTheme.textSecondary)),
                      ],
                    ),
                  );
                }

                final filteredProducts = _selectedCategory == 'All'
                    ? products
                    : products.where((p) => p.category == _selectedCategory).toList();

                return GridView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: filteredProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.74,
                  ),
                  itemBuilder: (context, index) {
                    return _buildProductCard(filteredProducts[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return AppCard(
      borderColor: AppTheme.bgBorder,
      backgroundColor: AppTheme.bgSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                product.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppTheme.bgBorder,
                    child: const Center(child: Icon(Icons.image_not_supported_outlined, size: 36)),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppTheme.deepNavy, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('₹${product.wholesalePrice.toStringAsFixed(2)}', style: TextStyle(color: AppTheme.warmBlue, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Stock: ${product.availableStock}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: product.isAvailable && product.availableStock > 0 ? () => _viewProduct(product) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.warmBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('View', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _viewProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ProductDetail(product: product)),
    );
  }
}
