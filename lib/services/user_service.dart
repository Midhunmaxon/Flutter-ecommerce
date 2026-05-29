import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users';

  // Get shop owner by ID
  Future<AppUser?> getShopOwner(String userId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(userId).get();
      if (doc.exists) {
        return AppUser.fromJson(doc.data()!);
      }
    } catch (e) {
      print('Error fetching shop owner: $e');
    }
    return null;
  }

  // Get all shop owners
  Stream<List<AppUser>> getAllShopOwners() {
    return _firestore
        .collection(_collection)
        .where('role', isEqualTo: 'shopOwner')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AppUser.fromJson(doc.data()))
          .toList();
    });
  }

  // Update shop owner profile
  Future<void> updateShopOwner(AppUser user) async {
    try {
      await _firestore.collection(_collection).doc(user.id).update(user.toJson());
    } catch (e) {
      print('Error updating shop owner: $e');
      rethrow;
    }
  }

  // Deactivate shop owner account
  Future<void> deactivateShopOwner(String userId) async {
    try {
      await _firestore.collection(_collection).doc(userId).update({
        'isActive': false,
      });
    } catch (e) {
      print('Error deactivating shop owner: $e');
      rethrow;
    }
  }

  // Activate shop owner account
  Future<void> activateShopOwner(String userId) async {
    try {
      await _firestore.collection(_collection).doc(userId).update({
        'isActive': true,
      });
    } catch (e) {
      print('Error activating shop owner: $e');
      rethrow;
    }
  }
}
