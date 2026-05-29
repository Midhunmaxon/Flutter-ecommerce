import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../core/constants.dart';

class ProductService {
  static final ProductService _instance = ProductService._internal();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  factory ProductService() {
    return _instance;
  }

  ProductService._internal();

  // Get all products stream with pagination for performance
  Stream<List<Product>> getAllProducts() {
    return _firestore
        .collection(AppConstants.productsCollection)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Product.fromJson({...data, 'id': doc.id});
      }).toList();
    })
        .handleError((e) {
      print('Error getting products: $e');
      return <Product>[];
    });
  }

  // Get single product
  Future<Product?> getProduct(String productId) async {
    try {
      final doc =
          await _firestore.collection(AppConstants.productsCollection).doc(productId).get();
      if (doc.exists) {
        return Product.fromJson({...doc.data()!, 'id': doc.id});
      }
    } catch (e) {
      print('Error getting product: $e');
    }
    return null;
  }

  // Add product (admin only)
  Future<String> addProduct(Product product) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.productsCollection)
          .add(product.toJson());
      await docRef.update({'id': docRef.id});
      return docRef.id;
    } catch (e) {
      print('Error adding product: $e');
      rethrow;
    }
  }

  // Update product (admin only)
  Future<void> updateProduct(Product product) async {
    try {
      await _firestore
          .collection(AppConstants.productsCollection)
          .doc(product.id)
          .set(product.toJson());
    } catch (e) {
      print('Error updating product: $e');
      rethrow;
    }
  }

  // Delete product (admin only)
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection(AppConstants.productsCollection).doc(productId).delete();
    } catch (e) {
      print('Error deleting product: $e');
      rethrow;
    }
  }

  // Update stock
  Future<void> updateStock(String productId, int newStock) async {
    try {
      await _firestore.collection(AppConstants.productsCollection).doc(productId).update({
        'availableStock': newStock,
      });
    } catch (e) {
      print('Error updating stock: $e');
      rethrow;
    }
  }

  // Seed sample products (non-blocking batch operation)
  Future<void> seedSampleProducts() async {
    try {
      final count = await _firestore
          .collection(AppConstants.productsCollection)
          .count()
          .get();

      if (count.count == 0) {
        // Use batch writes instead of sequential awaits for better performance
        final batch = _firestore.batch();
        
        for (final product in Product.samples) {
          batch.set(
            _firestore.collection(AppConstants.productsCollection).doc(product.id),
            product.toJson(),
          );
        }
        
        await batch.commit();
        print('Sample products seeded successfully');
      }
    } catch (e) {
      print('Error seeding products: $e');
    }
  }
}
