import 'package:flutter/material.dart';
import '../models/product.dart';
import '../core/theme_utils.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product;

  const AddEditProductScreen({this.product, super.key});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _imageController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _priceController = TextEditingController(text: widget.product?.wholesalePrice.toString() ?? '');
    _imageController = TextEditingController(text: widget.product?.imageUrl ?? '');
    _descriptionController = TextEditingController(text: widget.product?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveProduct() {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _imageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill all required fields', style: TextStyle(color: Colors.white)),
          backgroundColor: AppTheme.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSmall),
        ),
      );
      return;
    }

    final product = Product(
      id: widget.product?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text,
      description: _descriptionController.text,
      category: widget.product?.category ?? 'Apparel',
      wholesalePrice: double.tryParse(_priceController.text) ?? 0.0,
      availableStock: widget.product?.availableStock ?? 100,
      minimumOrder: widget.product?.minimumOrder ?? 1,
      imageUrl: _imageController.text,
      createdAt: widget.product?.createdAt ?? DateTime.now(),
    );

    Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      appBar: AppBar(
        title: Text(isEditing ? 'Update Product' : 'Add Product', style: TextStyle(color: AppTheme.deepNavy)),
        backgroundColor: AppTheme.bgSoft,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.deepNavy),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                borderColor: AppTheme.bgBorder,
                backgroundColor: AppTheme.bgSurface,
                child: Column(
                  children: [
                    AppTextField(
                      label: 'Product Name',
                      controller: _nameController,
                      hint: 'Enter product name',
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Wholesale Price',
                      controller: _priceController,
                      hint: '₹ 0.00',
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Image URL',
                      controller: _imageController,
                      hint: 'https://example.com/image.jpg',
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Description',
                      controller: _descriptionController,
                      hint: 'Enter product description',
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (_imageController.text.isNotEmpty)
                Container(
                  width: double.infinity,
                  height: 160,
                  decoration: BoxDecoration(
                    borderRadius: AppTheme.radiusLarge,
                    color: AppTheme.bgBorder,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    _imageController.text,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 48,
                          color: AppTheme.textMuted,
                        ),
                      );
                    },
                  ),
                ),
              if (_imageController.text.isNotEmpty) const SizedBox(height: 24),
              AppButton(
                label: isEditing ? 'Update Product' : 'Save Product',
                onPressed: _saveProduct,
                color: AppTheme.warmBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
