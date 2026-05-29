import 'package:flutter/material.dart';
import 'dart:ui';
import '../../models/product.dart';
import '../../services/firebase_product_service.dart';
import '../../core/theme_utils.dart';
import 'add_edit_product.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final ProductService _productService = ProductService();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.bgSoft,
      child: StreamBuilder<List<Product>>(
        stream: _productService.getAllProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingSpinner();
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: TextStyle(color: AppTheme.errorRed),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return AppEmptyState(
              title: 'No Products',
              subtitle: 'Create your first product to get started',
              icon: Icons.inventory_2_outlined,
            );
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: ListView.separated(
              itemCount: snapshot.data!.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final product = snapshot.data![index];
                return ProductCard(
                  product: product,
                  onEdit: () => _showEditDialog(product),
                  onDelete: () => _deleteProduct(product.id),
                );
              },
            ),
          );
        },
      ),
    );
    
    
    
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AddEditProductDialog(
        onSave: (product) {
          _productService.addProduct(product);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showEditDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => AddEditProductDialog(
        product: product,
        onSave: (updated) {
          _productService.updateProduct(updated);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _deleteProduct(String id) {
    _productService.deleteProduct(id).then((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product deleted')),
        );
      }
    }).catchError((e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    });
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: FuturisticTheme.largeRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.08),
                Colors.white.withOpacity(0.02),
              ],
            ),
            border: Border.all(
              color: FuturisticTheme.accentColor.withOpacity(0.3),
              width: 1.5,
            ),
            borderRadius: FuturisticTheme.largeRadius,
            boxShadow: [
              BoxShadow(
                color: FuturisticTheme.accentColor.withOpacity(0.1),
                blurRadius: 15,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            title: Text(
              product.name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '₹${product.wholesalePrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.cyan.shade300,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade500.withOpacity(0.2),
                      border: Border.all(
                        color: Colors.green.shade400.withOpacity(0.4),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Stock: ${product.availableStock}',
                      style: TextStyle(
                        color: Colors.green.shade300,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            trailing: PopupMenuButton(
              color: const Color(0xFF1A1F2E),
              itemBuilder: (context) => [
                PopupMenuItem(
                  onTap: onEdit,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, color: Colors.cyan.shade400, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Edit',
                        style: TextStyle(color: Colors.cyan.shade300),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  onTap: onDelete,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red.shade400, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Delete',
                        style: TextStyle(color: Colors.red.shade300),
                      ),
                    ],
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
