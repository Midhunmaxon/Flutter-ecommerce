import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current Firebase user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current app user with role info
  Future<AppUser?> getCurrentAppUser() async {
    if (currentUser == null) return null;
    
    try {
      final doc = await _firestore.collection('users').doc(currentUser!.uid).get();
      if (doc.exists) {
        return AppUser.fromJson(doc.data()!);
      }
    } catch (e) {
      print('Error fetching app user: $e');
    }
    return null;
  }

  // Stream of current app user
  Stream<AppUser?> get currentAppUserStream {
    return authStateChanges.asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        return null;
      }
      try {
        final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        if (doc.exists) {
          return AppUser.fromJson(doc.data()!);
        }
        return null;
      } catch (e) {
        print('Error fetching current app user: $e');
        return null;
      }
    });
  }

  // Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Create admin account (only if no admin exists)
  Future<UserCredential> createAdminAccount(String email, String password, String displayName) async {
    // Check if admin already exists
    final existingAdmin = await _firestore.collection('users').where('role', isEqualTo: 'admin').limit(1).get();
    
    if (existingAdmin.docs.isNotEmpty) {
      throw Exception('Admin account already exists. Only one admin is allowed.');
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Create admin user record
    final adminUser = AppUser(
      id: credential.user!.uid,
      email: email,
      displayName: displayName,
      role: UserRole.admin,
      createdAt: DateTime.now(),
    );

    await _firestore.collection('users').doc(credential.user!.uid).set(adminUser.toJson());
    
    return credential;
  }

  // Create shop owner account
  Future<UserCredential> createShopOwnerAccount({
    required String email,
    required String password,
    required String displayName,
    required String shopName,
    required String shopAddress,
    required String phoneNumber,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Create shop owner user record
    final shopOwner = AppUser(
      id: credential.user!.uid,
      email: email,
      displayName: displayName,
      role: UserRole.shopOwner,
      createdAt: DateTime.now(),
      shopName: shopName,
      shopAddress: shopAddress,
      phoneNumber: phoneNumber,
    );

    await _firestore.collection('users').doc(credential.user!.uid).set(shopOwner.toJson());
    
    return credential;
  }

  // Check if user is admin
  Future<bool> isAdmin() async {
    final appUser = await getCurrentAppUser();
    return appUser?.role == UserRole.admin;
  }

  // Check if user is shop owner
  Future<bool> isShopOwner() async {
    final appUser = await getCurrentAppUser();
    return appUser?.role == UserRole.shopOwner;
  }

  // Check if admin exists
  Future<bool> adminExists() async {
    final result = await _firestore.collection('users').where('role', isEqualTo: 'admin').limit(1).get();
    return result.docs.isNotEmpty;
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get user display name or email
  String getUserDisplayName() {
    return currentUser?.displayName ?? currentUser?.email ?? 'User';
  }
}