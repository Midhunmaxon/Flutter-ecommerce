import 'package:flutter/material.dart';
import '../../models/product.dart';

class AddEditProductDialog extends StatefulWidget {
  final Product? product;
  final Function(Product) onSave;

  const AddEditProductDialog({super.key, 
    this.product,
    required this.onSave,
  });

  @override
  State<AddEditProductDialog> createState() => _AddEditProductDialogState();
}

class _AddEditProductDialogState extends State<AddEditProductDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _minOrderController;
  late TextEditingController _imageController;
  String _selectedCategory = 'Apparel';
  final categories = ['Apparel', 'Footwear', 'Accessories', 'Other'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _descriptionController = TextEditingController(text: widget.product?.description ?? '');
    _priceController = TextEditingController(text: widget.product?.wholesalePrice.toString() ?? '');
    _stockController = TextEditingController(text: widget.product?.availableStock.toString() ?? '');
    _minOrderController = TextEditingController(text: widget.product?.minimumOrder.toString() ?? '1');
    _imageController = TextEditingController(text: widget.product?.imageUrl ?? '');
    _selectedCategory = widget.product?.category ?? 'Apparel';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Product Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              items: categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (value) => setState(() => _selectedCategory = value!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Wholesale Price'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Available Stock'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _minOrderController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Minimum Order'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _imageController,
              decoration: const InputDecoration(labelText: 'Image URL'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _save() {
    final product = Product(
      id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      description: _descriptionController.text,
      category: _selectedCategory,
      wholesalePrice: double.tryParse(_priceController.text) ?? 0,
      availableStock: int.tryParse(_stockController.text) ?? 0,
      minimumOrder: int.tryParse(_minOrderController.text) ?? 1,
      imageUrl: _imageController.text,
      createdAt: widget.product?.createdAt ?? DateTime.now(),
    );
    widget.onSave(product);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _minOrderController.dispose();
    _imageController.dispose();
    super.dispose();
  }
}
