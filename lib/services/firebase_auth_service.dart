import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart' as user_model;
import '../core/constants.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  // Auth state changes
  Stream<user_model.User?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return await _getUserFromFirestore(firebaseUser.uid);
    });
  }

  // Get current admin user
  Future<user_model.User?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    return await _getUserFromFirestore(firebaseUser.uid);
  }

  // Get user from Firestore
  Future<user_model.User?> _getUserFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
      if (doc.exists) {
        final data = doc.data() ?? {};
        return user_model.User.fromJson({...data, 'uid': uid});
      }
    } catch (e) {
      print('Error fetching user: $e');
    }
    return null;
  }

  // Admin login
  Future<user_model.User?> adminLogin(String email, String password) async {
    try {
      final credentials = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = await _getUserFromFirestore(credentials.user!.uid);
      if (user != null && user.role == AppConstants.adminRole) {
        return user;
      }
      await _auth.signOut();
      throw Exception('Not an admin account');
    } catch (e) {
      print('Admin login error: $e');
      rethrow;
    }
  }

  // Admin registration ( only first time)
  Future<user_model.User> createAdminAccount(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      // Check if admin already exists
      final adminCount = await _firestore
          .collection(AppConstants.usersCollection)
          .where('role', isEqualTo: AppConstants.adminRole)
          .count()
          .get();

      if (adminCount.count! > 0) {
        throw Exception('Admin account already exists');
      }

      final credentials = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = user_model.User(
        uid: credentials.user!.uid,
        email: email,
        displayName: displayName,
        role: AppConstants.adminRole,
        shopName: 'Admin Store',
        shopAddress: '',
        phoneNumber: '',
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(user.toJson());

      return user;
    } catch (e) {
      print('Admin creation error: $e');
      rethrow;
    }
  }

  // Shop owner login
  Future<user_model.User?> shopOwnerLogin(String email, String password) async {
    try {
      final credentials = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = await _getUserFromFirestore(credentials.user!.uid);
      if (user != null && user.role == AppConstants.shopOwnerRole) {
        return user;
      }
      await _auth.signOut();
      throw Exception('Not a shop owner account');
    } catch (e) {
      print('Shop owner login error: $e');
      rethrow;
    }
  }

  // Shop owner registration
  Future<user_model.User> createShopOwnerAccount({
    required String email,
    required String password,
    required String displayName,
    required String shopName,
    required String shopAddress,
    required String phoneNumber,
  }) async {
    try {
      final credentials = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = user_model.User(
        uid: credentials.user!.uid,
        email: email,
        displayName: displayName,
        role: AppConstants.shopOwnerRole,
        shopName: shopName,
        shopAddress: shopAddress,
        phoneNumber: phoneNumber,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(user.toJson());

      return user;
    } catch (e) {
      print('Shop owner creation error: $e');
      rethrow;
    }
  }

  // Check if admin exists
  Future<bool> adminExists() async {
    try {
      final result = await _firestore
          .collection(AppConstants.usersCollection)
          .where('role', isEqualTo: AppConstants.adminRole)
          .count()
          .get();
      return result.count! > 0;
    } catch (e) {
      print('Admin check error: $e');
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Logout error: $e');
      rethrow;
    }
  }
}
