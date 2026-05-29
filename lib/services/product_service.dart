import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  // Get all products
  Stream<List<Product>> getProducts() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Product.fromJson(doc.data())).toList();
    });
  }

  // Add a new product
  Future<void> addProduct(Product product) async {
    await _firestore.collection(_collection).doc(product.id).set(product.toJson());
  }

  // Update an existing product
  Future<void> updateProduct(Product product) async {
    await _firestore.collection(_collection).doc(product.id).update(product.toJson());
  }

  // Delete a product
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection(_collection).doc(productId).delete();
  }

  // Get a single product by ID
  Future<Product?> getProduct(String productId) async {
    final doc = await _firestore.collection(_collection).doc(productId).get();
    if (doc.exists) {
      return Product.fromJson(doc.data()!);
    }
    return null;
  }
}