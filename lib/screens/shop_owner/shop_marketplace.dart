import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../models/order.dart';
import '../../services/firebase_product_service.dart';
import '../../services/firebase_order_service.dart';
import '../../services/firebase_auth_service.dart';
import '../../core/theme_utils.dart';

class ShopMarketplaceScreen extends StatefulWidget {
  const ShopMarketplaceScreen({super.key});

  @override
  State<ShopMarketplaceScreen> createState() => _ShopMarketplaceScreenState();
}

class _ShopMarketplaceScreenState extends State<ShopMarketplaceScreen> {
  final ProductService _productService = ProductService();
  final OrderService _orderService = OrderService();
  final AuthService _authService = AuthService();
  String _selectedCategory = 'All';
  final categories = ['All', 'Apparel', 'Footwear', 'Accessories'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      body: Container(
        color: AppTheme.bgSoft,
        child: StreamBuilder<List<Product>>(
          stream: _productService.getAllProducts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AppLoadingSpinner();
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const AppEmptyState(
                title: 'No Products',
                subtitle: 'Products will appear here',
                icon: Icons.storefront_outlined,
              );
            }

            var products = snapshot.data!;
            if (_selectedCategory != 'All') {
              products = products.where((p) => p.category == _selectedCategory).toList();
            }

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: AppTheme.bgSoft,
                  title: Text(
                    'Marketplace',
                    style: TextStyle(
                      color: AppTheme.deepNavy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  elevation: 0,
                  expandedHeight: 120,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.bgSoft,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(AppTheme.paddingM),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: categories.map((category) {
                            final isSelected = _selectedCategory == category;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(category),
                                selected: isSelected,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : AppTheme.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                                backgroundColor: isSelected ? AppTheme.warmBlue : AppTheme.bgSurface,
                                selectedColor: AppTheme.warmBlue,
                                side: BorderSide(
                                  color: isSelected ? AppTheme.warmBlue : AppTheme.bgBorder,
                                ),
                                onSelected: (selected) => setState(() => _selectedCategory = category),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ]),
                  ),
                ),
                SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => ProductTile(
                      product: products[index],
                      onBuy: () => _showOrderDialog(products[index]),
                    ),
                    childCount: products.length,
                  ),
                ),
                SliverPadding(padding: EdgeInsets.only(bottom: AppTheme.navBarHeight + 20)),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showOrderDialog(Product product) {
    int quantity = product.minimumOrder;
    final quantityController = TextEditingController(text: quantity.toString());
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.bgDarker,
        title: Text(
          'Order ${product.name}',
          style: const TextStyle(color: AppTheme.textLight),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Price per unit: ₹${product.wholesalePrice.toStringAsFixed(2)}',
                style: const TextStyle(color: AppTheme.textLight),
              ),
              const SizedBox(height: 16),
              Text(
                'Quantity',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textLight,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppTheme.textLight),
                decoration: InputDecoration(
                  hintText: 'Min: ${product.minimumOrder}',
                  hintStyle: const TextStyle(color: AppTheme.textMuted),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.03),
                  border: OutlineInputBorder(
                    borderRadius: AppTheme.radiusSmall,
                    borderSide: const BorderSide(color: AppTheme.accentCyan),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppTheme.radiusSmall,
                    borderSide: BorderSide(color: AppTheme.accentCyan.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppTheme.radiusSmall,
                    borderSide: const BorderSide(color: AppTheme.accentCyan, width: 1.5),
                  ),
                ),
                onChanged: (value) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Text(
                'Notes (optional)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textLight,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: notesController,
                maxLines: 3,
                style: const TextStyle(color: AppTheme.textLight),
                decoration: InputDecoration(
                  hintText: 'Add any special instructions',
                  hintStyle: const TextStyle(color: AppTheme.textMuted),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.03),
                  border: OutlineInputBorder(
                    borderRadius: AppTheme.radiusSmall,
                    borderSide: const BorderSide(color: AppTheme.accentCyan),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppTheme.radiusSmall,
                    borderSide: BorderSide(color: AppTheme.accentCyan.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppTheme.radiusSmall,
                    borderSide: const BorderSide(color: AppTheme.accentCyan, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Builder(
                builder: (context) {
                  final qty = int.tryParse(quantityController.text) ?? product.minimumOrder;
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient(),
                      borderRadius: AppTheme.radiusSmall,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        Text(
                          '₹${(qty * product.wholesalePrice).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentCyan,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _placeOrder(product, quantity, notesController.text, context, quantityController),
            child: const Text('Order'),
          ),
        ],
      ),
    );
  }

  Future<void> _placeOrder(
    Product product,
    int quantity,
    String notes,
    BuildContext context,
    TextEditingController quantityController,
  ) async {
    final qty = int.tryParse(quantityController.text) ?? product.minimumOrder;

    if (qty < product.minimumOrder || qty > product.availableStock) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Quantity must be between ${product.minimumOrder} and ${product.availableStock}',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSmall),
          ),
        );
      }
      return;
    }

    try {
      final user = await _authService.getCurrentUser();
      if (user == null) return;

      final order = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        shopOwnerId: user.uid,
        productId: product.id,
        productName: product.name,
        quantity: qty,
        unitPrice: product.wholesalePrice,
        totalPrice: qty * product.wholesalePrice,
        orderDate: DateTime.now(),
        notes: notes.isNotEmpty ? notes : null,
      );

      await _orderService.createOrder(order);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Order placed successfully!',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSmall),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: $e',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSmall),
          ),
        );
      }
    }
  }
}

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onBuy;

  const ProductTile({super.key, required this.product, required this.onBuy});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onBuy,
      child: AppCard(
        borderColor: AppTheme.accentCyan,
        padding: const EdgeInsets.all(0),
        backgroundColor: Colors.white.withOpacity(0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.bgDarker,
                  border: Border(bottom: BorderSide(color: AppTheme.accentCyan.withOpacity(0.2))),
                ),
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: AppTheme.accentCyan.withOpacity(0.3),
                  size: 40,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTheme.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppTheme.textLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${product.wholesalePrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.successGreen.withOpacity(0.15),
                          borderRadius: AppTheme.radiusSmall,
                          border: Border.all(
                            color: AppTheme.successGreen.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          'Stock: ${product.availableStock}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.successGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
