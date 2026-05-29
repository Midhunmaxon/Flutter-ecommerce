import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import '../models/product.dart';

class DatabaseSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> seedProducts() async {
    try {
      // Check if products already exist
      final existingProducts = await _firestore.collection('products').get();
      if (existingProducts.docs.isNotEmpty) {
        print('Products already exist in database. Skipping seeding.');
        return;
      }

      // Add sample products
      for (final product in Product.samples) {
        await _firestore.collection('products').doc(product.id).set(product.toJson());
        print('Added product: ${product.name}');
      }

      print('Successfully seeded ${Product.samples.length} products to Firestore');
    } catch (e) {
      print('Error seeding products: $e');
      rethrow;
    }
  }
}

// Utility function to seed database (can be called from main.dart temporarily)
Future<void> seedDatabase() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final seeder = DatabaseSeeder();
  await seeder.seedProducts();
}